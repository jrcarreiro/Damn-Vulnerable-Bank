import SwiftUI

struct AddBeneficiaryView: View {
    @EnvironmentObject private var model: AppModel
    @State private var account = ""

    var body: some View {
        ZStack {
            Image("shadow")
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()
            VStack(spacing: 16) {
                Text("Enter Account Number")
                    .font(.headline)
                TextField("", text: $account)
                    .keyboardType(.numberPad)
                    .multilineTextAlignment(.center)
                    .frame(width: 180)
                Button("Add Benificiary") {
                    Task { await add() }
                }
                .buttonStyle(CircleButtonStyle())
            }
        }
    }

    private func add() async {
        do {
            let raw = try await APIClient.postEncryptedRaw(
                path: "/api/beneficiary/add",
                body: ["account_number": account.trimmingCharacters(in: .whitespacesAndNewlines)],
                authorized: true
            )
            model.toast = raw
            model.path = [.dashboard]
        } catch {
            model.toast = "Something went wrong"
        }
    }
}
