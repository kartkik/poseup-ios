import CoreGraphics
import Foundation

nonisolated enum BodyJoint: Int, CaseIterable, Sendable {
    case head, neck, leftShoulder, leftElbow, leftWrist
    case rightShoulder, rightElbow, rightWrist
    case leftHip, leftKnee, leftAnkle, rightHip, rightKnee, rightAnkle

    static let segments: [[Self]] = [
        [.head, .neck], [.leftWrist, .leftElbow, .leftShoulder, .neck, .rightShoulder, .rightElbow, .rightWrist],
        [.leftShoulder, .leftHip, .rightHip, .rightShoulder],
        [.leftHip, .leftKnee, .leftAnkle], [.rightHip, .rightKnee, .rightAnkle]
    ]
}

nonisolated struct TrackedPose: Sendable {
    let joints: [BodyJoint: CGPoint]

    var torso: (center: CGPoint, length: CGFloat)? {
        guard let ls = joints[.leftShoulder], let rs = joints[.rightShoulder],
              let lh = joints[.leftHip], let rh = joints[.rightHip] else { return nil }
        let shoulder = CGPoint(x: (ls.x + rs.x) / 2, y: (ls.y + rs.y) / 2)
        let hip = CGPoint(x: (lh.x + rh.x) / 2, y: (lh.y + rh.y) / 2)
        let length = hypot(shoulder.x - hip.x, shoulder.y - hip.y)
        guard length > 0.025 else { return nil }
        return (hip, length)
    }

    func fitted(in rect: CGRect) -> Self? {
        let xs = joints.values.map(\.x)
        let ys = joints.values.map(\.y)
        guard let minX = xs.min(), let maxX = xs.max(), let minY = ys.min(), let maxY = ys.max(),
              maxX > minX, maxY > minY, rect.width > 0, rect.height > 0 else { return nil }
        let scale = min(rect.width / (maxX - minX), rect.height / (maxY - minY))
        let centerX = (minX + maxX) / 2
        let centerY = (minY + maxY) / 2
        return TrackedPose(joints: joints.mapValues {
            CGPoint(x: rect.midX + ($0.x - centerX) * scale,
                    y: rect.midY + ($0.y - centerY) * scale)
        })
    }

    func screenOrdered() -> Self {
        guard let left = joints[.leftShoulder], let right = joints[.rightShoulder], left.x > right.x else { return self }
        var ordered = joints
        let pairs: [(BodyJoint, BodyJoint)] = [
            (.leftShoulder, .rightShoulder), (.leftElbow, .rightElbow), (.leftWrist, .rightWrist),
            (.leftHip, .rightHip), (.leftKnee, .rightKnee), (.leftAnkle, .rightAnkle)
        ]
        for (a, b) in pairs {
            ordered[a] = joints[b]
            ordered[b] = joints[a]
        }
        return TrackedPose(joints: ordered)
    }
}

nonisolated struct PoseFrame: Sendable {
    let bodies: [TrackedPose]
    let imageSize: CGSize

    func projected(into preview: CGSize) -> [TrackedPose] {
        guard imageSize.width > 0, imageSize.height > 0, preview.width > 0, preview.height > 0 else { return [] }
        let zoom = max(preview.width / imageSize.width, preview.height / imageSize.height)
        let width = imageSize.width * zoom
        let height = imageSize.height * zoom
        return bodies.map { body in
            TrackedPose(joints: body.joints.mapValues {
                CGPoint(x: $0.x * width + (preview.width - width) / 2,
                        y: $0.y * height + (preview.height - height) / 2)
            })
        }
    }
}
