import SwiftUI
import FirebaseFirestore

struct BoardDetailView: View {
    @State var sharedCall: SharedCall
    @State private var targetPriceText = ""

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(alignment: .leading) {
            Text("Asset:")
                .bold()
            Picker("Asset", selection: $sharedCall.asset) {
                ForEach(Asset.allCases, id: \.self) { asset in
                    Text(asset.rawValue).tag(asset)
                }
            }
            .pickerStyle(.segmented)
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
