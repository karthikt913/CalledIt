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
    @State private var hasLoaded = false

    @State private var marketsViewModel = MarketsViewModel()

    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack {
            AppBackground()

            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    NavigationLink {
                        CoinPickerView(coins: marketsViewModel.coins, selectedID: assetID) { coin in
                            assetID = coin.id
                            assetSymbol = coin.symbol.uppercased()
                            assetName = coin.name
                            assetImage = coin.image
                        }
                    } label: {
                        HStack(spacing: 12) {
                            if assetImage.isEmpty {
                                Image(systemName: "bitcoinsign.circle")
                                    .font(.title)
                                    .foregroundStyle(.white.opacity(0.55))
                            } else {
                                AsyncImage(url: URL(string: assetImage)) { image in
                                    image
                                        .resizable()
                                        .scaledToFit()
                                } placeholder: {
                                    ProgressView()
                                }
                                .frame(width: 34, height: 34)
                            }

                            VStack(alignment: .leading, spacing: 2) {
                                Text("Asset")
                                    .font(.caption)
                                    .foregroundStyle(.white.opacity(0.55))
                                Text(assetName)
                                    .font(.title3)
                                    .fontWeight(.semibold)
                            }

                            Spacer()

                            Image(systemName: "chevron.right")
                                .font(.footnote)
                                .foregroundStyle(.white.opacity(0.4))
                        }
                        .padding(16)
                        .glassEffect(in: .rect(cornerRadius: 18))
                    }
                    .foregroundStyle(.white)

                    VStack(alignment: .leading, spacing: 10) {
                        Text("My call")
                            .font(.caption)
                            .foregroundStyle(.white.opacity(0.55))

                        Picker("Direction", selection: $isAbove) {
                            Text("Above").tag(true)
                            Text("Below").tag(false)
                        }
                        .pickerStyle(.segmented)

                        TextField("", text: $targetPriceText, prompt: Text("target price").foregroundStyle(.white.opacity(0.4)))
                            .textFieldStyle(.plain)
                            .font(.title2)
                            .keyboardType(.decimalPad)
                            .padding(.vertical, 14)
                            .padding(.horizontal, 16)
                            .background(.white.opacity(0.12), in: .rect(cornerRadius: 14))
                    }

                    VStack(alignment: .leading, spacing: 10) {
                        Text("Resolve by")
                            .font(.caption)
                            .foregroundStyle(.white.opacity(0.55))
                        DatePicker("", selection: $resolveBy, displayedComponents: .date)
                            .labelsHidden()
                    }

                    HStack {
                        Text("Called from")
                            .font(.caption)
                            .foregroundStyle(.white.opacity(0.55))
                        Spacer()
                        Picker("Spot", selection: $spot) {
                            ForEach(Spot.allCases, id: \.self) { spot in
                                Text(spot.rawValue).tag(spot)
                            }
                        }
                        .pickerStyle(.menu)
                        .tint(Brand.accent)
                    }

                    VStack(alignment: .leading, spacing: 10) {
                        Text("Notes")
                            .font(.caption)
                            .foregroundStyle(.white.opacity(0.55))
                        TextField("", text: $notes, prompt: Text("why do you think so?").foregroundStyle(.white.opacity(0.4)), axis: .vertical)
                            .textFieldStyle(.plain)
                            .lineLimit(3...6)
                            .padding(.vertical, 14)
                            .padding(.horizontal, 16)
                            .background(.white.opacity(0.12), in: .rect(cornerRadius: 14))
                    }
                }
                .padding(20)
            }
            .scrollContentBackground(.hidden)
        }
        .foregroundStyle(.white)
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
        .navigationTitle("Your call")
        .navigationBarTitleDisplayMode(.inline)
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
