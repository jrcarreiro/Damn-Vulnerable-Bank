import Foundation
import SwiftUI

@MainActor
final class AppModel: ObservableObject {
    @Published var path: [AppRoute] = []
    @Published var showSplash = true
    @Published var toast: String?
    @Published var apiURLField = SessionStore.apiURL ?? ""
    @Published var healthLabel = "Health Check"
    @Published var healthIsUp: Bool?

    func finishSplash() {
        showSplash = false
        runLaunchChecks()
        if SessionStore.isLoggedIn {
            path = [.dashboard]
        }
    }

    func runLaunchChecks() {
        let messages = RuntimeChecks.collectLaunchMessages()
        if let first = messages.first {
            toast = messages.joined(separator: "\n")
            _ = first
        }
        if RuntimeChecks.shouldTerminate() {
            exit(0)
        }
        if RuntimeChecks.isJailbroken() {
            exit(0)
        }
    }

    func handle(url: URL) {
        showSplash = false
        let host = (url.host ?? url.path.trimmingCharacters(in: CharacterSet(charactersIn: "/"))).lowercased()
        let items = URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems
        let nested = items?.first(where: { $0.name == "url" })?.value
        print("deeplink \(url.absoluteString) host=\(host) nested=\(nested ?? "")")
        switch host {
        case "balance":
            path.append(.balance)
        case "transfer":
            path.append(.sendMoney(account: nested))
        case "currency", "xe.com":
            path.append(.currencyRates(url: nested))
        default:
            if url.scheme == "http" || url.scheme == "https", url.host == "xe.com" {
                path.append(.currencyRates(url: nested))
            }
        }
    }
}
