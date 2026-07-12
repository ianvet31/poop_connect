import Foundation

enum SessionStatus: String, Codable {
    case active
    case ended
}

struct Session: Identifiable, Codable {
    var id: String
    var userA: String
    var userB: String
    var status: SessionStatus
    var createdAt: Date

    func otherUser(than uid: String) -> String {
        uid == userA ? userB : userA
    }
}
