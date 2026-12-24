import Darwin
import Foundation
import LocalAuthentication
import UIKit

@MainActor
final class HybridModel: ObservableObject {
    @Published var pendingDeepLink: String?
    weak var webViewController: HybridViewController?

    func handle(url: URL) {
        pendingDeepLink = url.absoluteString
        webViewController?.deliverDeepLink(url.absoluteString)
    }

    func promptTouchID(reason: String) async -> [String: Any] {
        let context = LAContext()
        var error: NSError?
        guard context.canEvaluatePolicy(.deviceOwnerAuthentication, error: &error) else {
            return ["ok": false, "reason": "No fingerprint sensor"]
        }
        do {
            let ok = try await context.evaluatePolicy(.deviceOwnerAuthentication, localizedReason: reason)
            return ["ok": ok]
        } catch {
            return ["ok": false, "reason": "Authentication failed"]
        }
    }

    func runLaunchChecks() -> String? {
        var messages: [String] = []
        #if targetEnvironment(simulator)
        messages.append("Emulator Detected")
        #endif
        #if DEBUG
        messages.append("Debbuger is Running")
        #endif
        if isJailbroken() {
            messages.append("Phone is Rooted")
        }
        if fridaCheck() {
            print("FRIDA CHECK FRIDA Server DETECTED")
            messages.append("Frida is running")
        } else {
            print("FRIDA CHECK FRIDA Server NOT RUNNING")
            messages.append("Frida is NOT running")
        }
        if isJailbroken() || fridaCheck() {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                exit(0)
            }
        }
        return messages.joined(separator: "\n")
    }

    private func isJailbroken() -> Bool {
        #if targetEnvironment(simulator)
        return false
        #else
        let paths = [
            "/Applications/Cydia.app",
            "/Library/MobileSubstrate/MobileSubstrate.dylib",
            "/bin/bash",
            "/usr/sbin/sshd",
            "/etc/apt"
        ]
        return paths.contains(where: { FileManager.default.fileExists(atPath: $0) })
        #endif
    }

    private func fridaCheck() -> Bool {
        let sock = socket(AF_INET, SOCK_STREAM, 0)
        if sock < 0 { return false }
        defer { close(sock) }
        var addr = sockaddr_in()
        addr.sin_family = sa_family_t(AF_INET)
        addr.sin_port = in_port_t(27042).bigEndian
        addr.sin_addr = in_addr(s_addr: inet_addr("127.0.0.1"))
        let connected = withUnsafePointer(to: &addr) { pointer in
            pointer.withMemoryRebound(to: sockaddr.self, capacity: 1) { sockaddrPointer in
                connect(sock, sockaddrPointer, socklen_t(MemoryLayout<sockaddr_in>.size))
            }
        }
        return connected == 0
    }
}
