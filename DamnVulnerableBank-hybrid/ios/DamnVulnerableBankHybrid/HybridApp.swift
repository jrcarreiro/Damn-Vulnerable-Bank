import SwiftUI

@main
struct HybridApp: App {
    @StateObject private var model = HybridModel()

    var body: some Scene {
        WindowGroup {
            HybridWebView(model: model)
                .ignoresSafeArea()
                .onOpenURL { url in
                    model.handle(url: url)
                }
        }
    }
}
