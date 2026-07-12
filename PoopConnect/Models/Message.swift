import Foundation

enum MessageType: String, Codable {
    case text
    case drawing
}

struct Message: Identifiable, Codable {
    var id: String
    var senderId: String
    var type: MessageType
    var text: String?
    var imageURL: String?
    var sentAt: Date
}
