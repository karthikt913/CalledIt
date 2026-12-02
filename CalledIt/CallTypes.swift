import SwiftUI
import MapKit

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

// Where on campus a call was made, so The Board can map them.
enum Spot: String, Codable, CaseIterable {
    case fulton = "Fulton Hall"
    case oneill = "O'Neill Library"
    case bapst = "Bapst Library"
    case lower = "Lower Dining"
    case stokes = "Stokes Hall"

    var coordinate: CLLocationCoordinate2D {
        switch self {
        case .fulton: return CLLocationCoordinate2D(latitude: 42.3390, longitude: -71.1695)
        case .oneill: return CLLocationCoordinate2D(latitude: 42.3360, longitude: -71.1700)
        case .bapst: return CLLocationCoordinate2D(latitude: 42.3368, longitude: -71.1715)
        case .lower: return CLLocationCoordinate2D(latitude: 42.3340, longitude: -71.1680)
        case .stokes: return CLLocationCoordinate2D(latitude: 42.3353, longitude: -71.1725)
        }
    }
}
