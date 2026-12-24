import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var model: AppModel

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                Image("bn")
                    .resizable()
                    .scaledToFill()
                    .frame(height: 220)
                    .clipped()
                    .background(Theme.blue)
                    .padding(.top, 20)

                Text("Welcome to Vulnerable Bank")
                    .font(.system(size: 32, weight: .heavy))
                    .multilineTextAlignment(.center)

                HStack(spacing: 16) {
                    Button("Login") { model.path.append(.login) }
                        .buttonStyle(CircleButtonStyle())
                    Button("Signup") { model.path.append(.signup) }
                        .buttonStyle(CircleButtonStyle())
                }

                TextField("API URL  e.g http://127.0.0.1:3000", text: $model.apiURLField)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .keyboardType(.URL)
                    .padding(.horizontal)

                Button(model.healthLabel) {
                    Task { await runHealthCheck() }
                }
                .buttonStyle(CircleButtonStyle())
                .foregroundStyle(healthColor)
            }
            .padding(24)
        }
        .background(Theme.cyan.ignoresSafeArea())
        .navigationBarHidden(true)
    }

    private var healthColor: Color {
        switch model.healthIsUp {
        case true: return .green
        case false: return .red
        case nil: return .white
        }
    }

    private func runHealthCheck() async {
        let api = model.apiURLField.trimmingCharacters(in: .whitespacesAndNewlines)
        SessionStore.apiURL = api
        let hardcoded = "GmdBWksdEwAZFAlLVEdDX1FKS0JtQU1DHggaBkNXQQFjTkdBTUMJBgMCFQUIFA5MXUFPDxUdBg4PCkNWY05HQU1DFAYaDwgDBlhTTkUSAgwfHQcJBk9rWkkTbRw="
        let decrypted = EncryptDecrypt.decrypt(hardcoded)
        print("DECRYPTING: \(decrypted)")
        do {
            let up = try await APIClient.healthCheck()
            model.healthIsUp = up
            model.healthLabel = up ? "Api is Up" : "Api is Down"
        } catch {
            model.healthIsUp = false
            model.healthLabel = "Api is Down"
        }
    }
}
