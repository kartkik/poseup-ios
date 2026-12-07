import UIKit

struct StudioPhoto: Identifiable {
    let id: UUID
    let image: UIImage
    let data: Data
    let file: URL?
}

struct RankedPhoto: Identifiable {
    let photo: StudioPhoto
    let score: Double
    let reason: String
    var id: UUID { photo.id }
}

