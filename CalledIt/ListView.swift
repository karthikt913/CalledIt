import SwiftUI
import SwiftData
import FirebaseFirestore
import FirebaseAuth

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
            ZStack {
                AppBackground()

                VStack(spacing: 0) {
                    HitRateRing(hitRate: hitRate, resolvedCount: resolvedCalls.count)
                        .frame(maxWidth: .infinity)
                        .glassEffect(in: .rect(cornerRadius: 28))
                        .padding(.horizontal)
                        .padding(.bottom, 6)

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
                                    callRow(call)
                                }
                                .cardRow()
                                .swipeActions(edge: .leading) {
                                    if !call.postedToBoard {
                                        Button("Post", systemImage: "person.3.fill") {
                                            postToBoard(call)
                                        }
                                        .tint(Brand.accent)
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
                        .scrollContentBackground(.hidden)
                        .refreshable {
                            await marketsViewModel.getData()
                            resolveDueCalls()
                        }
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

    // One row of the list. Pulled out of body so body stays readable.
    func callRow(_ call: Call) -> some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(call.outcome.color.opacity(0.18))
                    .frame(width: 42, height: 42)
                if call.assetImage.isEmpty {
                    Image(systemName: call.outcome.symbolName)
                        .font(.title3)
                        .foregroundStyle(call.outcome.color)
                } else {
                    AsyncImage(url: URL(string: call.assetImage)) { image in
                        image
                            .resizable()
                            .scaledToFit()
                    } placeholder: {
                        ProgressView()
                    }
                    .frame(width: 26, height: 26)
                }
            }

            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 6) {
                    Text(call.claimText)
                        .font(.headline)
                    if call.postedToBoard {
                        Image(systemName: "person.3.fill")
                            .font(.caption2)
                            .foregroundStyle(Brand.accent)
                    }
                }
                if let price = marketsViewModel.price(forID: call.assetID) {
                    Text("now \(price.formatted(.currency(code: "USD"))) · \(gapText(call, price: price))")
                        .font(.caption)
                        .foregroundStyle(isWinning(call, price: price) ? .green : .white.opacity(0.55))
                } else {
                    Text("by \(call.resolveBy.formatted(date: .abbreviated, time: .omitted))")
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.55))
                }
            }

            Spacer()

            Image(systemName: call.outcome.symbolName)
                .foregroundStyle(call.outcome.color)
        }
        .padding(.vertical, 6)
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

    // Copies a private call onto the public board, so you only enter it once.
    func postToBoard(_ call: Call) {
        let shared = SharedCall(
            email: Auth.auth().currentUser?.email ?? "",
            assetID: call.assetID,
            assetSymbol: call.assetSymbol,
            assetName: call.assetName,
            assetImage: call.assetImage,
            isAbove: call.isAbove,
            targetPrice: call.targetPrice,
            resolveBy: call.resolveBy,
            outcome: call.outcome,
            spot: call.spot
        )
        Task {
            do {
                let data = try Firestore.Encoder().encode(shared)
                try await Firestore.firestore().collection("calls").document().setData(data)
                call.postedToBoard = true
                try modelContext.save()
                print("😎 Posted \(call.claimText) to the board.")
            } catch {
                print("😡 ERROR: Could not post \(call.claimText) to the board. \(error.localizedDescription)")
            }
        }
    }

    func resolveDueCalls() {
        let now = Date()
        var didChange = false
        for call in calls {
            if call.outcome == .pending && call.resolveBy < now {
                if let price = marketsViewModel.price(forID: call.assetID) {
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
