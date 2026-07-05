import Foundation
import FirebaseStorage
import UIKit

class StorageService {
    static let shared = StorageService()
    
    private let storage = Storage.storage()
    
    // MARK: - Equipment Photo Upload
    
    func uploadEquipmentPhoto(_ image: UIImage, equipmentID: String) async throws -> (url: String, path: String) {
        guard let imageData = image.jpegData(compressionQuality: 0.8) else {
            throw NSError(domain: "StorageService", code: -1, userInfo: [NSLocalizedDescriptionKey: "Failed to convert image to JPEG"])
        }
        
        let fileName = "photo_\(UUID().uuidString).jpg"
        let filePath = "equipment/\(equipmentID)/\(fileName)"
        let reference = storage.reference().child(filePath)
        
        _ = try await reference.putDataAsync(imageData)
        let downloadURL = try await reference.downloadURL()
        
        return (downloadURL.absoluteString, filePath)
    }
    
    // MARK: - Document Upload
    
    func uploadDocument(_ data: Data, equipmentID: String, category: String, fileName: String) async throws -> (url: String, path: String) {
        let filePath = "documents/\(equipmentID)/\(category)/\(fileName)"
        let reference = storage.reference().child(filePath)
        
        _ = try await reference.putDataAsync(data)
        let downloadURL = try await reference.downloadURL()
        
        return (downloadURL.absoluteString, filePath)
    }
    
    // MARK: - File Deletion
    
    func deleteFile(at path: String) async throws {
        let reference = storage.reference().child(path)
        try await reference.delete()
    }
    
    // MARK: - Download URL
    
    func getDownloadURL(for path: String) async throws -> URL {
        let reference = storage.reference().child(path)
        return try await reference.downloadURL()
    }
}