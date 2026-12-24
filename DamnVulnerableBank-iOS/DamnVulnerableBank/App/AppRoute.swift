import Foundation

enum AppRoute: Hashable {
    case login
    case signup
    case dashboard
    case addBeneficiary
    case viewBeneficiary
    case transferPicker
    case sendMoney(account: String?)
    case transactions
    case pendingBeneficiaries
    case approveBeneficiary(id: String)
    case currencyRates(url: String?)
    case resetPassword
    case profile
    case balance
}
