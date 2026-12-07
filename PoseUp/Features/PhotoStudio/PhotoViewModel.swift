import PhotosUI
import SwiftUI

@Observable
final class PhotoViewModel {
    private let repository: any PhotoRepository
    var photos: [StudioPhoto] = []
    var ranking: [RankedPhoto] = []
    var selected = Set<UUID>()
    var error: String?
    var comparing = false
    var importing = false
    private(set) var loadedLibrary = false
    private var removedDuringLoad = Set<UUID>()

    init(repository: any PhotoRepository) {
        self.repository = repository
    }

    func loadLibrary() async {
        guard !loadedLibrary else { return }
        let stored = await repository.load()
        guard !Task.isCancelled else { return }
        var existing = Set(photos.map(\.id)).union(removedDuringLoad)
        photos.append(contentsOf: stored.filter { existing.insert($0.id).inserted })
        removedDuringLoad.removeAll()
        loadedLibrary = true
    }

    @discardableResult
    func addCapture(_ data: Data) -> StudioPhoto? {
        guard let image = repository.thumbnail(for: data) else { error = "The captured image could not be opened."; return nil }
        let id = UUID()
        let photo: StudioPhoto
        do {
            let file = try repository.write(data, id: id)
            photo = StudioPhoto(id: id, image: image, data: data, file: file)
        } catch {
            photo = StudioPhoto(id: id, image: image, data: data, file: nil)
            self.error = "The capture is available for this session. It could not be saved to PoseUp."
        }
        photos.insert(photo, at: 0)
        return photo
    }

    func importPhotos(_ items: [PhotosPickerItem]) async {
        guard !items.isEmpty else { return }
        importing = true
        defer { importing = false }
        var added: [StudioPhoto] = []
        for item in items {
            guard let data = try? await item.loadTransferable(type: Data.self), let image = repository.thumbnail(for: data) else { continue }
            added.append(StudioPhoto(id: UUID(), image: image, data: data, file: nil))
        }
        photos.insert(contentsOf: added, at: 0)
        selected.formUnion(added.map(\.id))
        if added.count < items.count { error = "Some selected images could not be opened." }
    }

    func compare() async {
        let candidates = photos.filter { selected.contains($0.id) }
        guard candidates.count > 1, !comparing else { return }
        comparing = true
        defer { comparing = false }
        let inputs = candidates.map(\.data)
        let scores = await Task.detached(priority: .userInitiated) { inputs.map(PortraitAnalysis.quality) }.value
        guard !Task.isCancelled else { return }
        ranking = zip(candidates, scores).map { photo, value in
            RankedPhoto(photo: photo, score: value.score,
                        reason: value.hasFace ? "Estimated from face capture quality and composition." : "Estimated from overall image aesthetics.")
        }.sorted { $0.score > $1.score }
    }

    func toggleSelection(_ photo: StudioPhoto) {
        if selected.remove(photo.id) == nil { selected.insert(photo.id) }
    }

    func remove(_ photo: StudioPhoto) {
        if let file = photo.file {
            do { try repository.remove(file) }
            catch { self.error = "The photo could not be removed."; return }
        }
        if !loadedLibrary { removedDuringLoad.insert(photo.id) }
        photos.removeAll { $0.id == photo.id }
        ranking.removeAll { $0.id == photo.id }
        selected.remove(photo.id)
    }
}

