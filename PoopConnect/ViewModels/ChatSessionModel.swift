import UIKit

@MainActor
protocol ChatSessionModel: ObservableObject {
    var messages: [Message] { get }
    var sessionEnded: Bool { get }
    var myUID: String { get }

    func start()
    func stop()
    func sendText(_ text: String)
    func sendDrawing(_ image: UIImage)
    func endSession()
}
