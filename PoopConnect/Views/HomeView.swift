import SwiftUI

struct HomeView: View {
    @StateObject private var matchmaking = MatchmakingViewModel()
    @State private var errorMessage: String?

    var body: some View {
        NavigationStack {
            content
                .alert("Something went wrong", isPresented: Binding(
                    get: { errorMessage != nil },
                    set: { if !$0 { errorMessage = nil } }
                )) {
                    Button("OK") { errorMessage = nil }
                } message: {
                    Text(errorMessage ?? "")
                }
        }
    }

    @ViewBuilder
    private var content: some View {
        switch matchmaking.state {
        case .idle:
            idleView
        case .waiting:
            WaitingView { matchmaking.cancel() }
        case .matched(let session):
            if let uid = FirebaseService.shared.currentUID {
                ChatView(session: session, myUID: uid) {
                    matchmaking.returnToIdle()
                }
            }
        case .error(let message):
            idleView
                .onAppear { errorMessage = message }
        }
    }

    private var idleView: some View {
        VStack(spacing: 32) {
            Text("💩")
                .font(.system(size: 80))
            Text("Poop Connect")
                .font(.system(.largeTitle, design: .rounded, weight: .bold))
                .foregroundColor(Theme.porcelain)
            Text("Find someone to chat with while you sit.")
                .font(.subheadline)
                .foregroundColor(Theme.secondaryText)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
            Button("Sit Down") { matchmaking.startMatching() }
                .buttonStyle(ToiletButtonStyle())
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Theme.background.ignoresSafeArea())
    }
}
