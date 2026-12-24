import SwiftUI

struct BalanceView: View {
    @EnvironmentObject private var model: AppModel
    @State private var text = ""

    var body: some View {
        VStack {
            BannerImage(name: "wall")
            Text(text)
                .font(.system(size: 20, weight: .heavy))
                .padding(.top, 40)
            Spacer()
        }
        .task { await load() }
    }

    private func load() async {
        do {
            let response = try await APIClient.postEncrypted(
                path: "/api/balance/view",
                body: nil,
                authorized: true,
                as: BalanceData.self
            )
            if response.status.code != 200 {
                model.toast = "Error: request failed"
                return
            }
            text = "Your Balance is $\(response.data.balance.value)"
        } catch {
            if let raw = try? await APIClient.postEncryptedRaw(path: "/api/balance/view", body: nil, authorized: true),
               let data = raw.data(using: .utf8),
               let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
               let payload = json["data"] as? [String: Any],
               let message = payload["message"] as? String {
                model.toast = "Error: \(message)"
            }
        }
    }
}
