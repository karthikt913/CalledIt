import SwiftUI
import FirebaseFirestore

struct BoardDetailView: View {
    @State var sharedCall: SharedCall
    @State private var targetPriceText = ""
    @State private var marketsViewModel = MarketsViewModel()

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack {
            AppBackground()

            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    NavigationLink {
                        CoinPickerView(coins: marketsViewModel.coins, selectedID: sharedCall.assetID) { coin in
                            sharedCall.assetID = coin.id
                            sharedCall.assetSymbol = coin.symbol.uppercased()
                            sharedCall.assetName = coin.name
                            sharedCall.assetImage = coin.image
                        }
                    } label: {
                        HStack(spacing: 12) {
                            if sharedCall.assetImage.isEmpty {
                                Image(systemName: "bitcoinsign.circle")
                                    .font(.title)
                                    .foregroundStyle(.white.opacity(0.55))
                            } else {
                                AsyncImage(url: URL(string: sharedCall.assetImage)) { image in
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
                                Text(sharedCall.assetName)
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
                        Text("The call")
                            .font(.caption)
                            .foregroundStyle(.white.opacity(0.55))

                        Picker("Direction", selection: $sharedCall.isAbove) {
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
                        DatePicker("", selection: $sharedCall.resolveBy, displayedComponents: .date)
                            .labelsHidden()
                    }

                    HStack {
                        Text("Called from")
                            .font(.caption)
                            .foregroundStyle(.white.opacity(0.55))
                        Spacer()
                        Picker("Spot", selection: $sharedCall.spot) {
                            ForEach(Spot.allCases, id: \.self) { spot in
                                Text(spot.rawValue).tag(spot)
                            }
                        }
                        .pickerStyle(.menu)
                        .tint(Brand.accent)
                    }
                }
                .padding(20)
            }
            .scrollContentBackground(.hidden)
        }
        .foregroundStyle(.white)
        .onAppear {
            if sharedCall.targetPrice > 0 {
                targetPriceText = "\(sharedCall.targetPrice)"
            }
        }
        .task {
            if marketsViewModel.coins.isEmpty {
                await marketsViewModel.getData()
            }
        }
        .navigationTitle("Public call")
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
        sharedCall.targetPrice = targetPrice
        Task {
            do {
                let calls = Firestore.firestore().collection("calls")
                var document = calls.document()
                if let id = sharedCall.id {
                    document = calls.document(id)
                }
                let data = try Firestore.Encoder().encode(sharedCall)
                try await document.setData(data)
                dismiss()
            } catch {
                print("😡 ERROR: Could not save \(sharedCall.claimText). \(error.localizedDescription)")
            }
        }
    }
}

#Preview {
    NavigationStack {
        BoardDetailView(sharedCall: SharedCall(email: "test@test.com"))
    }
}
