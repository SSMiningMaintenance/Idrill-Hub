import Foundation
import FirebaseFirestore

struct Equipment: Identifiable, Codable {
    @DocumentID var id: String?
    var name: String
    var photoURL: String?
    var photoPath: String?
    var createdDate: Date = Date()
    var lastModified: Date = Date()
    
    enum CodingKeys: String, CodingKey {
        case id
        case name
        case photoURL
        case photoPath
        case createdDate
        case lastModified
    }
}

extension Equipment {
    static let documentCategories = [
        "Spare Parts",
        "Workshop Manual",
        "Operating Manual",
        "Maintenance",
        "Miscellaneous"
    ]
}