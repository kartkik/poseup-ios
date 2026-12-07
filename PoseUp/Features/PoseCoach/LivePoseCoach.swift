import CoreGraphics

nonisolated enum LivePoseCoach {
    enum Cue: Equatable {
        case searching, multiplePeople, showPair, center, headroom, showBody, steady, aligned
        case raiseHand(String), lowerHand(String), moveArmOut(String), bringArmIn(String)
        case moveHandOut(String), bringHandIn(String)
        case widenStance, narrowStance, liftKnee(String), lowerKnee(String)
        case faceReady, groupReady

        var text: String {
            switch self {
            case .searching: "Step into view so I can see you."
            case .multiplePeople: "Keep one person in view for individual pose coaching."
            case .showPair: "Keep both people visible for this pose."
            case .center: "Move toward the center of the screen."
            case .headroom: "Leave more space above your head."
            case .showBody: "Step back or adjust the camera until your shoulders, hands, and feet are visible."
            case .steady: "Hold still and keep your joints visible."
            case .aligned: "That matches the pose. Hold it for the shot."
            case .raiseHand(let side): "Raise the hand on the \(side) side of the screen."
            case .lowerHand(let side): "Lower the hand on the \(side) side of the screen."
            case .moveArmOut(let side): "Move the elbow on the \(side) side of the screen outward."
            case .bringArmIn(let side): "Bring the elbow on the \(side) side of the screen closer to your body."
            case .moveHandOut(let side): "Move the hand on the \(side) side of the screen away from your body."
            case .bringHandIn(let side): "Bring the hand on the \(side) side of the screen closer to your body."
            case .widenStance: "Move your feet a little farther apart."
            case .narrowStance: "Bring your feet a little closer together."
            case .liftKnee(let side): "Lift the knee on the \(side) side of the screen slightly."
            case .lowerKnee(let side): "Lower the knee on the \(side) side of the screen slightly."
            case .faceReady: "Your face is in frame. Hold steady."
            case .groupReady: "Both people are in frame. Hold steady."
            }
        }
    }

    static func reference(_ stance: [CGPoint]) -> TrackedPose {
        TrackedPose(joints: Dictionary(uniqueKeysWithValues: zip(BodyJoint.allCases, stance).map { joint, point in
            (joint, CGPoint(x: point.x * 0.66, y: point.y))
        }))
    }

    static func cue(bodies: [TrackedPose], preview: CGSize, target: TrackedPose?, closeUp: Bool, group: Bool) -> Cue {
        guard let first = bodies.first else { return .searching }
        if group && bodies.count != 2 { return .showPair }
        if !group && bodies.count > 1 { return .multiplePeople }
        let relevant = group ? Array(bodies.prefix(2)) : [first]
        for body in relevant {
            guard let head = body.joints[.head] else { return .steady }
            if head.y < preview.height * 0.13 { return .headroom }
            if head.x < preview.width * 0.12 || head.x > preview.width * 0.88 { return .center }
        }
        if closeUp { return .faceReady }
        let required: [BodyJoint] = [.leftShoulder, .rightShoulder, .leftWrist, .rightWrist, .leftHip, .rightHip, .leftAnkle, .rightAnkle]
        let visible = relevant.allSatisfy { body in
            required.allSatisfy { joint in
                guard let point = body.joints[joint] else { return false }
                return point.x > 0 && point.x < preview.width && point.y > 0 && point.y < preview.height * 0.96
            }
        }
        guard visible else { return .showBody }
        if group { return .groupReady }
        guard let target, let measured = normalized(first.screenOrdered()), let goal = normalized(target) else { return .steady }

        var adjustments: [(amount: CGFloat, cue: Cue)] = []
        for (wrist, elbow, knee, side, outward) in [
            (BodyJoint.leftWrist, BodyJoint.leftElbow, BodyJoint.leftKnee, "left", CGFloat(-1)),
            (.rightWrist, .rightElbow, .rightKnee, "right", CGFloat(1))
        ] {
            if let actual = measured[wrist], let ideal = goal[wrist] {
                let delta = actual.y - ideal.y
                if abs(delta) > 0.24 { adjustments.append((abs(delta), delta > 0 ? .raiseHand(side) : .lowerHand(side))) }
                let horizontal = (ideal.x - actual.x) * outward
                if abs(horizontal) > 0.30 {
                    adjustments.append((abs(horizontal), horizontal > 0 ? .moveHandOut(side) : .bringHandIn(side)))
                }
            }
            if let actual = measured[elbow], let ideal = goal[elbow] {
                let delta = (ideal.x - actual.x) * outward
                if abs(delta) > 0.23 { adjustments.append((abs(delta), delta > 0 ? .moveArmOut(side) : .bringArmIn(side))) }
            }
            if let actual = measured[knee], let ideal = goal[knee] {
                let delta = actual.y - ideal.y
                if abs(delta) > 0.30 { adjustments.append((abs(delta), delta > 0 ? .liftKnee(side) : .lowerKnee(side))) }
            }
        }
        if let a = measured[.leftAnkle], let b = measured[.rightAnkle],
           let x = goal[.leftAnkle], let y = goal[.rightAnkle] {
            let delta = abs(x.x - y.x) - abs(a.x - b.x)
            if abs(delta) > 0.27 { adjustments.append((abs(delta), delta > 0 ? .widenStance : .narrowStance)) }
        }
        return adjustments.max(by: { $0.amount < $1.amount })?.cue ?? .aligned
    }

    static func nearest<T>(to body: TrackedPose, candidates: [(T, TrackedPose)]) -> T? {
        guard let measured = normalized(body.screenOrdered()) else { return nil }
        let joints: [BodyJoint] = [.leftElbow, .rightElbow, .leftWrist, .rightWrist, .leftKnee, .rightKnee, .leftAnkle, .rightAnkle]
        guard joints.allSatisfy({ measured[$0] != nil }) else { return nil }
        return candidates.compactMap { candidate, reference -> (T, CGFloat)? in
            guard let goal = normalized(reference) else { return nil }
            let distances = joints.compactMap { joint -> CGFloat? in
                guard let a = measured[joint], let b = goal[joint] else { return nil }
                return hypot(a.x - b.x, a.y - b.y)
            }
            guard distances.count == joints.count else { return nil }
            return (candidate, distances.reduce(0, +) / CGFloat(joints.count))
        }.min { $0.1 < $1.1 }?.0
    }

    private static func normalized(_ body: TrackedPose) -> [BodyJoint: CGPoint]? {
        guard let torso = body.torso else { return nil }
        return body.joints.mapValues {
            CGPoint(x: ($0.x - torso.center.x) / torso.length, y: ($0.y - torso.center.y) / torso.length)
        }
    }
}
