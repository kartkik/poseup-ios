enum ShootStyle: String, CaseIterable, Identifiable {
    case solo, portraits, couples, mirror
    var id: Self { self }

    var title: String {
        switch self {
        case .solo: "Solo travel"
        case .portraits: "Portraits"
        case .couples: "Couples"
        case .mirror: "Mirror selfies"
        }
    }

    var preferredCategories: [PoseCategory] {
        switch self {
        case .solo: [.standing, .moving]
        case .portraits: [.selfie, .standing, .seated]
        case .couples: [.together]
        case .mirror: [.mirror, .selfie]
        }
    }
}
