import SwiftUI

struct PendingBeneficiariesView: View {
    @EnvironmentObject private var model: AppModel
    @State private var records: [PendingBeneficiaryRecord] = []
    @State private var loaded = false

    var body: some View {
        Group {
            if loaded && records.isEmpty {
                Text("Requires Admin access or currently no records to show")
                    .font(.system(size: 30))
                    .multilineTextAlignment(.center)
                    .padding()
            } else {
                List(records) { record in
                    Button {
                        model.path.append(.approveBeneficiary(id: record.id.value))
                    } label: {
                        HStack {
                            Image("person")
                                .resizable()
                                .scaledToFit()
                                .frame(width: 75, height: 75)
                            VStack(alignment: .leading) {
                                Text("Account Number\t\t:\(record.account_number.value)")
                                Text("Benificiary Account Number\t\t:\(record.beneficiary_account_number.value)")
                                Text("ID\t\t:\(record.id.value)")
                            }
                            .foregroundStyle(.black)
                        }
                    }
                }
            }
        }
        .task { await load() }
    }

    private func load() async {
        do {
            let raw = try await APIClient.postEncryptedRaw(path: "/api/beneficiary/pending", body: nil, authorized: true)
            print("Pending Beneficiary \(raw)")
            guard let data = raw.data(using: .utf8),
                  let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
                  let status = json["status"] as? [String: Any],
                  let code = status["code"] as? Int else {
                loaded = true
                return
            }
            if code != 200 {
                let message = (json["data"] as? [String: Any])?["message"] as? String ?? "request failed"
                model.toast = "Error: \(message)"
                loaded = true
                return
            }
            let decoded = try JSONDecoder().decode(APIEnvelope<[PendingBeneficiaryRecord]>.self, from: data)
            records = decoded.data
            loaded = true
        } catch {
            model.toast = "Something went wrong"
            loaded = true
        }
    }
}
