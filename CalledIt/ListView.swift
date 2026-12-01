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
                VStack {
                    Text(hitRate.formatted(.percent.precision(.fractionLength(0))))
                        .font(.system(size: 64))
                        .fontWeight(.black)
                        .foregroundStyle(resolvedCalls.isEmpty ? .gray : .primary)
                    Text("\(resolvedCalls.filter { $0.outcome == .correct }.count) of \(resolvedCalls.count) calls right")
                        .font(.headline)
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical)
                .background(.thinMaterial)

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
                                        Text("now \(price.formatted(.currency(code: "USD")))")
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
