import SwiftUI

// A searchable list of every coin we loaded. Tapping one hands it back to
// whichever screen pushed this view, through the onSelect closure.
struct CoinPickerView: View {
    let coins: [MarketCoin]
    let selectedID: String
    let onSelect: (MarketCoin) -> Void

    @State private var searchText = ""
    @Environment(\.dismiss) private var dismiss

    var filteredCoins: [MarketCoin] {
        guard !searchText.isEmpty else { return coins }
        return coins.filter { coin in
            coin.name.localizedCaseInsensitiveContains(searchText) ||
            coin.symbol.localizedCaseInsensitiveContains(searchText)
        }
    }

    var body: some View {
        Group {
            if coins.isEmpty {
                ProgressView()
                    .controlSize(.extraLarge)
            } else if filteredCoins.isEmpty {
                ContentUnavailableView.search(text: searchText)
            } else {
                List(filteredCoins) { coin in
                    Button {
                        onSelect(coin)
                        dismiss()
                    } label: {
                        HStack {
                            AsyncImage(url: URL(string: coin.image)) { image in
                                image
                                    .resizable()
                                    .scaledToFit()
                            } placeholder: {
                                ProgressView()
                            }
                            .frame(width: 32, height: 32)

                            VStack(alignment: .leading) {
                                Text(coin.name)
                                    .font(.headline)
                                Text(coin.symbol.uppercased())
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }

                            Spacer()

                            Text(coin.current_price.formatted(.currency(code: "USD")))
                                .foregroundStyle(.secondary)

                            if coin.id == selectedID {
                                Image(systemName: "checkmark")
                                    .foregroundStyle(.indigo)
                                    .fontWeight(.bold)
                            }
                        }
                    }
                    .foregroundStyle(.primary)
                }
                .listStyle(.plain)
            }
        }
        .searchable(text: $searchText, prompt: "Search any coin")
        .navigationTitle("Pick an asset")
        .navigationBarTitleDisplayMode(.inline)
    }
}
