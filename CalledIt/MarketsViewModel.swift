import Foundation
import Observation

@Observable
class MarketsViewModel {
    var coins: [MarketCoin] = []
    var isLoading = false

    let urlString = "https://api.coingecko.com/api/v3/coins/markets"

    func getData() async {
        guard !isLoading else { return }
        isLoading = true
        do {
            coins = try await APIClient.fetch([MarketCoin].self, from: urlString, queryItems: [
                "vs_currency": "usd",
                "ids": "bitcoin,ethereum,solana,dogecoin"
            ])
            print("😎 Prices in! \(coins.count) coins")
        } catch {
            print("😡 ERROR: Could not get prices from \(urlString). \(error.localizedDescription)")
        }
        isLoading = false
    }

    // The live price for one of our four assets, or nil if we have not loaded it yet.
    func price(for asset: Asset) -> Double? {
        for coin in coins {
            if coin.id == asset.apiID {
                return coin.current_price
            }
        }
        return nil
    }
}
