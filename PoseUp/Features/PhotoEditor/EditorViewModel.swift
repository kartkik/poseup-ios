import CoreImage
import SwiftUI

@Observable
final class EditorViewModel {
    let photo: StudioPhoto
    private(set) var recipe = EditRecipe()
    private(set) var preview: UIImage?
    private(set) var status: String?
    private(set) var exporting = false
    private var undoStack: [EditRecipe] = []
    private var redoStack: [EditRecipe] = []
    private var beforeDrag: EditRecipe?
    private let context = CIContext()
    private let thumbnail: CIImage?

    var canUndo: Bool { !undoStack.isEmpty }
    var canRedo: Bool { !redoStack.isEmpty }

    init(photo: StudioPhoto) {
        self.photo = photo
        thumbnail = CIImage(image: photo.image)
        preview = photo.image
    }

    func change(_ edit: (inout EditRecipe) -> Void) {
        let previous = recipe
        edit(&recipe)
        guard recipe != previous else { return }
        if beforeDrag == nil { record(previous) }
        updatePreview()
    }

    func setDragging(_ dragging: Bool) {
        if dragging {
            beforeDrag = recipe
        } else if let previous = beforeDrag {
            beforeDrag = nil
            if previous != recipe { record(previous) }
        }
    }

    func undo() {
        guard let previous = undoStack.popLast() else { return }
        redoStack.append(recipe)
        recipe = previous
        updatePreview()
    }

    func redo() {
        guard let next = redoStack.popLast() else { return }
        undoStack.append(recipe)
        recipe = next
        updatePreview()
    }

    private func record(_ previous: EditRecipe) {
        undoStack.append(previous)
        if undoStack.count > 40 { undoStack.removeFirst() }
        redoStack.removeAll()
    }

    private func updatePreview() {
        status = nil
        guard let thumbnail else { return }
        let output = EditorRenderer.render(thumbnail, recipe: recipe)
        if let image = context.createCGImage(output, from: output.extent) { preview = UIImage(cgImage: image) }
    }

    func save() async {
        guard !exporting else { return }
        exporting = true
        defer { exporting = false }
        let input = photo.data
        let edits = recipe
        guard let jpeg = await Task.detached(priority: .userInitiated, operation: {
            EditorRenderer.jpeg(input, recipe: edits)
        }).value else {
            status = "The edited photo could not be rendered."
            return
        }
        do {
            try await PhotoLibraryExport.save([jpeg])
            status = "Saved a copy to Photos."
        } catch PhotoLibraryExport.Failure.permissionDenied {
            status = "Allow photo library additions in Settings to export."
        } catch {
            status = "The edited photo could not be saved."
        }
    }
}

