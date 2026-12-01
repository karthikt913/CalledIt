import SwiftUI
import SwiftData

struct DetailView: View {
    let call: Call

    @State private var asset = Asset.bitcoin
    @State private var isAbove = true
    @State private var targetPriceText = ""
    @State private var resolveBy = Date()
    @State private var notes = ""

    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(alignment: .leading) {
            Text("Asset:")
                .bold()
            Picker("Asset", selection: $asset) {
                ForEach(Asset.allCases, id: \.self) { asset in
                    Text(asset.rawValue).tag(asset)
                }
            }
            .pickerStyle(.segmented)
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

            Text("Notes:")
                .bold()
            TextField("why do you think so?", text: $notes, axis: .vertical)
                .textFieldStyle(.roundedBorder)

            Spacer()
        }
        .font(.title2)
        .padding(.horizontal)
        .onAppear {
            asset = call.asset
            isAbove = call.isAbove
            if call.targetPrice > 0 {
                targetPriceText = "\(call.targetPrice)"
            }
            resolveBy = call.resolveBy
            notes = call.notes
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
        call.asset = asset
        call.isAbove = isAbove
        call.targetPrice = targetPrice
        call.resolveBy = resolveBy
        call.notes = notes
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
        DetailView(call: Call(asset: .bitcoin, isAbove: true, targetPrice: 95000, notes: "ETF flows still look strong."))
            .modelContainer(for: Call.self, inMemory: true)
    }
}
