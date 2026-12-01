import SwiftUI
import SwiftData

struct StatsView: View {
    @Query private var calls: [Call]

    var resolvedCalls: [Call] {
        return calls.filter { $0.outcome != .pending }
    }

    var correctCount: Int {
        return resolvedCalls.filter { $0.outcome == .correct }.count
    }

    var body: some View {
        NavigationStack {
            List {
                Section("Overall") {
                    HStack {
                        Text("Calls made")
                        Spacer()
                        Text("\(calls.count)")
                            .fontWeight(.bold)
                    }
                    HStack {
                        Text("Resolved")
                        Spacer()
                        Text("\(resolvedCalls.count)")
                            .fontWeight(.bold)
                    }
                    HStack {
                        Text("Right")
                        Spacer()
                        Text("\(correctCount)")
                            .fontWeight(.bold)
                            .foregroundStyle(.green)
                    }
                }

                Section("By asset") {
                    ForEach(Asset.allCases, id: \.self) { asset in
                        HStack {
                            Text(asset.rawValue)
                                .fontWeight(.bold)
                            Spacer()
                            Text(record(for: asset))
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }
            .navigationTitle("Record")
        }
    }

    // "2 of 3 right" for one asset, or "no calls yet".
    func record(for asset: Asset) -> String {
        let assetCalls = resolvedCalls.filter { $0.asset == asset }
        guard !assetCalls.isEmpty else { return "no calls yet" }
        let right = assetCalls.filter { $0.outcome == .correct }.count
        return "\(right) of \(assetCalls.count) right"
    }
}

#Preview {
    StatsView()
        .modelContainer(Call.preview)
}
