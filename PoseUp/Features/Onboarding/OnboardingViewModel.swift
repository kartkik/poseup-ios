import Observation

@Observable
final class OnboardingViewModel {
    enum Step: Int, CaseIterable {
        case collection, pose, guide, bestShots, editor, ready

        var title: String {
            switch self {
            case .collection: "What would you like to shoot?"
            case .pose: "Find a pose for the moment"
            case .guide: "Get into the frame"
            case .bestShots: "Find your strongest shot"
            case .editor: "Make the finishing touches"
            case .ready: "Your first shoot is ready"
            }
        }

        var detail: String {
            switch self {
            case .collection: "Choose which collection to see first. You can browse every pose anytime."
            case .pose: "Browse poses with a reference, simple directions, and a guide you can take into the camera."
            case .guide: "Line up with the guide, listen for framing cues, or use a timer to shoot hands-free."
            case .bestShots: "Compare photos from a shoot with on-device suggestions, then choose what to keep."
            case .editor: "Try a look, adjust light and color, or crop and straighten. Your original stays in your library."
            case .ready: "Try one free pose from start to finish. PoseUp will ask for camera access when you start shooting."
            }
        }

        var button: String { self == .ready ? "Try my first pose" : "Continue" }
    }

    private(set) var step = Step.collection
    private(set) var batch: PoseBatch?
    private(set) var chosen = false

    init(preferred: PoseBatch?) {
        batch = preferred
        chosen = preferred != nil
    }

    var sample: Pose { batch?.representative ?? Pose.originals[0] }
    var canAdvance: Bool { step != .collection || chosen }

    func select(_ collection: PoseBatch?) {
        batch = collection
        chosen = true
    }

    func next() {
        if canAdvance, let next = Step(rawValue: step.rawValue + 1) { step = next }
    }

    func back() {
        if let previous = Step(rawValue: step.rawValue - 1) { step = previous }
    }
}

