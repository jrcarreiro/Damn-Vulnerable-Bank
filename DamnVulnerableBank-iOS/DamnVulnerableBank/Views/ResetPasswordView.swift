import SwiftUI

struct ResetPasswordView: View {
    @EnvironmentObject private var model: AppModel
    @State private var oldPassword = ""
    @State private var newPassword = ""
    @State private var confirmPassword = ""

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Text("PASSWORD RESET")
                    .font(.system(size: 34, weight: .heavy))
                    .padding(.top, 40)
                SecureField("Enter Old Password", text: $oldPassword)
                    .padding()
                    .overlay(RoundedRectangle(cornerRadius: 8).stroke(.black, lineWidth: 1))
                SecureField("Enter New Password", text: $newPassword)
                    .padding()
                    .overlay(RoundedRectangle(cornerRadius: 8).stroke(.black, lineWidth: 1))
                SecureField("Enter Password Again", text: $confirmPassword)
                    .padding()
                    .overlay(RoundedRectangle(cornerRadius: 8).stroke(.black, lineWidth: 1))
                Button("Login") {
                    Task { await reset() }
                }
                .buttonStyle(CircleButtonStyle())
                .frame(maxWidth: .infinity)
            }
            .padding(30)
        }
    }

    private func reset() async {
        if newPassword.trimmingCharacters(in: .whitespacesAndNewlines) != confirmPassword.trimmingCharacters(in: .whitespacesAndNewlines) {
            model.toast = "Something Entered Password is Different"
            return
        }
        do {
            _ = try await APIClient.postEncryptedRaw(
                path: "/api/user/change-password",
                body: [
                    "password": oldPassword.trimmingCharacters(in: .whitespacesAndNewlines),
                    "new_password": newPassword.trimmingCharacters(in: .whitespacesAndNewlines)
                ],
                authorized: true
            )
            model.toast = "Done"
            SessionStore.logout()
            model.path = [.login]
        } catch {
            model.toast = "Something went wrong"
        }
    }
}
