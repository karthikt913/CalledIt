import SwiftUI
import SwiftData

struct MainTabView: View {
    var body: some View {
        TabView {
            Tab("My Calls", systemImage: "checklist") {
                ListView()
            }
            Tab("The Board", systemImage: "person.3") {
                BoardView()
            }
            Tab("Markets", systemImage: "chart.line.uptrend.xyaxis") {
                MarketsView()
            }
            Tab("Record", systemImage: "trophy") {
                StatsView()
            }
        }
        .tint(Brand.accent)
        .preferredColorScheme(.dark)
    }
}

#Preview {
    MainTabView()
        .modelContainer(Call.preview)
}
