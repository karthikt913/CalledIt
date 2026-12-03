import Foundation
import FirebaseFirestore

struct SharedCall: Codable, Identifiable {
    @DocumentID var id: String?   // nil until Firestore saves it and gives it one
    var email = ""

    var assetID = "bitcoin"
    var assetSymbol = "BTC"
    var assetName = "Bitcoin"
    var assetImage = ""

    var isAbove = true
    var targetPrice = 0.0
    var resolveBy = Date()
    var outcome = Outcome.pending
    var spot = Spot.fulton

    // Built from the other properties, so it is not saved to Firestore.
    var claimText: String {
        return "\(assetSymbol) \(isAbove ? "above" : "below") \(targetPrice.formatted(.currency(code: "USD")))"
    }
}
