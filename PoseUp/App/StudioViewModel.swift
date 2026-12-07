import Foundation
import Observation

@Observable
final class StudioViewModel {
    private static let onboardingVersion = 2
    private let preferences: UserDefaults
    private(set) var showsFirstShoot: Bool
    let shootStyle: ShootStyle?
    private(set) var preferredBatch: PoseBatch?

    init(preferences: UserDefaults = .standard) {
        self.preferences = preferences
        showsFirstShoot = preferences.integer(forKey: "poseup.onboardingVersion") < Self.onboardingVersion
        preferredBatch = preferences.string(forKey: "poseup.preferredBatch").flatMap(PoseBatch.init(rawValue:))
        shootStyle = preferences.string(forKey: "poseup.shootStyle").flatMap(ShootStyle.init(rawValue:))
        saved = Set(preferences.stringArray(forKey: "savedPoses") ?? [])
        angle = preferences.string(forKey: "portraitAngle")
    }

    enum Tab: String, CaseIterable {
        case discover = "Explore", poses = "Poses", camera = "Shoot", photos = "Photos", profile = "You"
        var icon: String {
            switch self {
            case .discover: "sparkle"
            case .poses: "rectangle.grid.2x2"
            case .camera: "camera"
            case .photos: "photo.on.rectangle"
            case .profile: "person.crop.circle"
            }
        }
    }

    var tab = Tab.discover
    var category: PoseCategory?
    var batchFilter: PoseBatch?
    var onlySaved = false
    var search = ""
    var selectedPose: Pose?
    struct CameraRoute: Identifiable {
        let id = UUID()
        let pose: Pose?
        let lens: CameraLens
    }

    var cameraRoute: CameraRoute?
    private var cameraAfterPoseSheet: CameraRoute?

    func openCamera(lens: CameraLens, pose: Pose? = nil) {
        let route = CameraRoute(pose: pose, lens: lens)
        if selectedPose != nil {
            cameraAfterPoseSheet = route
            selectedPose = nil
        } else {
            cameraRoute = route
        }
    }

    func poseSheetDidDismiss() {
        if let route = cameraAfterPoseSheet {
            cameraAfterPoseSheet = nil
            cameraRoute = route
        }
    }

    func openSavedPoses() {
        tab = .poses
        search = ""
        category = nil
        batchFilter = nil
        onlySaved = true
    }
    var saved: Set<String>
    var angle: String?
    var poses: [Pose] {
        Pose.library.filter {
            (category == nil || $0.category == category) &&
            (batchFilter == nil || $0.batch == batchFilter) &&
            (!onlySaved || saved.contains($0.id)) &&
            $0.matches(search)
        }
    }
    var recommendations: [Pose] {
        if let preferredBatch {
            let entries = preferredBatch == .women ? Pose.bundledWomen : Pose.bundledMen
            return entries.enumerated().compactMap { $0.offset.isMultiple(of: 6) ? $0.element : nil }
        }
        if let shootStyle {
            let matches = shootStyle.preferredCategories.flatMap { category in
                Pose.library.filter { $0.category == category }
            }
            return Array(matches.prefix(12))
        }
        guard let angle else { return Array(Pose.library.prefix(3)) }
        return Array(Pose.library.filter { angle == "Straight on" ? [.selfie, .mirror].contains($0.category) : [.standing, .seated].contains($0.category) }.prefix(12))
    }
    var tip: String {
        let tips = ["Turn toward a window for soft, even light.", "Leave some space above your head so the frame can breathe.", "Exhale just before the shutter to relax your shoulders.", "Move your weight to one leg for a gentler stance.", "Step away from the wall to give your background depth."]
        return tips[(Calendar.current.ordinality(of: .day, in: .era, for: .now) ?? 0) % tips.count]
    }

    func finishOnboarding(batch: PoseBatch?) {
        preferredBatch = batch
        preferences.set(batch?.rawValue, forKey: "poseup.preferredBatch")
        finishFirstShoot()
    }

    func finishFirstShoot() {
        preferences.set(Self.onboardingVersion, forKey: "poseup.onboardingVersion")
        showsFirstShoot = false
    }

    func replayFirstShoot() {
        tab = .discover
        showsFirstShoot = true
    }

    func toggleSave(_ pose: Pose) {
        if saved.remove(pose.id) == nil { saved.insert(pose.id) }
        preferences.set(Array(saved), forKey: "savedPoses")
    }

    func storeAngle(_ value: String) {
        angle = value
        preferences.set(value, forKey: "portraitAngle")
    }
}
