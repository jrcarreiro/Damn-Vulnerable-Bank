import SwiftUI

struct TransactionsView: View {
    @EnvironmentObject private var model: AppModel
    @State private var records: [TransactionRecord] = []
    @State private var loaded = false

    var body: some View {
        Group {
            if loaded && records.isEmpty {
                Text("You have no record to show")
                    .font(.system(size: 30))
                    .multilineTextAlignment(.center)
            } else {
                List(records) { record in
                    HStack {
                        Image("tick")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 75, height: 75)
                        VStack(alignment: .leading, spacing: 6) {
                            Text("From Account Number\t\t:\(record.from_account.value)")
                                .font(.headline)
                            Text("To    Account Number\t\t:\(record.to_account.value)")
                                .font(.headline)
                            Text("Amount Sent\t\t:$\(record.amount.value)")
                                .font(.title3.bold())
                        }
                    }
                }
            }
        }
        .task { await load() }
    }

    private func load() async {
        do {
            let response = try await APIClient.postEncrypted(
                path: "/api/transactions/view",
                body: nil,
                authorized: true,
                as: [TransactionRecord].self
            )
            if response.status.code != 200 {
                model.toast = "Error: request failed"
                loaded = true
                return
            }
            records = response.data
            loaded = true
        } catch {
            model.toast = "Something went wrong"
            loaded = true
        }
    }
}
