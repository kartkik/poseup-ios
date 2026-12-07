import SwiftUI

struct PoseCard: View {
    let pose: Pose
    let height: CGFloat
    let select: () -> Void

    var body: some View {
        Button(action: select) {
            VStack(alignment: .leading, spacing: 5) {
                PoseArtwork(pose: pose).frame(height: height).clipShape(.rect(cornerRadius: 16))
                Text(pose.title).font(.headline)
                Text(pose.category.rawValue).font(.caption)
            }.frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(Rectangle())
        }.buttonStyle(StudioPressStyle())
    }
}
