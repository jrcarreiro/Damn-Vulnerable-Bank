import SwiftUI

struct ProfileView: View {
    @EnvironmentObject private var model: AppModel
    @State private var name = ""
    @State private var account = ""
    @State private var balance = ""
    @State private var admin = "Admin:\t\tNo"

    var body: some View {
        VStack(spacing: 16) {
            BannerImage(name: "myprofile")
            Text("   My Profile")
                .font(.system(size: 30, weight: .heavy))
            Text(name).font(.system(size: 20, weight: .heavy))
            Text(account).font(.system(size: 20, weight: .heavy))
            Text(balance).font(.system(size: 20, weight: .heavy))
            Text(admin).font(.system(size: 20, weight: .heavy))
            Spacer()
        }
        .task { await load() }
    }

    private func load() async {
        do {
            let raw = try await APIClient.postEncryptedRaw(path: "/api/user/profile", body: nil, authorized: true)
            guard let data = raw.data(using: .utf8),
                  let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
                  let status = json["status"] as? [String: Any],
                  let code = status["code"] as? Int else { return }
            if code != 200 {
                let message = (json["data"] as? [String: Any])?["message"] as? String ?? "request failed"
                model.toast = "Error: \(message)"
                return
            }
            guard let payload = json["data"] as? [String: Any] else { return }
            name = "Name:\t\t\(payload["username"] ?? "")"
            account = "Account Number:\t\t\(payload["account_number"] ?? "")"
            balance = "Balance:\t\t$\(payload["balance"] ?? "")"
            // Android compares boxed strings with ==, so this label always stays No.
            admin = "Admin:\t\tNo"
        } catch {
            return
        }
    }
}
