import Foundation
import Observation

@Observable
class MarketsViewModel {
    var coins: [MarketCoin] = []
    var isLoading = false

    let urlString = "https://api.coingecko.com/api/v3/coins/markets"

    // One call gets the top 250 coins by market cap. That list is both the
    // menu you pick from and the source of every price the app needs, so the
    // app never has to know in advance which coins you care about.
    func getData() async {
        guard !isLoading else { return }
        isLoading = true
        do {
            coins = try await APIClient.fetch([MarketCoin].self, from: urlString, queryItems: [
                "vs_currency": "usd",
                "order": "market_cap_desc",
                "per_page": "250",
                "page": "1"
            ])
            print("😎 Prices in! \(coins.count) coins")
        } catch {
            print("😡 ERROR: Could not get prices from \(urlString). \(error.localizedDescription)")
        }
        isLoading = false
    }

    // The live price for one coin, or nil if we have not loaded it yet.
    func price(forID id: String) -> Double? {
        for coin in coins {
            if coin.id == id {
                return coin.current_price
            }
        }
        return nil
    }
}
