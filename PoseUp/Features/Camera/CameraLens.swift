nonisolated enum CameraLens: String, CaseIterable, Sendable {
    case front, rear

    var title: String { self == .front ? "Front camera" : "Rear camera" }
    var opposite: Self { self == .front ? .rear : .front }
}


nonisolated struct CameraMirroring: Sendable {
    var front = true
    var rear = false

    subscript(_ lens: CameraLens) -> Bool {
        get { lens == .front ? front : rear }
        set {
            if lens == .front { front = newValue }
            else { rear = newValue }
        }
    }
}

nonisolated struct CameraConfiguration: Sendable {
    let lens: CameraLens
    let mirrored: Bool
    let supportsMirroring: Bool
}
