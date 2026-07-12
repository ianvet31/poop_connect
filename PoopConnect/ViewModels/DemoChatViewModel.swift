import UIKit

/// Local-only chat backend for trying out the UI without a matched partner or Firebase.
/// Nothing here touches Firestore or Storage — messages live in memory for this run only.
@MainActor
final class DemoChatViewModel: ChatSessionModel {
    @Published var messages: [Message] = []
    @Published var sessionEnded = false

    let myUID = "me"
    private let botUID = "bot"

    private let textReplies = [
        "Almost done over here 💩",
        "This one's a marathon, not a sprint.",
        "Nice, right back at ya.",
        "Brb, emergency wipe check.",
        "10/10 stall, would poop again.",
        "I'm two flushes deep already.",
        "Bold choice bringing a book in here.",
        "Same. Send help (and toilet paper).",
    ]

    private let drawingReplies = [
        "Ha, nice art. 🎨",
        "Okay Picasso.",
        "That's... something.",
        "I'd frame that.",
    ]

    func start() {
        guard messages.isEmpty else { return }
        append(senderId: botUID, type: .text, text: "Hey, welcome to the stall. How's it going?")
    }

    func sendText(_ text: String) {
        guard !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
        append(senderId: myUID, type: .text, text: text)
        scheduleBotReply(from: textReplies)
    }

    func sendDrawing(_ image: UIImage) {
        append(senderId: myUID, type: .drawing, localImage: image)
        scheduleBotReply(from: drawingReplies)
    }

    func endSession() {
        sessionEnded = true
    }

    func stop() {}

    private func append(senderId: String, type: MessageType, text: String? = nil, localImage: UIImage? = nil) {
        messages.append(Message(
            id: UUID().uuidString,
            senderId: senderId,
            type: type,
            text: text,
            imageURL: nil,
            sentAt: Date(),
            localImage: localImage
        ))
    }

    private func scheduleBotReply(from pool: [String]) {
        let delay = Double.random(in: 0.8...2.0)
        DispatchQueue.main.asyncAfter(deadline: .now() + delay) { [weak self] in
            guard let self, !self.sessionEnded else { return }
            self.append(senderId: self.botUID, type: .text, text: pool.randomElement())
        }
    }
}
