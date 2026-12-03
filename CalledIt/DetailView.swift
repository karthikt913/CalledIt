import SwiftUI
import SwiftData

struct DetailView: View {
    let call: Call

    @State private var assetID = "bitcoin"
    @State private var assetSymbol = "BTC"
    @State private var assetName = "Bitcoin"
    @State private var assetImage = ""
    @State private var isAbove = true
    @State private var targetPriceText = ""
    @State private var resolveBy = Date()
    @State private var notes = ""
    @State private var spot = Spot.fulton

    @State private var marketsViewModel = MarketsViewModel()
    @State private var hasLoaded = false

    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(alignment: .leading) {
            NavigationLink {
                CoinPickerView(coins: marketsViewModel.coins, selectedID: assetID) { coin in
                    assetID = coin.id
                    assetSymbol = coin.symbol.uppercased()
                    assetName = coin.name
                    assetImage = coin.image
                }
            } label: {
                HStack {
                    Text("Asset:")
                        .bold()
                    Spacer()
                    if !assetImage.isEmpty {
                        AsyncImage(url: URL(string: assetImage)) { image in
                            image
                                .resizable()
                                .scaledToFit()
                        } placeholder: {
                            ProgressView()
                        }
                        .frame(width: 26, height: 26)
                    }
                    Text(assetName)
                        .foregroundStyle(.secondary)
                    Image(systemName: "chevron.right")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .foregroundStyle(.primary)
            .padding(.bottom)

            Text("My call:")
                .bold()
            Picker("Direction", selection: $isAbove) {
                Text("Above").tag(true)
                Text("Below").tag(false)
            }
            .pickerStyle(.segmented)

            TextField("target price", text: $targetPriceText)
                .textFieldStyle(.roundedBorder)
                .keyboardType(.decimalPad)
                .padding(.bottom)

            Text("Resolve by:")
                .bold()
            DatePicker("", selection: $resolveBy, displayedComponents: .date)
                .labelsHidden()
                .padding(.bottom)

            HStack {
                Text("Called from:")
                    .bold()
                Spacer()
                Picker("Spot", selection: $spot) {
                    ForEach(Spot.allCases, id: \.self) { spot in
                        Text(spot.rawValue).tag(spot)
                    }
                }
                .pickerStyle(.menu)
            }
            .padding(.bottom)

            Text("Notes:")
                .bold()
            TextField("why do you think so?", text: $notes, axis: .vertical)
                .textFieldStyle(.roundedBorder)

            Spacer()
        }
        .font(.title2)
        .padding(.horizontal)
        .onAppear {
            // onAppear fires again every time we come back from the coin picker,
            // so load from the call only the first time or we wipe the edits.
            guard !hasLoaded else { return }
            hasLoaded = true
            assetID = call.assetID
            assetSymbol = call.assetSymbol
            assetName = call.assetName
            assetImage = call.assetImage
            isAbove = call.isAbove
            if call.targetPrice > 0 {
                targetPriceText = "\(call.targetPrice)"
            }
            resolveBy = call.resolveBy
            notes = call.notes
            spot = call.spot
        }
        .task {
            // Only fetch once. This also re-runs when the picker pops back.
            if marketsViewModel.coins.isEmpty {
                await marketsViewModel.getData()
            }
        }
        .navigationBarBackButtonHidden()
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button(role: .cancel) {
                    dismiss()
                }
            }
            ToolbarItem(placement: .confirmationAction) {
                Button(role: .confirm) {
                    saveData()
                }
                .disabled(Double(targetPriceText) == nil)
            }
        }
    }

    func saveData() {
        guard let targetPrice = Double(targetPriceText) else {
            print("😡 ERROR: Could not read \(targetPriceText) as a number.")
            return
        }
        call.assetID = assetID
        call.assetSymbol = assetSymbol
        call.assetName = assetName
        call.assetImage = assetImage
        call.isAbove = isAbove
        call.targetPrice = targetPrice
        call.resolveBy = resolveBy
        call.notes = notes
        call.spot = spot
        modelContext.insert(call)
        do {
            try modelContext.save()
            dismiss()
        } catch {
            print("😡 ERROR: Could not save \(call.claimText). \(error.localizedDescription)")
        }
    }
}

#Preview {
    NavigationStack {
        DetailView(call: Call(assetID: "bitcoin", assetSymbol: "BTC", assetName: "Bitcoin", isAbove: true, targetPrice: 95000, notes: "ETF flows still look strong."))
            .modelContainer(for: Call.self, inMemory: true)
    }
}
