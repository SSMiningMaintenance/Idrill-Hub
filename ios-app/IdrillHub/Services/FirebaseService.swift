import Foundation
import FirebaseFirestore

class FirebaseService {
    static let shared = FirebaseService()
    
    private let db = Firestore.firestore()
    
    // MARK: - Equipment Operations
    
    func addEquipment(_ equipment: Equipment) async throws -> String {
        var newEquipment = equipment
        newEquipment.createdDate = Date()
        newEquipment.lastModified = Date()
        
        let documentRef = try db.collection("equipment").addDocument(from: newEquipment)
        return documentRef.documentID
    }
    
    func fetchEquipment() async throws -> [Equipment] {
        let snapshot = try await db.collection("equipment")
            .order(by: "createdDate", descending: true)
            .getDocuments()
        
        return try snapshot.documents.compactMap { document in
            try document.data(as: Equipment.self)
        }
    }
    
    func updateEquipment(_ equipment: Equipment) async throws {
        guard let id = equipment.id else { return }
        
        var updatedEquipment = equipment
        updatedEquipment.lastModified = Date()
        
        try db.collection("equipment").document(id).setData(from: updatedEquipment)
    }
    
    func deleteEquipment(_ id: String) async throws {
        try await db.collection("equipment").document(id).delete()
    }
    
    // MARK: - Document Operations
    
    func addDocument(_ document: Document) async throws -> String {
        var newDocument = document
        newDocument.uploadDate = Date()
        
        let documentRef = try db.collection("documents").addDocument(from: newDocument)
        return documentRef.documentID
    }
    
    func fetchDocuments(for equipmentID: String) async throws -> [Document] {
        let snapshot = try await db.collection("documents")
            .whereField("equipmentID", isEqualTo: equipmentID)
            .order(by: "uploadDate", descending: true)
            .getDocuments()
        
        return try snapshot.documents.compactMap { document in
            try document.data(as: Document.self)
        }
    }
    
    func fetchDocuments(for equipmentID: String, category: String) async throws -> [Document] {
        let snapshot = try await db.collection("documents")
            .whereField("equipmentID", isEqualTo: equipmentID)
            .whereField("category", isEqualTo: category)
            .order(by: "uploadDate", descending: true)
            .getDocuments()
        
        return try snapshot.documents.compactMap { document in
            try document.data(as: Document.self)
        }
    }
    
    func deleteDocument(_ id: String) async throws {
        try await db.collection("documents").document(id).delete()
    }
}