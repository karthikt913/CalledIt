import SwiftUI
import SwiftData

@main
struct CalledItApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
                .modelContainer(for: Call.self)
        }
    }
}
