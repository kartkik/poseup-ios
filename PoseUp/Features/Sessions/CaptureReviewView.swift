import SwiftUI

struct CaptureReviewView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var model: CaptureReviewViewModel
    @State private var editing: StudioPhoto?
    @State private var focused: UUID

    init(photos: [StudioPhoto], latestID: UUID) {
        _model = State(initialValue: CaptureReviewViewModel(photos: photos))
        _focused = State(initialValue: latestID)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    if let photo = model.photos.first(where: { $0.id == focused }) {
                        Image(uiImage: photo.image).resizable().scaledToFit().frame(maxHeight: 340)
                            .accessibilityLabel("Selected photo preview")
                        Button("Edit photo", systemImage: "slider.horizontal.3") { editing = photo }
                    }
                    if model.photos.count > 1 {
                        LazyVGrid(columns: [GridItem(.adaptive(minimum: 84))], spacing: 12) {
                            ForEach(Array(model.photos.enumerated()), id: \.element.id) { index, photo in
                                VStack(spacing: 4) {
                                    Button { focused = photo.id } label: { PhotoThumbnail(image: photo.image) }
                                        .buttonStyle(.plain)
                                        .accessibilityLabel("Preview photo \(index + 1)")
                                        .accessibilityAddTraits(focused == photo.id ? .isSelected : [])
                                    Toggle("Save photo \(index + 1)", isOn: Binding(
                                        get: { model.selected.contains(photo.id) },
                                        set: { newValue in
                                            if newValue != model.selected.contains(photo.id) { model.toggle(photo.id) }
                                        }
                                    ))
                                    .labelsHidden()
                                    .accessibilityLabel("Include photo \(index + 1) when saving")
                                    .disabled(model.saving)
                                }
                            }
                        }
                    }
                    Button {
                        Task { await model.save() }
                    } label: {
                        Label(model.saving ? "Saving…" : model.photos.count == 1 ? "Save to Photos" : "Save selected (\(model.selected.count))", systemImage: "square.and.arrow.down")
                    }.buttonStyle(StudioButton()).disabled(model.selected.isEmpty || model.saving)
                    if let status = model.status { Text(status).font(.footnote) }
                }.padding(20)
            }
            .background(Studio.paper.ignoresSafeArea())
            .navigationTitle(model.photos.count == 1 ? "Review photo" : "Review series")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Back to camera") { dismiss() }.disabled(model.saving)
                }
            }
        }
        .preferredColorScheme(.light)
        .tint(Studio.ink)
        .foregroundStyle(Studio.ink)
        .interactiveDismissDisabled(model.saving)
        .sheet(item: $editing) { EditorView(photo: $0) }
    }
}
