import SwiftUI

struct MessageBubble: View {
    let message: Message
    let isMine: Bool

    var body: some View {
        HStack {
            if isMine { Spacer(minLength: 40) }
            content
                .padding(12)
                .background(isMine ? Theme.bowlBlue : Theme.tile)
                .foregroundColor(isMine ? .black : Theme.porcelain)
                .clipShape(RoundedRectangle(cornerRadius: Theme.cornerRadius))
            if !isMine { Spacer(minLength: 40) }
        }
    }

    @ViewBuilder
    private var content: some View {
        switch message.type {
        case .text:
            Text(message.text ?? "")
        case .drawing:
            if let localImage = message.localImage {
                Image(uiImage: localImage)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 160, height: 160)
            } else if let urlString = message.imageURL, let url = URL(string: urlString) {
                AsyncImage(url: url) { image in
                    image.resizable().scaledToFit()
                } placeholder: {
                    ProgressView()
                }
                .frame(width: 160, height: 160)
            }
        }
    }
}
