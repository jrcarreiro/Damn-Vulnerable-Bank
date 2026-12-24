import SwiftUI

struct BeneficiaryListView: View {
    @EnvironmentObject private var model: AppModel
    let transferMode: Bool
    @State private var records: [BeneficiaryRecord] = []
    @State private var loaded = false

    var body: some View {
        Group {
            if loaded && records.isEmpty {
                Text("You have no active benificiaries to show")
                    .font(.system(size: 30))
                    .multilineTextAlignment(.center)
                    .padding()
            } else {
                List(records) { record in
                    Button {
                        if transferMode {
                            model.path.append(.sendMoney(account: record.beneficiary_account_number.value))
                        }
                    } label: {
                        HStack {
                            Image("person")
                                .resizable()
                                .scaledToFit()
                                .frame(width: 75, height: 75)
                            VStack(alignment: .leading) {
                                Text("Account Number\n\(record.beneficiary_account_number.value)\n")
                                    .font(.headline)
                                if !transferMode {
                                    Text("\nAccount Approved By Admin\n\(record.approved.value)")
                                        .font(.headline)
                                }
                            }
                            .foregroundStyle(.black)
                        }
                    }
                    .disabled(!transferMode)
                }
            }
        }
        .task { await load() }
    }

    private func load() async {
        do {
            let response = try await APIClient.postEncrypted(
                path: "/api/beneficiary/view",
                body: nil,
                authorized: true,
                as: [BeneficiaryRecord].self
            )
            if response.status.code != 200 {
                model.toast = "Error: request failed"
                loaded = true
                return
            }
            // Android transfer list uses == on strings, so unapproved rows are not filtered out.
            records = response.data
            loaded = true
        } catch {
            model.toast = "Something went wrong"
            loaded = true
        }
    }
}
