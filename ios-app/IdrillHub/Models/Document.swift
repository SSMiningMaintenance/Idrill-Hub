import Foundation
import FirebaseFirestore

struct Document: Identifiable, Codable {
    @DocumentID var id: String?
    var equipmentID: String
    var name: String
    var category: String
    var fileURL: String?
    var filePath: String?
    var fileType: String
    var uploadDate: Date = Date()
    var size: Int64 = 0
    
    enum CodingKeys: String, CodingKey {
        case id
        case equipmentID
        case name
        case category
        case fileURL
        case filePath
        case fileType
        case uploadDate
        case size
    }
}

extension Document {
    var categoryEmoji: String {
        switch category {
        case "Spare Parts":
            return "🔧"
        case "Workshop Manual":
            return "🛠️"
        case "Operating Manual":
            return "📖"
        case "Maintenance":
            return "🔍"
        case "Miscellaneous":
            return "📋"
        default:
            return "📄"
        }
    }
}