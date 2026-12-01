import SwiftUI

enum Outcome: String, Codable, CaseIterable {
    case pending = "Pending"
    case correct = "Correct"
    case wrong = "Wrong"

    var color: Color {
        switch self {
        case .pending: return .gray
        case .correct: return .green
        case .wrong: return .red
        }
    }

    var symbolName: String {
        switch self {
        case .pending: return "clock"
        case .correct: return "checkmark.circle.fill"
        case .wrong: return "xmark.circle.fill"
        }
    }
}

enum Asset: String, Codable, CaseIterable {
    case bitcoin = "BTC"
    case ethereum = "ETH"
    case solana = "SOL"
    case dogecoin = "DOGE"

    // The name CoinGecko's API uses for this coin.
    var apiID: String {
        switch self {
        case .bitcoin: return "bitcoin"
        case .ethereum: return "ethereum"
        case .solana: return "solana"
        case .dogecoin: return "dogecoin"
        }
    }
}
