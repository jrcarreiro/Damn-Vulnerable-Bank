import SwiftUI

struct ApproveBeneficiaryView: View {
    @EnvironmentObject private var model: AppModel
    let pendingID: String
    @State private var enteredID = ""

    var body: some View {
        VStack(spacing: 12) {
            Image("person")
                .resizable()
                .scaledToFit()
                .frame(width: 89, height: 61)
                .padding(.top, 80)
            Text(pendingID)
                .font(.system(size: 22, weight: .bold))
            TextField("Enter Account ID Again", text: $enteredID)
                .keyboardType(.decimalPad)
                .multilineTextAlignment(.center)
            Button("Approve Benificiary ") {
                Task { await approve() }
            }
            .buttonStyle(CircleButtonStyle())
            Spacer()
        }
        .padding()
    }

    private func approve() async {
        guard let id = Int(enteredID) else {
            model.toast = "Something went wrong"
            return
        }
        do {
            let raw = try await APIClient.postEncryptedRaw(
                path: "/api/beneficiary/approve",
                body: ["id": id],
                authorized: true
            )
            model.toast = raw
            model.path = [.dashboard]
        } catch {
            model.toast = "Something went wrong"
        }
    }
}
