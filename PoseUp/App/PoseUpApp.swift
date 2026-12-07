import SwiftUI

@main
struct PoseUpApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView(
                studio: StudioViewModel(),
                photos: PhotoViewModel(repository: LocalPhotoRepository()),
                makeCameraService: { CaptureService() }
            )
                .tint(Studio.ink)
        }
    }
}
