import SwiftUI
import FirebaseAuth

struct LoginView: View {
    @State private var email = ""
    @State private var password = ""
    @State private var alertMessage = ""
    @State private var showingAlert = false
    @State private var isWorking = false

    var body: some View {
        VStack(spacing: 16) {
            Spacer()

            Text("Called It")
                .font(.system(size: 52))
                .fontWeight(.black)

            Text("Make a call. Get scored.")
                .font(.title3)
                .foregroundStyle(.secondary)

            Spacer()

            TextField("email", text: $email)
                .textFieldStyle(.roundedBorder)
                .keyboardType(.emailAddress)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()

            SecureField("password", text: $password)
                .textFieldStyle(.roundedBorder)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()

            HStack {
                Button("Sign Up") {
                    signUp()
                }
                .tint(.gray)

                Button("Log In") {
                    logIn()
                }
            }
            .buttonStyle(.glassProminent)
            .font(.title2)
            .disabled(email.isEmpty || password.isEmpty || isWorking)

            Spacer()
        }
        .padding(.horizontal, 32)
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
