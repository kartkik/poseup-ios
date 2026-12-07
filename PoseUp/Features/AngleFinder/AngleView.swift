import PhotosUI
import SwiftUI

struct AngleView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var model = AngleViewModel()
    let save: (String) -> Void

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 17) {
                    Text("Find your angles").font(.system(size: 43, design: .serif))
                    Text("Take or add a portrait for each angle in the same light. PoseUp compares face capture quality on your iPhone.")
                    ForEach(AngleViewModel.angles, id: \.self) { angle in
                        AngleInput(title: angle, complete: model.scores[angle] != nil, busy: model.busy.contains(angle)) {
                            await model.analyze($0, angle: angle)
                        }
                    }
                    if let error = model.error { Text(error).font(.footnote) }
                    if model.scores.count > 1, let best = model.best {
                        Text("Strongest angle in this set").font(.headline)
                        Text(best).font(.system(size: 32, design: .serif))
                        Button("Use for pose picks") { save(best); dismiss() }
                            .buttonStyle(StudioButton()).disabled(!model.busy.isEmpty)
                    }
                }.padding(22)
            }.background(Studio.paper.ignoresSafeArea()).foregroundStyle(Studio.ink)
                .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Close") { dismiss() } } }
        }
    }
}

private struct AngleInput: View {
    @State private var item: PhotosPickerItem?
    @State private var showsCamera = false
    @State private var cameraUnavailable = false
    let title: String
    let complete: Bool
    let busy: Bool
    let analyze: (Data?) async -> Void

    var body: some View {
        HStack(spacing: 12) {
            PhotosPicker(selection: $item, matching: .images) {
                HStack {
                    Label(title, systemImage: complete ? "checkmark.circle.fill" : "face.smiling")
                    Spacer()
                    if busy { ProgressView() }
                    else { Text(complete ? "Replace" : "Add photo").font(.subheadline.weight(.medium)) }
                }.frame(maxWidth: .infinity, minHeight: 44).contentShape(Rectangle())
            }.buttonStyle(StudioPressStyle())
            Button {
                if UIImagePickerController.isSourceTypeAvailable(.camera) { showsCamera = true }
                else { cameraUnavailable = true }
            } label: {
                Image(systemName: "camera").frame(width: 44, height: 44)
            }.buttonStyle(.plain).accessibilityLabel("Take portrait for \(title)")
        }
        .padding(.leading, 16)
        .padding(.vertical, 8)
        .background(Studio.rose.opacity(0.65), in: .rect(cornerRadius: 16))
        .disabled(busy)
        .task(id: item) {
            guard let item else { return }
            let data = try? await item.loadTransferable(type: Data.self)
            await analyze(data)
            self.item = nil
        }
        .fullScreenCover(isPresented: $showsCamera) {
            SystemCameraPicker(preferFront: true) { data in
                showsCamera = false
                if let data { Task { await analyze(data) } }
            }.ignoresSafeArea()
        }
        .alert("Camera unavailable", isPresented: $cameraUnavailable) { Button("OK", role: .cancel) {} }
    }
}
