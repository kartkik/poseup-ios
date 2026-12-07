import SwiftUI

struct EditorView: View {
    enum Panel: String, CaseIterable, Identifiable {
        case looks = "Looks", light = "Light", color = "Color", crop = "Crop"
        var id: Self { self }
    }

    @Environment(\.dismiss) private var dismiss
    @State private var model: EditorViewModel
    @State private var panel = Panel.looks
    @State private var original = false

    init(photo: StudioPhoto) {
        _model = State(initialValue: EditorViewModel(photo: photo))
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    Image(uiImage: (original ? model.photo.image : model.preview) ?? model.photo.image)
                        .resizable().scaledToFit().frame(height: 320)
                        .accessibilityLabel(original ? "Original photo preview" : "Edited photo preview")
                    Button(original ? "Show edits" : "Show original", systemImage: "circle.lefthalf.filled") {
                        original.toggle()
                    }.font(.subheadline.weight(.semibold))
                    Picker("Editing tools", selection: $panel) {
                        ForEach(Panel.allCases) { Text($0.rawValue).tag($0) }
                    }.pickerStyle(.segmented)
                    Group {
                        switch panel {
                        case .looks: looks
                        case .light: light
                        case .color: color
                        case .crop: crop
                        }
                    }.disabled(model.exporting)
                    if let status = model.status { Text(status).font(.footnote) }
                }.padding(20)
            }
            .background(Studio.paper.ignoresSafeArea()).foregroundStyle(Studio.ink)
            .navigationTitle("Photo editor").navigationBarTitleDisplayMode(.inline)
            .interactiveDismissDisabled(model.exporting)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Done") { dismiss() }.disabled(model.exporting)
                }
                ToolbarItem(placement: .primaryAction) {
                    Button(model.exporting ? "Saving…" : "Save copy") { Task { await model.save() } }
                        .disabled(model.exporting)
                }
                ToolbarItemGroup(placement: .bottomBar) {
                    Button("Undo", systemImage: "arrow.uturn.backward") { model.undo() }.disabled(!model.canUndo || model.exporting)
                    Spacer()
                    Button("Reset") { model.change { $0 = EditRecipe() } }.disabled(model.recipe == EditRecipe() || model.exporting)
                    Spacer()
                    Button("Redo", systemImage: "arrow.uturn.forward") { model.redo() }.disabled(!model.canRedo || model.exporting)
                }
            }
        }
    }

    private var looks: some View {
        VStack(alignment: .leading, spacing: 12) {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack {
                    ForEach(PhotoLook.allCases) { look in
                        choice(look.rawValue, selected: model.recipe.look == look) { model.change { $0.look = look } }
                    }
                }
            }
            if model.recipe.look != .original { slider("Preset strength", \.intensity, 0...1) }
        }
    }

    private var light: some View {
        VStack(alignment: .leading, spacing: 12) {
            slider("Exposure", \.exposure, -2...2)
            slider("Contrast", \.contrast, 0.5...1.5)
            slider("Highlights", \.highlights, 0...1)
            slider("Shadows", \.shadows, 0...1)
        }
    }

    private var color: some View {
        VStack(alignment: .leading, spacing: 12) {
            slider("Saturation", \.saturation, 0...2)
            slider("Warmth", \.warmth, -1...1)
        }
    }

    private var crop: some View {
        VStack(alignment: .leading, spacing: 12) {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack {
                    ForEach(EditorCrop.allCases) { crop in
                        choice(crop.rawValue, selected: model.recipe.crop == crop) { model.change { $0.crop = crop } }
                    }
                }
            }
            slider("Straighten", \.straighten, -15...15)
            HStack(spacing: 20) {
                Button("Rotate", systemImage: "rotate.right") { model.change { $0.turns = ($0.turns + 1) % 4 } }
                Button("Flip", systemImage: "arrow.left.and.right.righttriangle.left.righttriangle.right") { model.change { $0.flipped.toggle() } }
            }.font(.subheadline.weight(.semibold))
        }
    }

    private func slider(_ title: String, _ key: WritableKeyPath<EditRecipe, Double>, _ range: ClosedRange<Double>) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title).font(.subheadline.weight(.semibold))
            Slider(value: Binding(get: { model.recipe[keyPath: key] }, set: { value in
                model.change { $0[keyPath: key] = value }
            }), in: range, onEditingChanged: model.setDragging)
            .accessibilityLabel(title)
        }
    }

    private func choice(_ title: String, selected: Bool, action: @escaping () -> Void) -> some View {
        Button(title, action: action)
            .font(.subheadline.weight(.semibold)).padding(10)
            .background(selected ? Studio.rose : .clear, in: Capsule())
            .accessibilityAddTraits(selected ? .isSelected : [])
    }
}
