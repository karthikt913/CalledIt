import SwiftUI
import FirebaseAuth

struct LoginView: View {
    @State private var email = ""
    @State private var password = ""
    @State private var alertMessage = ""
    @State private var showingAlert = false
    @State private var isWorking = false

    var body: some View {
        ZStack {
            AppBackground()

            VStack(spacing: 18) {
                Spacer()

                Image(systemName: "chart.line.uptrend.xyaxis")
                    .font(.system(size: 44))
                    .fontWeight(.bold)
                    .foregroundStyle(.white)
                    .frame(width: 104, height: 104)
                    .glassEffect(in: .circle)   // iOS 26+ Liquid Glass

                Text("Called It")
                    .font(.system(size: 52))
                    .fontWeight(.black)
                    .foregroundStyle(.white)

                Text("Make a call. Get scored.")
                    .font(.title3)
                    .foregroundStyle(.white.opacity(0.65))

                Spacer()

                VStack(spacing: 14) {
                    TextField("", text: $email, prompt: Text("email").foregroundStyle(.white.opacity(0.5)))
                        .textFieldStyle(.plain)
                        .foregroundStyle(.white)
                        .keyboardType(.emailAddress)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .padding(.vertical, 14)
                        .padding(.horizontal, 16)
                        .background(.white.opacity(0.12), in: .rect(cornerRadius: 14))

                    SecureField("", text: $password, prompt: Text("password").foregroundStyle(.white.opacity(0.5)))
                        .textFieldStyle(.plain)
                        .foregroundStyle(.white)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .padding(.vertical, 14)
                        .padding(.horizontal, 16)
                        .background(.white.opacity(0.12), in: .rect(cornerRadius: 14))

                    Button {
                        logIn()
                    } label: {
                        if isWorking {
                            ProgressView()
                                .frame(maxWidth: .infinity)
                        } else {
                            Text("Log In")
                                .fontWeight(.semibold)
                                .foregroundStyle(.white)
                                .frame(maxWidth: .infinity)
                        }
                    }
                    .buttonStyle(.glassProminent)
                    .controlSize(.large)
                    .tint(Brand.accent)
                    .disabled(email.isEmpty || password.isEmpty || isWorking)

                    Button {
                        signUp()
                    } label: {
                        Text("Create an account")
                            .fontWeight(.semibold)
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(.white.opacity(0.14), in: .capsule)
                    }
                    .disabled(email.isEmpty || password.isEmpty || isWorking)
                }
                .font(.title3)
                .padding(22)
                .glassEffect(in: .rect(cornerRadius: 28))   // iOS 26+ Liquid Glass

                Spacer()
            }
            .padding(.horizontal, 28)
        }
        .preferredColorScheme(.dark)
        .alert(alertMessage, isPresented: $showingAlert) {
            Button("OK", role: .cancel) { }
        }
    }

    func signUp() {
        isWorking = true
        Task {
            do {
                try await Auth.auth().createUser(withEmail: email, password: password)
            } catch {
                print("😡 ERROR: Could not sign up \(email). \(error.localizedDescription)")
                alertMessage = error.localizedDescription
                showingAlert = true
            }
            isWorking = false
        }
    }

    func logIn() {
        isWorking = true
        Task {
            do {
                try await Auth.auth().signIn(withEmail: email, password: password)
            } catch {
                print("😡 ERROR: Could not log in \(email). \(error.localizedDescription)")
                alertMessage = error.localizedDescription
                showingAlert = true
            }
            isWorking = false
        }
    }
}

#Preview {
    LoginView()
}
