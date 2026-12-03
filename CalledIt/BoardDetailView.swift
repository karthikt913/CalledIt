import SwiftUI
import FirebaseFirestore

struct BoardDetailView: View {
    @State var sharedCall: SharedCall
    @State private var targetPriceText = ""
    @State private var marketsViewModel = MarketsViewModel()

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(alignment: .leading) {
            NavigationLink {
                CoinPickerView(coins: marketsViewModel.coins, selectedID: sharedCall.assetID) { coin in
                    sharedCall.assetID = coin.id
                    sharedCall.assetSymbol = coin.symbol.uppercased()
                    sharedCall.assetName = coin.name
                    sharedCall.assetImage = coin.image
                }
            } label: {
                HStack {
                    Text("Asset:")
                        .bold()
                    Spacer()
                    if !sharedCall.assetImage.isEmpty {
                        AsyncImage(url: URL(string: sharedCall.assetImage)) { image in
                            image
                                .resizable()
                                .scaledToFit()
                        } placeholder: {
                            ProgressView()
                        }
                        .frame(width: 26, height: 26)
                    }
                    Text(sharedCall.assetName)
                        .foregroundStyle(.secondary)
                    Image(systemName: "chevron.right")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .foregroundStyle(.primary)
            .padding(.bottom)

            Text("The call:")
                .bold()
            Picker("Direction", selection: $sharedCall.isAbove) {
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
            DatePicker("", selection: $sharedCall.resolveBy, displayedComponents: .date)
                .labelsHidden()
                .padding(.bottom)

            HStack {
                Text("Called from:")
                    .bold()
                Spacer()
                Picker("Spot", selection: $sharedCall.spot) {
                    ForEach(Spot.allCases, id: \.self) { spot in
                        Text(spot.rawValue).tag(spot)
                    }
                }
                .pickerStyle(.menu)
            }

            Spacer()
        }
        .font(.title2)
        .padding(.horizontal)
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
