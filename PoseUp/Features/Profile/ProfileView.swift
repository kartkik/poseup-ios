import SwiftUI

struct ProfileView: View {
    let studio: StudioViewModel
    let showAngles: () -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                Text("Your studio").font(.system(size: 46, design: .serif))
                CameraLaunchCard(title: "Guided shoot tutorial", subtitle: "Choose which poses to see first", icon: "viewfinder") {
                    studio.replayFirstShoot()
                }.accessibilityIdentifier("onboarding.replay")
                CameraLaunchCard(title: "Find your angles", subtitle: studio.angle ?? "Compare portrait angles on your iPhone", icon: "face.smiling") {
                    showAngles()
                }
                CameraLaunchCard(title: "Saved poses", subtitle: "\(studio.saved.count) saved", icon: "bookmark") {
                    studio.openSavedPoses()
                }
                VStack(alignment: .leading, spacing: 8) {
                    Label("Photo privacy", systemImage: "lock")
                        .font(.headline)
                    Text("PoseUp processes coaching, angle analysis, ranking, and editing on your iPhone. You choose which photos to import or export.")
                        .font(.subheadline)
                }.padding(16)
            }.padding(22)
        }
    }
}
