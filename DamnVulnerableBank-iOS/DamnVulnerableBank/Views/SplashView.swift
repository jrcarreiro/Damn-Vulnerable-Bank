import SwiftUI

struct SplashView: View {
    @EnvironmentObject private var model: AppModel
    @State private var slide = false
    @State private var rise = false

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            Image("poster")
                .resizable()
                .scaledToFit()
                .offset(x: slide ? 0 : -80)
                .animation(.easeOut(duration: 0.8), value: slide)
            VStack {
                Spacer()
                Text("Insecure By Design")
                    .foregroundStyle(.white)
                    .offset(y: rise ? 0 : 40)
                    .animation(.easeOut(duration: 0.8), value: rise)
                    .padding(.bottom, 40)
            }
        }
        .onAppear {
            slide = true
            rise = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
                model.finishSplash()
            }
        }
    }
}
