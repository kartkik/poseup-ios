import Foundation

enum PoseBatch: String, CaseIterable, Identifiable {
    case women, men
    var id: Self { self }
    var title: String { self == .women ? "Women" : "Men" }

    var thumbnailTone: Double { self == .women ? 0.96 : 0.08 }

    var representative: Pose {
        switch self {
        case .women: Pose.bundledWomen[0]
        case .men: Pose.bundledMen[0]
        }
    }
}

extension Pose {
    static let bundledWomen = PoseBatches.make(.women)
    static let bundledMen = PoseBatches.make(.men)
}

private enum PoseBatches {
    private struct Stance {
        let id: String
        let title: String
        let category: PoseCategory
        let cue: String
        let framing: String
        let headOffset: Double
        let hip: (Double, Double)
        let legs: [(Double, Double)]

        init(_ id: String, _ title: String, _ category: PoseCategory, _ cue: String, _ framing: String,
             headOffset: Double, hip: (Double, Double), legs: [(Double, Double)]) {
            self.id = id
            self.title = title
            self.category = category
            self.cue = cue
            self.framing = framing
            self.headOffset = headOffset
            self.hip = hip
            self.legs = legs
        }
    }

    private struct Gesture {
        let id: String
        let title: String
        let cue: String
        let arms: [(Double, Double)]

        init(_ id: String, _ title: String, _ cue: String, _ arms: [(Double, Double)]) {
            self.id = id
            self.title = title
            self.cue = cue
            self.arms = arms
        }
    }

    private static let women: [Stance] = [
        .init("cross", "Cross-step", .standing, "Cross one foot in front and keep your weight on the back leg.", "Frame full length at waist height.",
              headOffset: -0.025, hip: (-0.015, 0), legs: [(0.51,0.73),(0.62,0.92),(0.57,0.74),(0.58,0.92)]),
        .init("pivot", "Half turn", .standing, "Turn your hips partway from the camera and keep your front knee soft.", "Leave room in front of your face.",
              headOffset: 0.06, hip: (0.055, 0.01), legs: [(0.44,0.72),(0.39,0.90),(0.65,0.76),(0.68,0.94)]),
        .init("point", "Pointed toe", .standing, "Set one foot just out to the side and point the toe.", "Keep the pointed foot inside the frame.",
              headOffset: -0.045, hip: (-0.055, 0.01), legs: [(0.41,0.73),(0.40,0.93),(0.61,0.74),(0.76,0.87)]),
        .init("lean", "Side lean", .standing, "Shift your hips to one side while gently leaning the other way.", "Keep the camera level, around waist height.",
              headOffset: -0.1, hip: (0.09, 0), legs: [(0.51,0.76),(0.48,0.94),(0.69,0.75),(0.66,0.92)]),
        .init("step-in", "Step toward lens", .moving, "Take a short step toward the camera and soften the front knee.", "Leave extra room at the bottom for the approaching foot.",
              headOffset: 0.015, hip: (0, -0.01), legs: [(0.47,0.75),(0.46,0.96),(0.59,0.69),(0.65,0.80)]),
        .init("sweep", "Sweep step", .moving, "Sweep one foot out during a slow turn, keeping the other foot planted.", "Shoot wide enough to include the moving leg.",
              headOffset: 0.09, hip: (-0.035, -0.02), legs: [(0.39,0.73),(0.35,0.94),(0.70,0.69),(0.81,0.86)]),
        .init("bench", "Bench edge", .seated, "Sit near the edge of a bench and angle both knees away from the camera.", "Shoot from around seated eye level.",
              headOffset: 0.025, hip: (-0.045, 0.08), legs: [(0.53,0.74),(0.60,0.92),(0.68,0.69),(0.70,0.89)]),
        .init("ankles", "Crossed ankles", .seated, "Sit upright, angle both knees the same way, then cross your ankles.", "Frame low enough to show the crossed ankles.",
              headOffset: -0.045, hip: (0.06, 0.09), legs: [(0.39,0.77),(0.53,0.91),(0.55,0.76),(0.46,0.94)]),
        .init("side-seat", "Side seat", .seated, "Turn sideways on the seat, with your farther foot slightly behind.", "Leave some breathing room in the direction of your knees.",
              headOffset: 0.1, hip: (-0.08, 0.07), legs: [(0.29,0.73),(0.20,0.91),(0.48,0.69),(0.44,0.88)])
    ]

