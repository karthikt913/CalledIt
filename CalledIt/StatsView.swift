import SwiftUI
import SwiftData
import FirebaseAuth

struct StatsView: View {
    @Query private var calls: [Call]

    var resolvedCalls: [Call] {
        return calls.filter { $0.outcome != .pending }
    }

    var correctCount: Int {
        return resolvedCalls.filter { $0.outcome == .correct }.count
    }

    // Only the coins you have actually called, in the order you first called them.
    var symbolsWithCalls: [String] {
        var symbols: [String] = []
        for call in calls {
            if !symbols.contains(call.assetSymbol) {
                symbols.append(call.assetSymbol)
            }
        }
        return symbols.sorted()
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
                    if symbolsWithCalls.isEmpty {
                        Text("No calls yet")
                            .foregroundStyle(.secondary)
                    } else {
                        ForEach(symbolsWithCalls, id: \.self) { symbol in
                            HStack {
                                Text(symbol)
                                    .fontWeight(.bold)
                                Spacer()
                                Text(record(for: symbol))
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                }

                Section("Account") {
                    if let email = Auth.auth().currentUser?.email {
                        HStack {
                            Text("Signed in as")
                            Spacer()
                            Text(email)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }
            .navigationTitle("Record")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Sign Out") {
                        signOut()
                    }
                }
            }
        }
    }

    // "2 of 3 right" for one coin, or "still open" if none have resolved.
    func record(for symbol: String) -> String {
        let assetCalls = resolvedCalls.filter { $0.assetSymbol == symbol }
        guard !assetCalls.isEmpty else { return "still open" }
        let right = assetCalls.filter { $0.outcome == .correct }.count
        return "\(right) of \(assetCalls.count) right"
    }

    func signOut() {
        do {
            try Auth.auth().signOut()
        } catch {
            print("😡 ERROR: Could not sign out. \(error.localizedDescription)")
        }
    }
}

#Preview {
    StatsView()
        .modelContainer(Call.preview)
}
