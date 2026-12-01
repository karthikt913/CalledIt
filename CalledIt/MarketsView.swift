import SwiftUI

struct MarketsView: View {
    @State private var viewModel = MarketsViewModel()

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 160))], spacing: 16) {
                    ForEach(viewModel.coins) { coin in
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
                        .background(.thinMaterial)
                        .clipShape(.rect(cornerRadius: 16))
                    }
                }
                .padding()
            }
            .navigationTitle("Markets")
            .overlay {
                if viewModel.isLoading && viewModel.coins.isEmpty {
                    ProgressView()
                        .controlSize(.extraLarge)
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
