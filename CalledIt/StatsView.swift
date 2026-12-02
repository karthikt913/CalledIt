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

    // "2 of 3 right" for one asset, or "no calls yet".
    func record(for asset: Asset) -> String {
        let assetCalls = resolvedCalls.filter { $0.asset == asset }
        guard !assetCalls.isEmpty else { return "no calls yet" }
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
