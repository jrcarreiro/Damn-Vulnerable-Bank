import SwiftUI

enum Theme {
    static let cyan = Color(red: 33 / 255, green: 223 / 255, blue: 244 / 255)
    static let blue = Color(red: 33 / 255, green: 150 / 255, blue: 243 / 255)
    static let yellow = Color(red: 234 / 255, green: 193 / 255, blue: 59 / 255)
}

struct CircleButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .foregroundStyle(.white)
            .padding(.horizontal, 18)
            .padding(.vertical, 10)
            .background(Theme.blue.opacity(configuration.isPressed ? 0.7 : 1))
            .clipShape(Capsule())
    }
}

struct BannerImage: View {
    let name: String
    var height: CGFloat = 155

    var body: some View {
        Image(name)
            .resizable()
            .scaledToFit()
            .frame(maxWidth: .infinity)
            .frame(height: height)
            .padding(.top, 20)
    }
}
