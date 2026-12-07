import Foundation
import Observation

@Observable
final class CaptureReviewViewModel {
    let photos: [StudioPhoto]
    private(set) var selected: Set<UUID>
    private(set) var status: String?
    private(set) var saving = false

    init(photos: [StudioPhoto]) {
        self.photos = photos
        selected = Set(photos.map(\.id))
    }

    func toggle(_ id: UUID) {
        if selected.remove(id) == nil { selected.insert(id) }
        status = nil
    }

    func save() async {
        guard !saving, !selected.isEmpty else { return }
        saving = true
        status = nil
        defer { saving = false }
        let images = photos.filter { selected.contains($0.id) }.map(\.data)
        do {
            try await PhotoLibraryExport.save(images)
            status = images.count == 1 ? "Saved to Photos." : "Saved \(images.count) photos."
        } catch PhotoLibraryExport.Failure.permissionDenied {
            status = "Allow PoseUp to add photos in Settings, then try again."
        } catch {
            status = "Photos could not save this selection. Try again."
        }
    }
}

