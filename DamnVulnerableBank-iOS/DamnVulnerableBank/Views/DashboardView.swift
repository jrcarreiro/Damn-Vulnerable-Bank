import SwiftUI

struct DashboardView: View {
    @EnvironmentObject private var model: AppModel

    private let tiles: [(String, String, AppRoute)] = [
        ("Add Benificiary", "addbenif", .addBeneficiary),
        ("View Benificiary", "benifc", .viewBeneficiary),
        ("My Balance", "balance", .balance),
        ("Transfer Money", "sends", .transferPicker),
        ("Transactions", "transactn", .transactions),
        ("Approve Benf", "appr", .pendingBeneficiaries),
        ("Currency Rates", "rates", .currencyRates(url: nil)),
        ("Password Reset", "passrest", .resetPassword),
        ("My Profile", "addben", .profile)
    ]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    Text("DASHBOARD")
                        .font(.system(size: 30, weight: .heavy))
                    Spacer()
                    Button("Logout") {
                        SessionStore.logout()
                        model.path = []
                    }
                    .buttonStyle(CircleButtonStyle())
                }
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 16) {
                    ForEach(tiles, id: \.0) { tile in
                        Button {
                            model.path.append(tile.2)
                        } label: {
                            VStack {
                                Image(tile.1)
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: 80, height: 80)
                                Text(tile.0)
                                    .font(.system(size: 14, weight: .heavy))
                                    .foregroundStyle(.black)
                            }
                            .padding()
                            .frame(maxWidth: .infinity)
                            .background(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                            .shadow(radius: 4)
                        }
                    }
                }
            }
            .padding()
        }
        .background(Theme.cyan.ignoresSafeArea())
        .navigationBarBackButtonHidden(true)
        .onAppear {
            if RuntimeChecks.isJailbroken() {
                model.toast = "Phone is Rooted"
                exit(0)
            }
        }
    }
}
