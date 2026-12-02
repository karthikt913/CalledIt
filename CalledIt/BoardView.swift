import SwiftUI
import MapKit
import FirebaseFirestore
import FirebaseAuth

struct BoardView: View {
    @FirestoreQuery(collectionPath: "calls") private var sharedCalls: [SharedCall]
    @State private var sheetIsPresented = false

    // Starts framed on campus instead of zooming out to the whole continent.
    @State private var cameraPosition: MapCameraPosition = .region(
        MKCoordinateRegion(
            center: CLLocationCoordinate2D(latitude: 42.3360, longitude: -71.1700),
            latitudinalMeters: 1200,
            longitudinalMeters: 1200
        )
    )

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                Map(position: $cameraPosition) {
                    ForEach(sharedCalls) { sharedCall in
                        Marker(sharedCall.asset.rawValue, coordinate: sharedCall.spot.coordinate)
                            .tint(sharedCall.outcome.color)
                    }
                }
                .frame(height: 220)

                if sharedCalls.isEmpty {
                    ContentUnavailableView(
                        "The board is empty",
                        systemImage: "person.3",
                        description: Text("Tap + to post a call. Everyone signed in sees it, live.")
                    )
                } else {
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
            }
            .navigationTitle("The Board")
            .navigationBarTitleDisplayMode(.inline)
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
