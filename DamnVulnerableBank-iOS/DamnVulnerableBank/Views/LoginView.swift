import SwiftUI

struct LoginView: View {
    @EnvironmentObject private var model: AppModel
    @State private var username = ""
    @State private var password = ""
    @State private var busy = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                Text("LOGIN")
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
                if busy {
                    ProgressView()
                        .frame(maxWidth: .infinity)
                }
                Button("Login") {
                    Task { await login() }
                }
                .buttonStyle(CircleButtonStyle())
                .frame(maxWidth: .infinity)
            }
            .padding(30)
        }
        .navigationBarTitleDisplayMode(.inline)
    }

    private func login() async {
        busy = true
        defer { busy = false }
        do {
            let raw = try await APIClient.postEncryptedRaw(
                path: "/api/user/login",
                body: [
                    "username": username.trimmingCharacters(in: .whitespacesAndNewlines),
                    "password": password.trimmingCharacters(in: .whitespacesAndNewlines)
                ],
                authorized: false
            )
            guard let data = raw.data(using: .utf8),
                  let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
                  let status = json["status"] as? [String: Any],
                  let code = status["code"] as? Int else {
                model.toast = "Something went wrong"
                model.path = [.login]
                return
            }
            if code != 200 {
                let message = (json["data"] as? [String: Any])?["message"] as? String ?? "Incorrect username or password"
                model.toast = "Error: \(message)"
                model.path = [.login]
                return
            }
            let token = (json["data"] as? [String: Any])?["accessToken"] as? String ?? ""
            print("accesstoken \(token)")
            SessionStore.accessToken = token
            SessionStore.isLoggedIn = true
            model.path = [.dashboard]
        } catch {
            model.toast = "Something went wrong"
            model.path = [.login]
        }
    }
}
