import FirebaseFirestore
import UIKit

@MainActor
final class ChatViewModel: ChatSessionModel {
    @Published var messages: [Message] = []
    @Published var sessionEnded = false

    private let db = Firestore.firestore()
    private var messagesListener: ListenerRegistration?
    private var sessionListener: ListenerRegistration?

    let session: Session
    let myUID: String

    init(session: Session, myUID: String) {
        self.session = session
        self.myUID = myUID
    }

    func start() {
        messagesListener = db.collection("sessions").document(session.id)
            .collection("messages")
            .order(by: "sentAt")
            .addSnapshotListener { [weak self] snapshot, _ in
                guard let docs = snapshot?.documents else { return }
                self?.messages = docs.compactMap { doc in
                    let data = doc.data()
                    guard let senderId = data["senderId"] as? String,
                          let typeRaw = data["type"] as? String,
                          let type = MessageType(rawValue: typeRaw) else { return nil }
                    return Message(
                        id: doc.documentID,
                        senderId: senderId,
                        type: type,
                        text: data["text"] as? String,
                        imageURL: data["imageURL"] as? String,
                        sentAt: (data["sentAt"] as? Timestamp)?.dateValue() ?? Date()
                    )
                }
            }

        sessionListener = db.collection("sessions").document(session.id)
            .addSnapshotListener { [weak self] snapshot, _ in
                guard let status = snapshot?.data()?["status"] as? String else { return }
                if status == "ended" {
                    self?.sessionEnded = true
                }
            }
    }

    func sendText(_ text: String) {
        guard !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
        db.collection("sessions").document(session.id).collection("messages").addDocument(data: [
            "senderId": myUID,
            "type": MessageType.text.rawValue,
            "text": text,
            "sentAt": FieldValue.serverTimestamp()
        ])
    }

    func sendDrawing(_ image: UIImage) {
        let messageId = UUID().uuidString
        FirebaseService.shared.uploadDrawing(image, sessionId: session.id, messageId: messageId) { [weak self] result in
            guard let self else { return }
            switch result {
            case .success(let url):
                self.db.collection("sessions").document(self.session.id).collection("messages").document(messageId).setData([
                    "senderId": self.myUID,
                    "type": MessageType.drawing.rawValue,
                    "imageURL": url.absoluteString,
                    "sentAt": FieldValue.serverTimestamp()
                ])
            case .failure(let error):
                print("Drawing upload failed: \(error)")
            }
        }
    }

    func endSession() {
        db.collection("sessions").document(session.id).updateData(["status": "ended"])
    }

    func stop() {
        messagesListener?.remove()
        sessionListener?.remove()
    }
}
