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

    // Only the coins you have actually called, in alphabetical order.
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
            ZStack {
                AppBackground()

                List {
                    Section("Overall") {
                        statRow("Calls made", "\(calls.count)", .white)
                        statRow("Resolved", "\(resolvedCalls.count)", .white)
                        statRow("Right", "\(correctCount)", .green)
                    }

                    Section("By asset") {
                        if symbolsWithCalls.isEmpty {
                            Text("No calls yet")
                                .foregroundStyle(.white.opacity(0.55))
                                .cardRow()
                        } else {
                            ForEach(symbolsWithCalls, id: \.self) { symbol in
                                statRow(symbol, record(for: symbol), .white.opacity(0.65))
                            }
                        }
                    }

                    Section("Account") {
                        if let email = Auth.auth().currentUser?.email {
                            statRow("Signed in as", email, .white.opacity(0.65))
                        }
                    }
                }
                .listStyle(.insetGrouped)
                .scrollContentBackground(.hidden)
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

    func statRow(_ label: String, _ value: String, _ valueColor: Color) -> some View {
        HStack {
            Text(label)
                .fontWeight(.medium)
            Spacer()
            Text(value)
                .fontWeight(.bold)
                .foregroundStyle(valueColor)
        }
        .padding(.vertical, 4)
        .cardRow()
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
