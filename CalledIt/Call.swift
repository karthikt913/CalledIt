import Foundation
import SwiftData

@Model
class Call {
    // The asset is stored as plain text now, not an enum, so a call can be made
    // on any coin CoinGecko knows about rather than a fixed list.
    var assetID = "bitcoin"      // CoinGecko's own id, used to look up the price
    var assetSymbol = "BTC"      // the ticker, for display
    var assetName = "Bitcoin"    // the full name, for display
    var assetImage = ""          // a web address for the coin's logo

    var isAbove = true
    var targetPrice = 0.0
    var dateMade = Date()
    var resolveBy = Date()
    var outcome = Outcome.pending
    var notes = ""
    var spot = Spot.fulton          // where on campus the call was made
    var postedToBoard = false       // true once it has been shared publicly

    init(assetID: String = "bitcoin", assetSymbol: String = "BTC", assetName: String = "Bitcoin", assetImage: String = "", isAbove: Bool = true, targetPrice: Double = 0.0, dateMade: Date = Date(), resolveBy: Date = Date(), outcome: Outcome = .pending, notes: String = "", spot: Spot = .fulton, postedToBoard: Bool = false) {
        self.assetID = assetID
        self.assetSymbol = assetSymbol
        self.assetName = assetName
        self.assetImage = assetImage
        self.isAbove = isAbove
        self.targetPrice = targetPrice
        self.dateMade = dateMade
        self.resolveBy = resolveBy
        self.outcome = outcome
        self.notes = notes
        self.spot = spot
        self.postedToBoard = postedToBoard
    }

    // Built from the other properties, so it is not stored.
    var claimText: String {
        return "\(assetSymbol) \(isAbove ? "above" : "below") \(targetPrice.formatted(.currency(code: "USD")))"
    }
}

// Sample data for the Preview canvas only. It lives in memory, never on the device.
extension Call {
    @MainActor
    static var preview: ModelContainer {
        do {
            let container = try ModelContainer(for: Call.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
            container.mainContext.insert(Call(assetID: "bitcoin", assetSymbol: "BTC", assetName: "Bitcoin", isAbove: true, targetPrice: 95000, resolveBy: Date.now.addingTimeInterval(86400 * 14), notes: "ETF flows still look strong."))
            container.mainContext.insert(Call(assetID: "ethereum", assetSymbol: "ETH", assetName: "Ethereum", isAbove: false, targetPrice: 3000, resolveBy: Date.now.addingTimeInterval(86400 * 7), notes: "Gas fees falling, demand with it."))
            container.mainContext.insert(Call(assetID: "solana", assetSymbol: "SOL", assetName: "Solana", isAbove: true, targetPrice: 200, resolveBy: Date.now.addingTimeInterval(-86400 * 3), outcome: .correct, notes: "Called this one in my journal."))
            container.mainContext.insert(Call(assetID: "dogecoin", assetSymbol: "DOGE", assetName: "Dogecoin", isAbove: true, targetPrice: 1, resolveBy: Date.now.addingTimeInterval(-86400 * 10), outcome: .wrong, notes: "This was a joke and I was wrong anyway."))
            container.mainContext.insert(Call(assetID: "bitcoin", assetSymbol: "BTC", assetName: "Bitcoin", isAbove: false, targetPrice: 60000, resolveBy: Date.now.addingTimeInterval(-86400 * 20), outcome: .wrong, notes: "Panicked. Lesson learned."))
            return container
        } catch {
            fatalError("😡 ERROR: Could not create the preview ModelContainer. \(error.localizedDescription)")
        }
    }
}
