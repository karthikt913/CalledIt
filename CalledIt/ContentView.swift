import SwiftUI
import SwiftData
import FirebaseAuth

struct ContentView: View {
    @State private var signedIn = false
    @State private var authChecked = false

    var body: some View {
        Group {
            if !authChecked {
                ProgressView()
            } else if signedIn {
                MainTabView()
            } else {
                LoginView()
            }
        }
        .task {
            // Firebase sends a value now, and again every time someone signs in or out.
            for await user in Auth.auth().authStateChanges {
                signedIn = (user != nil)
                authChecked = true
            }
        }
    }
}

#Preview {
    ContentView()
        .modelContainer(Call.preview)
}
