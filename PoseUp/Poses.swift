import SwiftUI

enum PoseCategory: String, CaseIterable, Identifiable {
    case standing = "Standing", seated = "Seated", mirror = "Mirror", moving = "Movement", selfie = "Selfie", together = "Together"
    var id: Self { self }
}

struct Pose: Identifiable {
    let id: String
    let title: String
    let category: PoseCategory
    let directions: [String]
    let art: String?
    let stance: [CGPoint]
    let setup: Setup
    var batch: PoseBatch? = nil

    struct Setup {
        enum Difficulty: String { case beginner = "Beginner", intermediate = "Intermediate" }
        let difficulty: Difficulty
        let tags: [String]
        let camera: String
        let light: String
        var subjectCount = 1
    }

    func matches(_ query: String) -> Bool {
        let fields = [title, category.rawValue] + setup.tags
        return query.split(whereSeparator: \.isWhitespace).allSatisfy { word in
            fields.contains { $0.localizedCaseInsensitiveContains(String(word)) }
        }
    }

    static let upright = points([(0.50,0.18),(0.50,0.30),(0.40,0.33),(0.36,0.49),(0.42,0.58),(0.60,0.33),(0.65,0.48),(0.56,0.55),(0.48,0.57),(0.42,0.75),(0.38,0.92),(0.55,0.58),(0.60,0.75),(0.64,0.91)])
    static let seated = points([(0.48,0.24),(0.49,0.36),(0.39,0.39),(0.32,0.55),(0.38,0.67),(0.58,0.38),(0.65,0.52),(0.70,0.60),(0.43,0.64),(0.35,0.74),(0.43,0.9),(0.55,0.65),(0.68,0.60),(0.75,0.86)])
    static let mirror = points([(0.52,0.20),(0.50,0.31),(0.40,0.34),(0.33,0.49),(0.36,0.61),(0.60,0.34),(0.70,0.39),(0.63,0.24),(0.47,0.57),(0.42,0.74),(0.39,0.91),(0.55,0.58),(0.64,0.73),(0.56,0.91)])
    static let stride = points([(0.50,0.18),(0.51,0.30),(0.43,0.34),(0.34,0.48),(0.29,0.56),(0.59,0.33),(0.65,0.47),(0.58,0.54),(0.47,0.57),(0.38,0.72),(0.28,0.89),(0.55,0.58),(0.65,0.71),(0.74,0.89)])
    static let close = points([(0.51,0.35),(0.50,0.62),(0.27,0.68),(0.16,0.81),(0.08,0.94),(0.74,0.66),(0.84,0.81),(0.92,0.94),(0.43,0.96),(0.42,1.04),(0.42,1.10),(0.57,0.96),(0.58,1.04),(0.59,1.10)])

    private static func points(_ values: [(Double, Double)]) -> [CGPoint] {
        values.map { CGPoint(x: $0.0, y: $0.1) }
    }

    static let originals = [
        Pose(id: "wall", title: "The wall lean", category: .standing, directions: ["Rest one shoulder against the wall.", "Slip one hand into a pocket.", "Lower your chin and look just past the camera."], art: "Wall", stance: upright,
             setup: .init(difficulty: .beginner, tags: ["solo", "travel", "street", "full body"],
                          camera: "Hold the camera around waist height and leave both shoes in frame.",
                          light: "Find open shade or soft light from one side.")),
        Pose(id: "stairs", title: "Take a seat", category: .seated, directions: ["Sit near the edge of a step.", "Bring one knee up and rest your wrist on it.", "Angle your shoulders slightly toward the light."], art: "Stairs", stance: seated,
             setup: .init(difficulty: .beginner, tags: ["solo", "travel", "stairs", "portrait"],
                          camera: "Shoot near seated eye level and keep the foreground steps in frame.",
                          light: "Choose an evenly lit staircase.")),
        Pose(id: "mirror", title: "Mirror moment", category: .mirror, directions: ["Hold your phone around shoulder height.", "Shift your weight onto one leg.", "Leave a little space between your elbow and waist."], art: "Mirror", stance: mirror,
             setup: .init(difficulty: .beginner, tags: ["selfie", "outfit", "full body"],
                          camera: "Stand far enough from the mirror to frame your shoes and leave room above your head.",
                          light: "Face a bright window or lamp beside the mirror.")),
        Pose(id: "stride", title: "Slow stride", category: .moving, directions: ["Take a small step across the frame.", "Let your arms swing naturally.", "Look where you’re walking."], art: "Pose-stride", stance: stride,
             setup: .init(difficulty: .intermediate, tags: ["solo", "travel", "street", "walking", "candid"],
                          camera: "Frame wide so there is room ahead of the direction of travel.",
                          light: "Choose open shade to keep the light even through the step.")),
        Pose(id: "window", title: "Window light", category: .selfie, directions: ["Face a window at a slight angle.", "Lift the phone just above eye level.", "Relax your jaw and breathe out."], art: "Pose-window", stance: close,
             setup: .init(difficulty: .beginner, tags: ["selfie", "portrait", "indoors", "headshot"],
                          camera: "Take a chest-up portrait. Keep the phone slightly above eye level.",
                          light: "Turn partway toward a window with soft daylight.")),
        Pose(id: "together", title: "Side by side", category: .together, directions: ["Stand close with your shoulders touching.", "Turn slightly toward each other.", "Look at each other between shots."], art: "Pose-together", stance: upright,
             setup: .init(difficulty: .beginner, tags: ["couples", "friends", "travel", "duo"],
                          camera: "Use a straight-on frame with room on both sides of the pair.",
                          light: "Place both subjects in the same light.", subjectCount: 2)),
        Pose(id: "over", title: "Over the shoulder", category: .standing, directions: ["Turn your hips away from the lens.", "Look back over the shoulder closest to the camera.", "Keep your shoulders low."], art: "Pose-over", stance: upright,
             setup: .init(difficulty: .intermediate, tags: ["solo", "portrait", "fashion", "street"],
                          camera: "Frame from the waist up and leave space in the direction of the gaze.",
                          light: "Place a window or soft light on the side you turn toward.")),
        Pose(id: "cafe", title: "Café break", category: .seated, directions: ["Sit diagonally to the camera.", "Rest one forearm on the table.", "Look out toward the light."], art: "Pose-cafe", stance: seated,
             setup: .init(difficulty: .beginner, tags: ["coffee", "lifestyle", "portrait", "indoors"],
                          camera: "Shoot at seated eye level and keep enough table in frame to show the setting.",
                          light: "Pick the seat nearest a window."))
    ]

    static let library = originals + bundledWomen + bundledMen
}

