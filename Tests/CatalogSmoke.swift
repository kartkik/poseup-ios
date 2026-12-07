import CoreImage
import Foundation
import ImageIO

@main
struct CatalogSmoke {
    @MainActor
    static func main() throws {
        let suite = "PoseUp.CatalogSmoke.\(UUID())"
        let defaults = try require(UserDefaults(suiteName: suite), "Isolated preferences")
        defer { defaults.removePersistentDomain(forName: suite) }

        defaults.set(["wall"], forKey: "savedPoses")
        defaults.set("Straight on", forKey: "portraitAngle")
        defaults.set("mirror", forKey: "poseup.shootStyle")
        defaults.set(1, forKey: "poseup.onboardingVersion")
        let studio = StudioViewModel(preferences: defaults)

        try check(studio.showsFirstShoot, "Previously onboarded users see the revised tour")
        try check(studio.saved == ["wall"], "Existing favorites load")
        try check(studio.angle == "Straight on", "Existing portrait angle loads")
        try check(studio.shootStyle == .mirror, "Existing style loads")
        try check(Set(Pose.library.map(\.id)).count == Pose.library.count, "Pose IDs are unique")
        let added = Pose.bundledWomen + Pose.bundledMen
        let geometry = added.map { $0.stance.map { "\($0.x),\($0.y)" }.joined(separator: ";") }
        try check(added.count == 108 && Set(geometry).count == added.count, "All 108 new pose guides have distinct geometry")

        for batch in PoseBatch.allCases {
            studio.batchFilter = batch
            try check(studio.poses.count == 54, "Each collection has 54 poses")
            try check(studio.poses.allSatisfy { $0.batch == batch }, "Collections do not leak into one another")
            try check(studio.poses.allSatisfy { $0.stance.count == 14 && $0.directions.count == 3 }, "Each new pose has a guide and three cues")
        }

        studio.batchFilter = nil
        studio.search = "SOLO   TRAVEL"
        try check(studio.poses.map(\.id) == ["wall", "stairs", "stride"], "Search combines tags and ignores case and spacing")
        studio.search = "couples"
        try check(studio.poses.map(\.id) == ["together"], "Couples are discoverable by search")

        let onboarding = OnboardingViewModel(preferred: nil)
        onboarding.next()
        try check(onboarding.step == .collection, "The tutorial waits for a choice")
        onboarding.select(.men)
        onboarding.next()
        try check(onboarding.step == .pose && onboarding.sample.batch == .men, "The preview reflects the collection")
        onboarding.back()
        try check(onboarding.step == .collection && onboarding.batch == .men, "Back preserves the choice")
        onboarding.select(nil)
        for _ in 0..<10 { onboarding.next() }
        try check(onboarding.step == .ready && onboarding.sample.id == "wall", "Both collections can reach the starter")

        studio.finishOnboarding(batch: .women)
        let reopened = StudioViewModel(preferences: defaults)
        try check(!reopened.showsFirstShoot && reopened.preferredBatch == .women, "Onboarding completion and preference persist")
        try check(reopened.recommendations.allSatisfy { $0.batch == .women }, "Explore honors the preference")
        try check(reopened.saved == ["wall"] && reopened.angle == "Straight on", "Onboarding preserves prior preferences")

        reopened.openCamera(lens: .front)
        try check(reopened.cameraRoute?.lens == .front && reopened.cameraRoute?.pose == nil,
                  "Shoot can open the front lens directly")
        reopened.cameraRoute = nil
        reopened.selectedPose = Pose.originals[0]
        reopened.openCamera(lens: .front, pose: Pose.originals[0])
        try check(reopened.selectedPose == nil && reopened.cameraRoute == nil,
                  "Pose sheet dismisses before presenting camera")
        reopened.poseSheetDidDismiss()
        try check(reopened.cameraRoute?.lens == .front && reopened.cameraRoute?.pose?.id == "wall",
                  "Front camera preserves the selected pose")
        try check(CameraLens.front.opposite == .rear && CameraLens.rear.opposite == .front, "Lens switching works in both directions")

        var mirrors = CameraMirroring()
        try check(mirrors[.front] && !mirrors[.rear], "Front and rear mirror defaults differ")
        mirrors[.front] = false
        mirrors[.rear] = true
        try check(!mirrors[.front] && mirrors[.rear], "Mirror selection is independent by lens")

        let reference = LivePoseCoach.reference(Pose.originals[0].stance)
        let body = TrackedPose(joints: reference.joints.mapValues {
            CGPoint(x: $0.x * 400 + 72, y: $0.y * 400 + 55)
        })
        let preview = CGSize(width: 400, height: 540)
        func feedback(_ body: TrackedPose) -> LivePoseCoach.Cue {
            LivePoseCoach.cue(bodies: [body], preview: preview, target: reference, closeUp: false, group: false)
        }
        try check(feedback(body) == .aligned, "A scaled and translated matching pose aligns")
        var lowered = body.joints
        if let wrist = lowered[.leftWrist] {
            lowered[.leftWrist] = CGPoint(x: wrist.x, y: wrist.y + 48)
        }
        try check(feedback(TrackedPose(joints: lowered)) == .raiseHand("left"), "A lowered wrist generates a direction based on the frame")
        lowered[.leftWrist] = nil
        try check(feedback(TrackedPose(joints: lowered)) == .showBody, "Missing landmarks do not count as aligned")
        try check(LivePoseCoach.nearest(to: body, candidates: [("walk", LivePoseCoach.reference(Pose.stride)), ("wall", reference)]) == "wall",
                  "Automatic suggestion follows the observed stance")
        let targetBox = CGRect(x: 45, y: 80, width: 210, height: 400)
        let fitted = try require(reference.fitted(in: targetBox), "Reference fits a target guide region")
        let tolerantBounds = targetBox.insetBy(dx: -0.001, dy: -0.001)
        try check(fitted.joints.values.allSatisfy { tolerantBounds.contains($0) },
                  "Target outline stays inside its guide region")
        let wideImage = PoseFrame(bodies: [TrackedPose(joints: [.head: CGPoint(x: 0.25, y: 0.5)])],
                                  imageSize: CGSize(width: 200, height: 100))
        try check(wideImage.projected(into: CGSize(width: 100, height: 100)).first?.joints[.head] == CGPoint(x: 0, y: 50),
                  "Live overlay accounts for aspect-fill cropping")

        let image = CIImage(color: CIColor(red: 0.6, green: 0.3, blue: 0.2))
            .cropped(to: CGRect(x: 0, y: 0, width: 120, height: 80))
        var recipe = EditRecipe()
        try check(EditorRenderer.render(image, recipe: recipe).extent.size == image.extent.size, "Default recipe preserves dimensions")
        recipe.turns = 1
        try check(EditorRenderer.render(image, recipe: recipe).extent.size == CGSize(width: 80, height: 120), "Rotation swaps axes")
        recipe.crop = .square
        recipe.straighten = 13
        recipe.flipped = true
        recipe.look = .daylight
        recipe.intensity = 0.4
        let output = EditorRenderer.render(image, recipe: recipe)
        try check(output.extent.size == CGSize(width: 80, height: 80), "Straighten and crop produce the expected frame")
        let space = try require(CGColorSpace(name: CGColorSpace.sRGB), "sRGB color space")
        let data = try require(CIContext().jpegRepresentation(of: image, colorSpace: space, options: [:]), "Input JPEG")
        let exported = try require(EditorRenderer.jpeg(data, recipe: recipe), "Edited JPEG")
        let decoded = try require(CIImage(data: exported), "Decoded export")
        try check(decoded.extent.size == CGSize(width: 80, height: 80), "Full-resolution export matches edited framing")
        if let assetPath = CommandLine.arguments.dropFirst().first {
            try verifyPhotography(at: URL(fileURLWithPath: assetPath, isDirectory: true))
        }
        print("PoseUp catalog, onboarding, and editor smoke tests passed.")
    }

