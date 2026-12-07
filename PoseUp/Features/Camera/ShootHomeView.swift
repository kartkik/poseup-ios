import SwiftUI

struct ShootHomeView: View {
    let studio: StudioViewModel
    let onCapture: (Data) -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                Text("Behind the lens").font(.system(size: 46, design: .serif))
                Text("Shoot with a framing guide and spoken cues, or capture with the system camera.")
                CameraLaunchCard(title: "Front camera", subtitle: "Selfies, pose guides, and soft light", icon: "person.crop.circle") {
                    studio.openCamera(lens: .front)
                }.accessibilityIdentifier("camera.open.front")
                CameraLaunchCard(title: "Rear camera", subtitle: "Tripod shoots and hands-free series", icon: "viewfinder") {
                    studio.openCamera(lens: .rear)
                }.accessibilityIdentifier("camera.open.rear")
                SystemCameraCard(onCapture: onCapture)
                Button("Choose a pose first") { studio.tab = .poses; studio.onlySaved = false }
                    .font(.subheadline.weight(.semibold))
            }.padding(22)
        }
    }
}