    private static let men: [Stance] = [
        .init("split", "Split stance", .standing, "Stand with one foot a little forward and your shoulders level.", "Shoot from waist height for a full-length frame.",
              headOffset: -0.014, hip: (0.02, -0.015), legs: [(0.38,0.75),(0.31,0.96),(0.64,0.71),(0.69,0.86)]),
        .init("anchor", "Wide stance", .standing, "Set your feet just wider than your shoulders and soften both knees.", "Keep the camera centered so the stance reads evenly.",
              headOffset: 0.05, hip: (0, 0.03), legs: [(0.33,0.75),(0.27,0.92),(0.68,0.74),(0.75,0.92)]),
        .init("rail", "Rail lean", .standing, "Lean your weight back slightly and rest one heel forward.", "Leave extra space below the forward heel.",
              headOffset: -0.09, hip: (-0.07, 0.02), legs: [(0.37,0.74),(0.31,0.88),(0.60,0.78),(0.72,0.95)]),
        .init("wall-step", "One foot up", .standing, "Rest one foot on a low step while the other leg supports your weight.", "Include the low step and both shoes.",
              headOffset: 0.012, hip: (0.075, -0.025), legs: [(0.34,0.64),(0.33,0.81),(0.66,0.75),(0.66,0.96)]),
        .init("across", "Across the frame", .moving, "Walk across the frame with a short, natural stride.", "Leave room ahead of the leading foot.",
              headOffset: -0.068, hip: (-0.01, 0.04), legs: [(0.29,0.71),(0.16,0.91),(0.64,0.72),(0.79,0.87)]),
        .init("lookback", "Turning step", .moving, "Turn your upper body back toward the lens just after your trailing heel lifts.", "Give the torso and lifted heel room in the frame.",
              headOffset: 0.105, hip: (0.045, 0.02), legs: [(0.48,0.74),(0.45,0.95),(0.73,0.67),(0.77,0.82)]),
        .init("edge", "Forward seat", .seated, "Sit near the edge and plant both feet wide before leaning in slightly.", "Shoot near seated eye level with both feet visible.",
              headOffset: -0.016, hip: (0.02, 0.11), legs: [(0.33,0.76),(0.29,0.96),(0.73,0.75),(0.77,0.94)]),
        .init("offset", "Offset seat", .seated, "Sit diagonally and place one foot slightly farther out than the other.", "Keep some space in front of the extended foot.",
              headOffset: 0.11, hip: (-0.02, 0.125), legs: [(0.37,0.74),(0.44,0.92),(0.74,0.73),(0.80,0.88)]),
        .init("low-step", "Low step seat", .seated, "Sit on a low step and raise one knee by bringing that foot closer in.", "Include the seat and both knee positions.",
              headOffset: -0.08, hip: (0.055, 0.142), legs: [(0.38,0.69),(0.32,0.86),(0.69,0.79),(0.70,0.97)])
    ]

