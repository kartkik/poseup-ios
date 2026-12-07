import ImageIO
import UIKit

@MainActor
protocol PhotoRepository {
    func load() async -> [StudioPhoto]
    func thumbnail(for data: Data) -> UIImage?
    func write(_ data: Data, id: UUID) throws -> URL
    func remove(_ file: URL) throws
}

struct LocalPhotoRepository: PhotoRepository {
    private let directory: URL

    init(directory: URL = URL.documentsDirectory.appending(path: "PoseUpCaptures", directoryHint: .isDirectory)) {
        self.directory = directory
    }

    func load() async -> [StudioPhoto] {
        let directory = directory
        let worker = Task.detached(priority: .utility) { Self.readCaptures(in: directory) }
        let captures = await withTaskCancellationHandler {
            await worker.value
        } onCancel: {
            worker.cancel()
        }
        guard !Task.isCancelled else { return [] }
        return captures.map {
            StudioPhoto(id: $0.id, image: UIImage(cgImage: $0.thumbnail), data: $0.data, file: $0.file)
        }
    }

    func thumbnail(for data: Data) -> UIImage? {
        Self.makeThumbnail(for: data).map { UIImage(cgImage: $0) }
    }

    nonisolated private struct Capture: Sendable {
        let id: UUID
        let thumbnail: CGImage
        let data: Data
        let file: URL
    }

    nonisolated private static func readCaptures(in directory: URL) -> [Capture] {
        let files = (try? FileManager.default.contentsOfDirectory(at: directory, includingPropertiesForKeys: [.creationDateKey])) ?? []
        let ordered = files.map { ($0, date($0)) }.sorted { $0.1 > $1.1 }
        var captures: [Capture] = []
        for (file, _) in ordered {
            guard !Task.isCancelled else { return [] }
            guard let id = UUID(uuidString: file.deletingPathExtension().lastPathComponent),
                  let data = try? Data(contentsOf: file, options: .mappedIfSafe),
                  let thumbnail = makeThumbnail(for: data) else { continue }
            captures.append(Capture(id: id, thumbnail: thumbnail, data: data, file: file))
        }
        return captures
    }

    nonisolated private static func makeThumbnail(for data: Data) -> CGImage? {
        guard let source = CGImageSourceCreateWithData(data as CFData, nil) else { return nil }
        let options: [CFString: Any] = [kCGImageSourceCreateThumbnailFromImageAlways: true,
                                        kCGImageSourceCreateThumbnailWithTransform: true,
                                        kCGImageSourceThumbnailMaxPixelSize: 700]
        return CGImageSourceCreateThumbnailAtIndex(source, 0, options as CFDictionary)
    }

    func write(_ data: Data, id: UUID) throws -> URL {
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        let file = directory.appending(path: id.uuidString + ".photo")
        try data.write(to: file, options: .atomic)
        return file
    }

    func remove(_ file: URL) throws { try FileManager.default.removeItem(at: file) }

    nonisolated private static func date(_ url: URL) -> Date {
        (try? url.resourceValues(forKeys: [.creationDateKey]).creationDate) ?? .distantPast
    }
}
