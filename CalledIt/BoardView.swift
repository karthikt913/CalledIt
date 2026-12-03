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
            ZStack {
                AppBackground()

                VStack(spacing: 0) {
                    Map(position: $cameraPosition) {
                        ForEach(sharedCalls) { sharedCall in
                            Marker(sharedCall.assetSymbol, coordinate: sharedCall.spot.coordinate)
                                .tint(sharedCall.outcome.color)
                        }
                    }
                    .frame(height: 220)
                    .clipShape(.rect(cornerRadius: 24))
                    .padding(.horizontal)
                    .padding(.bottom, 6)

                    if sharedCalls.isEmpty {
                        ContentUnavailableView(
                            "The board is empty",
                            systemImage: "person.3",
                            description: Text("Swipe right on one of your own calls and tap Post to put it here.")
                        )
                    } else {
                        List {
                            ForEach(sharedCalls) { sharedCall in
                                NavigationLink {
                                    BoardDetailView(sharedCall: sharedCall)
                                } label: {
                                    boardRow(sharedCall)
                                }
                                .cardRow()
                                .swipeActions {
                                    Button("Delete", systemImage: "trash", role: .destructive) {
                                        deleteData(sharedCall)
                                    }
                                }
                            }
                        }
                        .listStyle(.plain)
                        .scrollContentBackground(.hidden)
                    }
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

    func boardRow(_ sharedCall: SharedCall) -> some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(sharedCall.outcome.color.opacity(0.18))
                    .frame(width: 42, height: 42)
                if sharedCall.assetImage.isEmpty {
                    Image(systemName: sharedCall.outcome.symbolName)
                        .font(.title3)
                        .foregroundStyle(sharedCall.outcome.color)
                } else {
                    AsyncImage(url: URL(string: sharedCall.assetImage)) { image in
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
                Text(sharedCall.claimText)
                    .font(.headline)
                Text("\(sharedCall.email) · \(sharedCall.spot.rawValue)")
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.55))
            }

            Spacer()

            Image(systemName: sharedCall.outcome.symbolName)
                .foregroundStyle(sharedCall.outcome.color)
        }
        .padding(.vertical, 6)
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
