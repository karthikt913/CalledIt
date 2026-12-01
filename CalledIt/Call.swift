import Foundation
import SwiftData

@Model
class Call {
    var asset = Asset.bitcoin
    var isAbove = true
    var targetPrice = 0.0
    var dateMade = Date()
    var resolveBy = Date()
    var outcome = Outcome.pending
    var notes = ""

    init(asset: Asset = .bitcoin, isAbove: Bool = true, targetPrice: Double = 0.0, dateMade: Date = Date(), resolveBy: Date = Date(), outcome: Outcome = .pending, notes: String = "") {
        self.asset = asset
        self.isAbove = isAbove
        self.targetPrice = targetPrice
        self.dateMade = dateMade
        self.resolveBy = resolveBy
        self.outcome = outcome
        self.notes = notes
    }

    // Built from the other properties, so it is not stored.
    var claimText: String {
        return "\(asset.rawValue) \(isAbove ? "above" : "below") \(targetPrice.formatted(.currency(code: "USD")))"
    }
}

// Sample data for the Preview canvas only. It lives in memory, never on the device.
extension Call {
    @MainActor
    static var preview: ModelContainer {
        do {
            let container = try ModelContainer(for: Call.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
            container.mainContext.insert(Call(asset: .bitcoin, isAbove: true, targetPrice: 95000, resolveBy: Date.now.addingTimeInterval(86400 * 14), notes: "ETF flows still look strong."))
            container.mainContext.insert(Call(asset: .ethereum, isAbove: false, targetPrice: 3000, resolveBy: Date.now.addingTimeInterval(86400 * 7), notes: "Gas fees falling, demand with it."))
            container.mainContext.insert(Call(asset: .solana, isAbove: true, targetPrice: 200, resolveBy: Date.now.addingTimeInterval(-86400 * 3), outcome: .correct, notes: "Called this one in my journal."))
            container.mainContext.insert(Call(asset: .dogecoin, isAbove: true, targetPrice: 1, resolveBy: Date.now.addingTimeInterval(-86400 * 10), outcome: .wrong, notes: "This was a joke and I was wrong anyway."))
            container.mainContext.insert(Call(asset: .bitcoin, isAbove: false, targetPrice: 60000, resolveBy: Date.now.addingTimeInterval(-86400 * 20), outcome: .wrong, notes: "Panicked. Lesson learned."))
            return container
        } catch {
            fatalError("😡 ERROR: Could not create the preview ModelContainer. \(error.localizedDescription)")
        }
    }
}
