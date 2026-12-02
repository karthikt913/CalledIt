import SwiftUI
import SwiftData
import FirebaseCore

@main
struct CalledItApp: App {
    init() {
        FirebaseApp.configure()
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .modelContainer(for: Call.self)
        }
    }
}
