import Foundation

@MainActor
final class MatchmakingViewModel: ObservableObject {
    enum State {
        case idle
        case waiting
        case matched(Session)
        case error(String)
    }

    @Published var state: State = .idle

    private let matchmaking = MatchmakingService()
    private var myUID: String?

    func startMatching() {
        state = .waiting
        FirebaseService.shared.signInAnonymouslyIfNeeded { [weak self] result in
            guard let self else { return }
            switch result {
            case .success(let uid):
                self.myUID = uid
                self.matchmaking.listenForSession(uid: uid) { session in
                    self.matchmaking.stopListening()
                    self.matchmaking.leaveQueue(uid: uid)
                    self.state = .matched(session)
                }
                self.matchmaking.joinQueue(uid: uid) { joinResult in
                    if case .failure(let error) = joinResult {
                        self.state = .error(error.localizedDescription)
                    }
                }
            case .failure(let error):
                self.state = .error(error.localizedDescription)
            }
        }
    }

    func cancel() {
        if let uid = myUID {
            matchmaking.leaveQueue(uid: uid)
        }
        matchmaking.stopListening()
        state = .idle
    }

    func returnToIdle() {
        matchmaking.stopListening()
        state = .idle
    }
}
