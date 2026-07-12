import SwiftUI

struct WaitingView: View {
    let onCancel: () -> Void

    var body: some View {
        VStack(spacing: 24) {
            Text("🧻")
                .font(.system(size: 64))
            ProgressView()
                .tint(Theme.accentYellow)
            Text("Looking for a stall buddy...")
                .font(.system(.title3, design: .rounded))
                .foregroundColor(Theme.porcelain)
            Button("Cancel", action: onCancel)
                .buttonStyle(ToiletButtonStyle(color: Theme.tile))
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Theme.background.ignoresSafeArea())
    }
}
