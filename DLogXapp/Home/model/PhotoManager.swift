import Foundation
import UIKit
import Photos

class PhotoManager {
    @MainActor static let shared = PhotoManager()

    private init() {}

    func downsampleIfNeeded(image: UIImage, maxDimension: CGFloat = 1600) -> UIImage {
        let size = image.size
        let maxSide = max(size.width, size.height)
        guard maxSide > maxDimension else { return image }

        let scale = maxDimension / maxSide
        let targetSize = CGSize(width: size.width * scale, height: size.height * scale)

        let format = UIGraphicsImageRendererFormat()
        format.scale = 1.0 // Normalized retina scale
        let renderer = UIGraphicsImageRenderer(size: targetSize, format: format)
        return renderer.image { _ in
            image.draw(in: CGRect(origin: .zero, size: targetSize))
        }
    }

    private var documentDirectory: URL? {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first
    }

    func saveImage(_ image: UIImage, for dayNumber: Int) async -> String? {
        let optimizedImage = downsampleIfNeeded(image: image, maxDimension: 1600)
        let fileName = "daily_selfie_\(dayNumber).jpg"
        guard let data = optimizedImage.jpegData(compressionQuality: 0.82) else { return nil }

        guard let documentDirectory = self.documentDirectory else { return nil }

        let fileURL = documentDirectory.appendingPathComponent(fileName)

        do {
            try data.write(to: fileURL)
            await saveToDevicePhotoAlbum(image: optimizedImage)
            return fileName
        } catch {
            print("Error saving image locally: \(error)")
            return nil
        }
    }

    func loadImage(named fileName: String) -> UIImage? {
        guard let documentDirectory = self.documentDirectory else { return nil }
        let fileURL = documentDirectory.appendingPathComponent(fileName)

        if let data = try? Data(contentsOf: fileURL) {
            return UIImage(data: data)
        }
        return nil
    }

    func deleteAllPhotos() {
        guard let documentDirectory = self.documentDirectory else { return }
        do {
            let fileURLs = try FileManager.default.contentsOfDirectory(
                at: documentDirectory,
                includingPropertiesForKeys: nil
            )
            for url in fileURLs {
                if url.lastPathComponent.hasPrefix("daily_selfie_") || url.pathExtension.lowercased() == "jpg" {
                    try? FileManager.default.removeItem(at: url)
                }
            }
        } catch {
            print("Error deleting photos: \(error)")
        }
    }

    private func saveToDevicePhotoAlbum(image: UIImage) async {
        let authStatus = PHPhotoLibrary.authorizationStatus(for: .readWrite)

        if authStatus == .notDetermined {
            let selectedStatus = await PHPhotoLibrary.requestAuthorization(for: .readWrite)
            if selectedStatus == .authorized || selectedStatus == .limited {
                try? await performSaveWithAlbum(image: image)
            }
        } else if authStatus == .authorized || authStatus == .limited {
            try? await performSaveWithAlbum(image: image)
        }
    }

    private func performSaveWithAlbum(image: UIImage) async throws {
        let albumName = "DLog Transformations"

        let fetchOptions = PHFetchOptions()
        fetchOptions.predicate = NSPredicate(format: "title = %@", albumName)
        let collection = PHAssetCollection.fetchAssetCollections(with: .album, subtype: .any, options: fetchOptions)

        var assetCollectionPlaceholder: PHObjectPlaceholder?

        if let existingAlbum = collection.firstObject {
             try await PHPhotoLibrary.shared().performChanges {
                let assetChangeRequest = PHAssetChangeRequest.creationRequestForAsset(from: image)
                guard let assetPlaceholder = assetChangeRequest.placeholderForCreatedAsset else { return }

                let albumChangeRequest = PHAssetCollectionChangeRequest(for: existingAlbum)
                albumChangeRequest?.addAssets([assetPlaceholder] as NSArray)
             }
        } else {
             try await PHPhotoLibrary.shared().performChanges {
                let createAlbumRequest = PHAssetCollectionChangeRequest
                    .creationRequestForAssetCollection(withTitle: albumName)
                assetCollectionPlaceholder = createAlbumRequest.placeholderForCreatedAssetCollection
            }

            if let placeholder = assetCollectionPlaceholder {
                let fetchResult = PHAssetCollection.fetchAssetCollections(
                    withLocalIdentifiers: [placeholder.localIdentifier],
                    options: nil
                )
                if let newAlbum = fetchResult.firstObject {
                    try await PHPhotoLibrary.shared().performChanges {
                        let assetChangeRequest = PHAssetChangeRequest.creationRequestForAsset(from: image)
                        guard let assetPlaceholder = assetChangeRequest.placeholderForCreatedAsset else { return }

                        let albumChangeRequest = PHAssetCollectionChangeRequest(for: newAlbum)
                        albumChangeRequest?.addAssets([assetPlaceholder] as NSArray)
                    }
                }
            }
        }
    }
}
