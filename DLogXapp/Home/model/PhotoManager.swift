import Foundation
import UIKit
import Photos

class PhotoManager {
    @MainActor static let shared = PhotoManager()
    
    private init() {}
    
    func saveImage(_ image: UIImage, for dayNumber: Int) async -> String? {
        let fileName = "daily_selfie_\(dayNumber).jpg"
        guard let data = image.jpegData(compressionQuality: 0.8) else { return nil }
        
        guard let documentDirectory = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first else { return nil }
        
        let fileURL = documentDirectory.appendingPathComponent(fileName)
        
        do {
            try data.write(to: fileURL)
            await saveToDevicePhotoAlbum(image: image)
            return fileName
        } catch {
            print("Error saving image locally: \(error)")
            return nil
        }
    }
    
    func loadImage(named fileName: String) -> UIImage? {
        guard let documentDirectory = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first else { return nil }
        let fileURL = documentDirectory.appendingPathComponent(fileName)
        
        if let data = try? Data(contentsOf: fileURL) {
            return UIImage(data: data)
        }
        return nil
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
                let createAlbumRequest = PHAssetCollectionChangeRequest.creationRequestForAssetCollection(withTitle: albumName)
                assetCollectionPlaceholder = createAlbumRequest.placeholderForCreatedAssetCollection
            }
            
            if let placeholder = assetCollectionPlaceholder {
                let fetchResult = PHAssetCollection.fetchAssetCollections(withLocalIdentifiers: [placeholder.localIdentifier], options: nil)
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
