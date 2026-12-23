import SwiftUI

struct RootView: View {
    @EnvironmentObject private var model: AppModel

    var body: some View {
        Group {
            if model.showSplash {
                SplashView()
            } else {
                NavigationStack(path: $model.path) {
                    HomeView()
                        .navigationDestination(for: AppRoute.self) { route in
                            destination(for: route)
                        }
                }
            }
        }
        .alert("Damn Vulnerable Bank", isPresented: Binding(
            get: { model.toast != nil },
            set: { if !$0 { model.toast = nil } }
        )) {
            Button("OK", role: .cancel) { model.toast = nil }
        } message: {
            Text(model.toast ?? "")
        }
    }

    @ViewBuilder
    private func destination(for route: AppRoute) -> some View {
        switch route {
        case .login:
            LoginView()
        case .signup:
            SignupView()
        case .dashboard:
            DashboardView()
        case .addBeneficiary:
            AddBeneficiaryView()
        case .viewBeneficiary:
            BeneficiaryListView(transferMode: false)
        case .transferPicker:
            BeneficiaryListView(transferMode: true)
        case .sendMoney(let account):
            SendMoneyView(prefilledAccount: account)
        case .transactions:
            TransactionsView()
        case .pendingBeneficiaries:
            PendingBeneficiariesView()
        case .approveBeneficiary(let id):
            ApproveBeneficiaryView(pendingID: id)
        case .currencyRates(let url):
            CurrencyRatesView(overrideURL: url)
        case .resetPassword:
            ResetPasswordView()
        case .profile:
            ProfileView()
        case .balance:
            BalanceView()
        }
    }
}
