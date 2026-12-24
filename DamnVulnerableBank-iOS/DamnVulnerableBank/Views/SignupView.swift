import SwiftUI

struct SignupView: View {
    @EnvironmentObject private var model: AppModel
    @State private var username = ""
    @State private var password = ""

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                Text("SIGNUP")
                    .font(.system(size: 40, weight: .heavy))
                    .padding(.top, 40)
                TextField("Enter Username", text: $username)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .padding()
                    .overlay(RoundedRectangle(cornerRadius: 8).stroke(.black, lineWidth: 1))
                SecureField("Enter Password", text: $password)
                    .padding()
                    .overlay(RoundedRectangle(cornerRadius: 8).stroke(.black, lineWidth: 1))
                Button("Signup") {
                    Task { await register() }
                }
                .buttonStyle(CircleButtonStyle())
                .frame(maxWidth: .infinity)
            }
            .padding(30)
        }
    }

    private func register() async {
        do {
            let raw = try await APIClient.postEncryptedRaw(
                path: "/api/user/register",
                body: [
                    "username": username.trimmingCharacters(in: .whitespacesAndNewlines),
                    "password": password.trimmingCharacters(in: .whitespacesAndNewlines)
                ],
                authorized: false
            )
            model.toast = "User created\(raw)"
            model.path = [.login]
        } catch {
            model.toast = "You did something wrong"
        }
    }
}
