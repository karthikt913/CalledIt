import SwiftUI
import MapKit
import FirebaseFirestore
import FirebaseAuth

struct BoardView: View {
    @FirestoreQuery(collectionPath: "calls") private var sharedCalls: [SharedCall]
    @State private var sheetIsPresented = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // A Map with no position of its own zooms to fit its markers.
                Map {
                    ForEach(sharedCalls) { sharedCall in
                        Marker(sharedCall.asset.rawValue, coordinate: sharedCall.spot.coordinate)
                            .tint(sharedCall.outcome.color)
                    }
                }
                .frame(height: 220)

                List {
                    ForEach(sharedCalls) { sharedCall in
                        NavigationLink {
                            BoardDetailView(sharedCall: sharedCall)
                        } label: {
                            HStack {
                                Image(systemName: sharedCall.outcome.symbolName)
                                    .font(.title2)
                                    .foregroundStyle(sharedCall.outcome.color)
                                VStack(alignment: .leading) {
                                    Text(sharedCall.claimText)
                                        .font(.title3)
                                    Text("\(sharedCall.email) · \(sharedCall.spot.rawValue)")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                            }
                        }
                        .swipeActions {
                            Button("Delete", systemImage: "trash", role: .destructive) {
                                deleteData(sharedCall)
                            }
                        }
                    }
                }
                .listStyle(.plain)
            }
            .navigationTitle("The Board")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add", systemImage: "plus") {
                        sheetIsPresented = true
                    }
                }
            }
            .sheet(isPresented: $sheetIsPresented) {
                NavigationStack {
                    BoardDetailView(sharedCall: SharedCall(email: Auth.auth().currentUser?.email ?? ""))
                }
            }
        }
    }

    func deleteData(_ sharedCall: SharedCall) {
        guard let id = sharedCall.id else {
            print("😡 ERROR: Tried to delete a call that has no id.")
            return
        }
        Task {
            do {
                try await Firestore.firestore().collection("calls").document(id).delete()
            } catch {
                print("😡 ERROR: Could not delete \(sharedCall.claimText). \(error.localizedDescription)")
            }
        }
    }
}

#Preview {
    BoardView()
}
