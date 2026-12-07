import Photos

enum PhotoLibraryExport {
    enum Failure: Error { case permissionDenied }

    static func save(_ images: [Data]) async throws {
        let permission = await PHPhotoLibrary.requestAuthorization(for: .addOnly)
        guard permission == .authorized || permission == .limited else { throw Failure.permissionDenied }
        try await PHPhotoLibrary.shared().performChanges {
            for data in images {
                PHAssetCreationRequest.forAsset().addResource(with: .photo, data: data, options: nil)
            }
        }
    }
}

