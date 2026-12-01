import SwiftUI
import SwiftData

struct ContentView: View {
    var body: some View {
        TabView {
            Tab("My Calls", systemImage: "checklist") {
                ListView()
            }
            Tab("Markets", systemImage: "chart.line.uptrend.xyaxis") {
                MarketsView()
            }
            Tab("Record", systemImage: "trophy") {
                StatsView()
            }
        }
    }
}

#Preview {
    ContentView()
        .modelContainer(Call.preview)
}
