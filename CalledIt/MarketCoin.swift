import Foundation

// One coin from https://api.coingecko.com/api/v3/coins/markets
// Property names match the JSON keys exactly, underscores included.
struct MarketCoin: Codable, Identifiable {
    var id: String                              // "bitcoin" — CoinGecko's own id, so no UUID is needed
    var symbol: String                          // "btc"
    var name: String                            // "Bitcoin"
    var image: String                           // a web address for the coin's logo
    var current_price: Double
    var price_change_percentage_24h: Double?    // optional because the API sends null for a brand new coin
}
