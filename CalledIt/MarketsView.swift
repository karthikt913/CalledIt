import SwiftUI

struct MarketsView: View {
    @State private var viewModel = MarketsViewModel()
    @State private var searchText = ""

    var filteredCoins: [MarketCoin] {
        guard !searchText.isEmpty else { return viewModel.coins }
        return viewModel.coins.filter { coin in
            coin.name.localizedCaseInsensitiveContains(searchText) ||
            coin.symbol.localizedCaseInsensitiveContains(searchText)
        }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                AppBackground()

                ScrollView {
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 160))], spacing: 16) {
                        ForEach(filteredCoins) { coin in
                            VStack(spacing: 8) {
                                AsyncImage(url: URL(string: coin.image)) { image in
                                    image
                                        .resizable()
                                        .scaledToFit()
                                } placeholder: {
                                    ProgressView()
                                }
                                .frame(width: 44, height: 44)

                                Text(coin.name)
                                    .font(.headline)
                                    .multilineTextAlignment(.center)
                                    .lineLimit(1)

                                Text(coin.current_price.formatted(.currency(code: "USD")))
                                    .font(.title3)
                                    .fontWeight(.bold)

                                if let change = coin.price_change_percentage_24h {
                                    Text("\(change.formatted(.number.precision(.fractionLength(2))))% today")
                                        .font(.caption)
                                        .foregroundStyle(change < 0 ? .red : .green)
                                }
                            }
                            .frame(maxWidth: .infinity)
                            .padding()
                            .glassEffect(in: .rect(cornerRadius: 20))
                        }
                    }
                    .padding()
                }
                .scrollContentBackground(.hidden)
            }
            .navigationTitle("Markets")
            .searchable(text: $searchText, prompt: "Search any coin")
            .overlay {
                if viewModel.isLoading && viewModel.coins.isEmpty {
                    ProgressView()
                        .controlSize(.extraLarge)
                } else if !searchText.isEmpty && filteredCoins.isEmpty {
                    ContentUnavailableView.search(text: searchText)
                }
            }
            .refreshable {
                await viewModel.getData()
            }
            .task {
                await viewModel.getData()
            }
        }
    }
}

#Preview {
    MarketsView()
}
