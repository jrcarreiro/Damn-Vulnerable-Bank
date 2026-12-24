import LocalAuthentication
import SwiftUI

struct SendMoneyView: View {
    @EnvironmentObject private var model: AppModel
    let prefilledAccount: String?
    @State private var account = ""
    @State private var amount = ""
    @State private var hideSend = false

    var body: some View {
        ZStack {
            Image("shadow")
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()
            VStack(spacing: 12) {
                Image("person")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 89, height: 61)
                    .padding(.top, 80)
                Text(prefilledAccount ?? "")
                    .font(.system(size: 22, weight: .bold))
                TextField("Enter Account Number Again", text: $account)
                    .keyboardType(.decimalPad)
                    .multilineTextAlignment(.center)
                TextField("Enter Amount", text: $amount)
                    .keyboardType(.decimalPad)
                    .multilineTextAlignment(.center)
                if !hideSend {
                    Button("Send Money") {
                        authenticateThenSend()
                    }
                    .buttonStyle(CircleButtonStyle())
                }
            }
            .padding()
        }
        .onAppear {
            account = prefilledAccount ?? ""
        }
    }

    private func authenticateThenSend() {
        let context = LAContext()
        var error: NSError?
        if context.canEvaluatePolicy(.deviceOwnerAuthentication, error: &error) {
            model.toast = "Authenticate to continue"
            context.evaluatePolicy(.deviceOwnerAuthentication, localizedReason: "User fingerprint to Proceed") { success, _ in
                DispatchQueue.main.async {
                    if success {
                        model.toast = "Transfer Successful"
                        Task { await sendMoney() }
                    }
                }
            }
        } else {
            model.toast = "No fingerprint sensor"
            hideSend = true
        }
    }

    private func sendMoney() async {
        guard let toAccount = Int(account), let value = Int(amount) else {
            model.toast = "Invalid Input "
            return
        }
        do {
            let raw = try await APIClient.postEncryptedRaw(
                path: "/api/balance/transfer",
                body: ["to_account": toAccount, "amount": value],
                authorized: true
            )
            print("Send Money \(raw)")
            if let data = raw.data(using: .utf8),
               let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
               let status = json["status"] as? [String: Any],
               let code = status["code"] as? Int,
               code != 200 {
                let message = (json["data"] as? [String: Any])?["message"] as? String ?? "request failed"
                model.toast = "Error: \(message)"
                return
            }
            model.toast = raw
            model.path = [.dashboard]
        } catch {
            model.toast = "Something went wrong"
        }
    }
}