    private static let womenGestures: [Gesture] = [
        .init("low", "Loose arms", "Drop both arms and let your fingertips hang loosely.", [(0.33,0.46),(0.32,0.61),(0.67,0.47),(0.69,0.62)]),
        .init("waist", "Hand at waist", "Place one hand lightly at your waist and let the other arm fall.", [(0.27,0.47),(0.43,0.53),(0.67,0.47),(0.69,0.62)]),
        .init("ear", "Hand near ear", "Lift one hand toward your ear, leaving a gap under the elbow.", [(0.25,0.38),(0.41,0.22),(0.65,0.49),(0.69,0.62)]),
        .init("collar", "Collar touch", "Bring one hand toward the opposite collarbone with a loose wrist.", [(0.29,0.45),(0.56,0.31),(0.66,0.48),(0.67,0.61)]),
        .init("reach", "Open arm", "Lift one arm away from your body, bending the elbow and relaxing the wrist.", [(0.34,0.49),(0.35,0.62),(0.76,0.40),(0.87,0.29)]),
        .init("fold", "Hands together", "Bring your hands loosely together below your waist.", [(0.30,0.48),(0.48,0.59),(0.68,0.48),(0.51,0.60)])
    ]

    private static let menGestures: [Gesture] = [
        .init("relaxed", "Relaxed arms", "Let both arms hang with a little air between your elbows and ribs.", [(0.31,0.47),(0.29,0.62),(0.70,0.47),(0.70,0.64)]),
        .init("pocket", "One hand in", "Hook the thumb of one hand near a pocket and leave the other hand loose.", [(0.26,0.47),(0.43,0.58),(0.69,0.45),(0.72,0.61)]),
        .init("cuff", "Adjust a cuff", "Use one hand to lightly touch the opposite cuff, keeping your wrists low.", [(0.32,0.48),(0.56,0.54),(0.67,0.48),(0.47,0.55)]),
        .init("lapel", "Lapel hold", "Bring one hand to your collar or jacket and leave the elbow low.", [(0.31,0.49),(0.28,0.63),(0.70,0.49),(0.57,0.34)]),
        .init("fold", "Folded arms", "Fold your arms gently below your chest and lower your shoulders.", [(0.28,0.44),(0.59,0.39),(0.73,0.45),(0.39,0.40)]),
        .init("swing", "Offset arms", "Bring one forearm slightly forward and extend the other arm back.", [(0.24,0.48),(0.21,0.54),(0.73,0.45),(0.63,0.38)])
    ]

    static func make(_ batch: PoseBatch) -> [Pose] {
        let stances = batch == .women ? women : men
        let gestures = batch == .women ? womenGestures : menGestures
        return stances.flatMap { stance in
            gestures.map { gesture in
                let seated = stance.category == .seated
                let torsoDrop = seated ? 0.065 : 0
                let chestShift = stance.headOffset * 0.52
                let leftShoulder = batch == .women ? 0.40 : 0.37
                let rightShoulder = 1 - leftShoulder
                func point(_ x: Double, _ y: Double) -> CGPoint { CGPoint(x: x, y: y) }
                let arms = gesture.arms.map { point($0.0 + chestShift, $0.1 + torsoDrop) }
                let legs = stance.legs.map { point($0.0, $0.1) }
                let points = [
                    point(0.50 + stance.headOffset, 0.18 + torsoDrop),
                    point(0.50 + chestShift, 0.30 + torsoDrop),
                    point(leftShoulder + chestShift, 0.34 + torsoDrop),
                    arms[0], arms[1],
                    point(rightShoulder + chestShift, 0.34 + torsoDrop), arms[2], arms[3],
                    point(0.45 + stance.hip.0, 0.57 + stance.hip.1), legs[0], legs[1],
                    point(0.55 + stance.hip.0, 0.57 + stance.hip.1), legs[2], legs[3]
                ]
                let id = "\(batch.rawValue).\(stance.id).\(gesture.id)"
                return Pose(id: id,
                            title: "\(stance.title) · \(gesture.title)",
                            category: stance.category,
                            directions: [stance.cue, gesture.cue, "Hold the pose for a beat and keep your shoulders relaxed."],
                            art: "Pose-\(id)", stance: points,
                            setup: .init(difficulty: stance.category == .moving ? .intermediate : .beginner,
                                         tags: [batch.title, stance.title, gesture.title, "solo", "full body"],
                                         camera: stance.framing, light: "Start with soft, even light across your face."),
                            batch: batch)
            }
        }
    }
}
