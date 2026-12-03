import SwiftUI

// One place that defines the app's colors, so every screen matches.
enum Brand {
    static let accent = Color(red: 0.55, green: 0.52, blue: 1.00)
    static let deepTop = Color(red: 0.16, green: 0.15, blue: 0.42)
    static let deepBottom = Color(red: 0.05, green: 0.05, blue: 0.13)
    static let card = Color.white.opacity(0.08)
    static let hairline = Color.white.opacity(0.12)
}

// The gradient and the two soft glows that sit behind every screen.
struct AppBackground: View {
    var body: some View {
        ZStack {
            LinearGradient(colors: [Brand.deepTop, Brand.deepBottom],
                           startPoint: .topLeading,
                           endPoint: .bottomTrailing)

            Circle()
                .fill(.indigo.opacity(0.45))
                .frame(width: 340)
                .blur(radius: 90)
                .offset(x: -130, y: -300)

            Circle()
                .fill(.green.opacity(0.22))
                .frame(width: 300)
                .blur(radius: 100)
                .offset(x: 150, y: 320)
        }
        .ignoresSafeArea()
    }
}

// A row that floats as a card on the gradient instead of sitting in a grey list.
struct CardRow: ViewModifier {
    func body(content: Content) -> some View {
        content
            .listRowBackground(
                RoundedRectangle(cornerRadius: 18)
                    .fill(Brand.card)
                    .padding(.vertical, 4)
            )
            .listRowSeparator(.hidden)
    }
}

extension View {
    func cardRow() -> some View {
        modifier(CardRow())
    }
}

#Preview {
    AppBackground()
}
