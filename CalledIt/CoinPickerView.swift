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
        ZStack {
            AppBackground()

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
                        HStack(spacing: 12) {
                            AsyncImage(url: URL(string: coin.image)) { image in
                                image
                                    .resizable()
                                    .scaledToFit()
                            } placeholder: {
                                ProgressView()
                            }
                            .frame(width: 32, height: 32)

                            VStack(alignment: .leading, spacing: 2) {
                                Text(coin.name)
                                    .font(.headline)
                                Text(coin.symbol.uppercased())
                                    .font(.caption)
                                    .foregroundStyle(.white.opacity(0.55))
                            }

                            Spacer()

                            Text(coin.current_price.formatted(.currency(code: "USD")))
                                .foregroundStyle(.white.opacity(0.65))

                            if coin.id == selectedID {
                                Image(systemName: "checkmark")
                                    .foregroundStyle(Brand.accent)
                                    .fontWeight(.bold)
                            }
                        }
                        .padding(.vertical, 6)
                    }
                    .foregroundStyle(.white)
                    .cardRow()
                }
                .listStyle(.plain)
                .scrollContentBackground(.hidden)
            }
        }
        .searchable(text: $searchText, prompt: "Search any coin")
        .navigationTitle("Pick an asset")
        .navigationBarTitleDisplayMode(.inline)
    }
}
