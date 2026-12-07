import SwiftUI

struct PoseDetailView: View {
    let studio: StudioViewModel
    let pose: Pose

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 17) {
                    PoseArtwork(pose: pose).frame(height: 330).clipShape(.rect(cornerRadius: 22))
                    Text(pose.title).font(.system(size: 42, design: .serif))
                    Label("\(pose.setup.difficulty.rawValue) · \(pose.setup.subjectCount == 1 ? "One person" : "Two people")",
                          systemImage: "person.crop.rectangle")
                        .font(.subheadline.weight(.semibold))
                    ForEach(Array(pose.directions.enumerated()), id: \.offset) { index, direction in
                        Label(direction, systemImage: "\(index + 1).circle")
                    }
                    VStack(alignment: .leading, spacing: 10) {
                        Label(pose.setup.camera, systemImage: "camera")
                        Label(pose.setup.light, systemImage: "sun.max")
                    }
                    .font(.subheadline)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(14)
                    .background(Studio.rose.opacity(0.4), in: .rect(cornerRadius: 14))
                    Button {
                        studio.openCamera(lens: pose.category == .selfie ? .front : .rear, pose: pose)
                    } label: {
                        Label("Shoot this pose", systemImage: "camera").frame(maxWidth: .infinity)
                    }.buttonStyle(StudioButton())
                    if pose.category != .selfie {
                        Button {
                            studio.openCamera(lens: .front, pose: pose)
                        } label: {
                            Label("Use front camera", systemImage: "person.crop.circle")
                                .frame(maxWidth: .infinity, minHeight: 44)
                                .contentShape(Rectangle())
                        }
                        .font(.subheadline.weight(.semibold))
                        .accessibilityIdentifier("camera.open.pose.front")
                    }
                }.padding(22)
            }.background(Studio.paper.ignoresSafeArea()).foregroundStyle(Studio.ink)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Close", systemImage: "xmark") { studio.selectedPose = nil }
                    }
                    ToolbarItem(placement: .primaryAction) {
                        Button("Save pose", systemImage: studio.saved.contains(pose.id) ? "bookmark.fill" : "bookmark") {
                            studio.toggleSave(pose)
                        }.accessibilityLabel(studio.saved.contains(pose.id) ? "Remove saved pose" : "Save pose")
                    }
                }
        }
    }
}
