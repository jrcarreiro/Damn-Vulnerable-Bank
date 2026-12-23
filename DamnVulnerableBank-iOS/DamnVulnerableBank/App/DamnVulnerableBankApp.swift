import SwiftUI

@main
struct DamnVulnerableBankApp: App {
    @StateObject private var model = AppModel()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(model)
                .onOpenURL { url in
                    model.handle(url: url)
                }
        }
    }
}
