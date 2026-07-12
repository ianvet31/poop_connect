import SwiftUI

enum Theme {
    static let background = Color(red: 0.05, green: 0.05, blue: 0.06)
    static let bowlBlue = Color(red: 0.20, green: 0.55, blue: 0.75)
    static let porcelain = Color(red: 0.92, green: 0.94, blue: 0.95)
    static let tile = Color(red: 0.16, green: 0.35, blue: 0.32)
    static let accentYellow = Color(red: 0.95, green: 0.78, blue: 0.20)
    static let secondaryText = Color(white: 0.65)

    static let cornerRadius: CGFloat = 18
}

struct ToiletButtonStyle: ButtonStyle {
    var color: Color = Theme.bowlBlue

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(.headline, design: .rounded))
            .foregroundColor(.black)
            .padding(.vertical, 16)
            .padding(.horizontal, 32)
            .background(color.opacity(configuration.isPressed ? 0.7 : 1))
            .clipShape(Capsule())
    }
}
