import PhotosUI
import SwiftUI

struct PhotoStudioView: View {
    let model: PhotoViewModel
    @State private var picked: [PhotosPickerItem] = []
    @State private var editing: StudioPhoto?
    @State private var showsResults = false
    @State private var removal: StudioPhoto?

    var body: some View {
        @Bindable var model = model
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("Your photos").font(.system(size: 46, design: .serif))
                Text("Compare a shoot or open a photo to edit it.").font(.subheadline)
                PhotosPicker(selection: $picked, maxSelectionCount: 20, matching: .images) {
                    Label("Import photos", systemImage: "photo.badge.plus")
                }.buttonStyle(StudioButton()).disabled(model.importing)
                if model.importing { ProgressView("Importing photos…") }
                if model.photos.isEmpty && !model.loadedLibrary {
                    ProgressView("Loading photos…")
                        .frame(maxWidth: .infinity, minHeight: 120)
                } else if model.photos.isEmpty {
                    ContentUnavailableView("No photos yet", systemImage: "photo.on.rectangle",
                                           description: Text("Import photos or take some in the Shoot tab."))
                } else {
                    HStack {
                        Button {
                            Task { await model.compare(); showsResults = !model.ranking.isEmpty }
                        } label: {
                            Label("Best Shots (\(model.selected.count))", systemImage: "sparkles")
                        }.buttonStyle(StudioButton()).disabled(model.selected.count < 2 || model.comparing || model.importing)
                        if model.comparing { ProgressView() }
                    }
                    LazyVGrid(columns: [.init(.flexible()), .init(.flexible()), .init(.flexible())], spacing: 10) {
                        ForEach(model.photos) { photo in
                            ZStack(alignment: .topTrailing) {
                                Button { editing = photo } label: {
                                    PhotoThumbnail(image: photo.image).contentShape(Rectangle())
                                }
                                .buttonStyle(StudioPressStyle())
                                .accessibilityLabel("Edit photo")
                                Button { model.toggleSelection(photo) } label: {
                                        Image(systemName: model.selected.contains(photo.id) ? "checkmark.circle.fill" : "circle")
                                            .foregroundStyle(.white).font(.title2)
                                            .frame(width: 44, height: 44).background(.black.opacity(0.46), in: Circle())
                                            .contentShape(Circle())
                                }
                                .buttonStyle(StudioPressStyle())
                                .accessibilityLabel(model.selected.contains(photo.id) ? "Deselect for comparison" : "Select for comparison")
                            }
                                .contextMenu {
                                    Button("Remove from PoseUp", systemImage: "trash", role: .destructive) { removal = photo }
                                }
                        }
                    }
                }
            }.padding(22)
        }
        .task { await model.loadLibrary() }
        .task(id: picked) {
            guard !picked.isEmpty else { return }
            await model.importPhotos(picked)
            picked = []
        }
        .sheet(item: $editing) { EditorView(photo: $0) }
        .sheet(isPresented: $showsResults) { results }
        .alert("Photo studio", isPresented: Binding(get: { model.error != nil }, set: { if !$0 { model.error = nil } })) {
            Button("OK", role: .cancel) { model.error = nil }
        } message: { Text(model.error ?? "") }
        .confirmationDialog("Remove this photo from PoseUp?", isPresented: Binding(get: { removal != nil }, set: { if !$0 { removal = nil } }), titleVisibility: .visible, presenting: removal) { photo in
            Button("Remove", role: .destructive) { model.remove(photo); removal = nil }
        }
    }

    private var results: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    Text("Best Shots").font(.system(size: 42, design: .serif))
                    Text("Use these suggestions to review your photos.").font(.subheadline)
                    ForEach(Array(model.ranking.enumerated()), id: \.element.id) { index, result in
                        HStack(spacing: 14) {
                            PhotoThumbnail(image: result.photo.image).frame(width: 84)
                            VStack(alignment: .leading, spacing: 6) {
                                Text(index == 0 ? "Post" : index < max(2, (model.ranking.count + 1) / 2) ? "Keep" : "Consider deleting").font(.headline)
                                Text(result.reason).font(.subheadline)
                            }
                            Spacer(minLength: 0)
                        }
                    }
                }.padding(22)
            }.background(Studio.paper.ignoresSafeArea()).foregroundStyle(Studio.ink)
                .toolbar { ToolbarItem(placement: .confirmationAction) { Button("Done") { showsResults = false } } }
        }
    }
}

struct PhotoThumbnail: View {
    let image: UIImage
    var body: some View {
        Color.clear.aspectRatio(0.82, contentMode: .fit).overlay {
            GeometryReader { geometry in
                Image(uiImage: image).resizable().scaledToFill()
                    .frame(width: geometry.size.width, height: geometry.size.height)
            }
        }.clipShape(.rect(cornerRadius: 13)).accessibilityHidden(true)
    }
}