    private static func verifyPhotography(at root: URL) throws {
        struct ImageSet: Decodable {
            struct Entry: Decodable { let filename: String? }
            let images: [Entry]
        }

        var seenPhotos: Set<Data> = []
        for pose in Pose.library {
            let art = try require(pose.art, "Missing photo asset name for \(pose.id)")
            let folder = root.appending(path: "\(art).imageset", directoryHint: .isDirectory)
            let contents = try Data(contentsOf: folder.appending(path: "Contents.json"))
            let images = try JSONDecoder().decode(ImageSet.self, from: contents).images
            let filename = try require(images.compactMap(\.filename).first, "Missing photo file for \(pose.id)")
            let url = folder.appending(path: filename)
            let data = try Data(contentsOf: url)
            try check(seenPhotos.insert(data).inserted, "Photo is repeated for \(pose.id)")
            let source = try require(CGImageSourceCreateWithData(data as CFData, nil), "Photo is unreadable for \(pose.id)")
            let photo = try require(CGImageSourceCreateImageAtIndex(source, 0, nil), "Photo does not decode for \(pose.id)")
            try check(min(photo.width, photo.height) >= 300, "Photo is too small for \(pose.id)")
        }
        print("Verified \(seenPhotos.count) distinct catalog photos.")
    }

    private static func check(_ passed: Bool, _ message: String) throws {
        if !passed { throw Failure(message: message) }
    }

    private static func require<T>(_ value: T?, _ message: String) throws -> T {
        guard let value else { throw Failure(message: message) }
        return value
    }

    private struct Failure: Error {
        let message: String
    }
}
