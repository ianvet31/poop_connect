import UIKit

enum MessageType: String {
    case text
    case drawing
}

struct Message: Identifiable {
    var id: String
    var senderId: String
    var type: MessageType
    var text: String?
    var imageURL: String?
    var sentAt: Date
    /// Set only for locally-generated messages (e.g. the bot demo) that never touch Storage.
    var localImage: UIImage? = nil
}
