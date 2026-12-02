import SwiftUI
import SwiftData

struct ListView: View {
    @Query(sort: \Call.resolveBy) private var calls: [Call]
    @State private var sheetIsPresented = false
    @State private var marketsViewModel = MarketsViewModel()
    @Environment(\.modelContext) private var modelContext

    var resolvedCalls: [Call] {
        return calls.filter { $0.outcome != .pending }
    }

    var hitRate: Double {
        guard !resolvedCalls.isEmpty else { return 0 }
        let correctCount = resolvedCalls.filter { $0.outcome == .correct }.count
        return Double(correctCount) / Double(resolvedCalls.count)
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                HitRateRing(hitRate: hitRate, resolvedCount: resolvedCalls.count)
                    .frame(maxWidth: .infinity)
                    .background(.thinMaterial)

                if calls.isEmpty {
                    ContentUnavailableView(
                        "No calls yet",
                        systemImage: "chart.line.uptrend.xyaxis",
                        description: Text("Tap + to make your first call. The app scores it for you when the date arrives.")
                    )
                } else {
                    List {
                        ForEach(calls) { call in
                            NavigationLink {
                                DetailView(call: call)
                            } label: {
                                HStack {
                                    Image(systemName: call.outcome.symbolName)
                                        .font(.title2)
                                        .foregroundStyle(call.outcome.color)
                                    VStack(alignment: .leading) {
                                        Text(call.claimText)
                                            .font(.title3)
                                        if let price = marketsViewModel.price(for: call.asset) {
                                            Text("now \(price.formatted(.currency(code: "USD"))) · \(gapText(call, price: price))")
                                                .font(.caption)
                                                .foregroundStyle(isWinning(call, price: price) ? .green : .secondary)
                                        } else {
                                            Text("by \(call.resolveBy.formatted(date: .abbreviated, time: .omitted))")
                                                .font(.caption)
                                                .foregroundStyle(.secondary)
                                        }
                                    }
                                }
                            }
                            .swipeActions {
                                Button("Delete", systemImage: "trash", role: .destructive) {
                                    deleteData(call)
                                }
                                Button("Wrong", systemImage: "xmark") {
                                    resolve(call, as: .wrong)
                                }
                                .tint(.red)
                                Button("Right", systemImage: "checkmark") {
                                    resolve(call, as: .correct)
                                }
                                .tint(.green)
                            }
                        }
                    }
                    .listStyle(.plain)
                    .refreshable {
                        await marketsViewModel.getData()
                        resolveDueCalls()
                    }
                }
            }
            .navigationTitle("Called It")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add", systemImage: "plus") {
                        sheetIsPresented = true
                    }
                }
            }
            .sheet(isPresented: $sheetIsPresented) {
                NavigationStack {
                    DetailView(call: Call())
                }
            }
            .task {
                await marketsViewModel.getData()
            }
            .onChange(of: marketsViewModel.coins.count) {
                resolveDueCalls()
            }
        }
    }

    func isWinning(_ call: Call, price: Double) -> Bool {
        if call.isAbove {
            return price > call.targetPrice
        } else {
            return price < call.targetPrice
        }
    }

    // "4.2% away" or "there already", so you can see at a glance how close a call is.
    func gapText(_ call: Call, price: Double) -> String {
        if isWinning(call, price: price) {
            return "there already"
        }
        guard price > 0 else { return "" }
        let gap = abs(call.targetPrice - price) / price
        return "\(gap.formatted(.percent.precision(.fractionLength(1)))) away"
    }

    func resolveDueCalls() {
        let now = Date()
        var didChange = false
        for call in calls {
            if call.outcome == .pending && call.resolveBy < now {
                if let price = marketsViewModel.price(for: call.asset) {
                    if isWinning(call, price: price) {
                        call.outcome = .correct
                    } else {
                        call.outcome = .wrong
                    }
                    didChange = true
                }
            }
        }
        guard didChange else { return }
        do {
            try modelContext.save()
        } catch {
            print("😡 ERROR: Could not save after resolving calls. \(error.localizedDescription)")
        }
    }

    func resolve(_ call: Call, as outcome: Outcome) {
        call.outcome = outcome
        do {
            try modelContext.save()
        } catch {
            print("😡 ERROR: Could not save \(call.claimText). \(error.localizedDescription)")
        }
    }

    func deleteData(_ call: Call) {
        modelContext.delete(call)
        do {
            try modelContext.save()
        } catch {
            print("😡 ERROR: Could not save after deleting \(call.claimText). \(error.localizedDescription)")
        }
    }
}

#Preview {
    ListView()
        .modelContainer(Call.preview)
}
