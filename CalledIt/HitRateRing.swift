import SwiftUI

struct HitRateRing: View {
    let hitRate: Double
    let resolvedCount: Int

    var body: some View {
        ZStack {
            Circle()
                .stroke(.gray.opacity(0.2), lineWidth: 14)

            Circle()
                .trim(from: 0, to: hitRate)   // draws only part of the circle, 0 to 1
                .stroke(hitRate >= 0.5 ? Color.green : Color.orange,
                        style: StrokeStyle(lineWidth: 14, lineCap: .round))
                .rotationEffect(.degrees(-90))   // so it starts at the top, not the right
                .animation(.easeInOut, value: hitRate)

            VStack(spacing: 0) {
                Text(hitRate.formatted(.percent.precision(.fractionLength(0))))
                    .font(.system(size: 44))
                    .fontWeight(.black)
                Text("\(resolvedCount) resolved")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .frame(width: 150, height: 150)
        .padding(.vertical)
    }
}

#Preview {
    HitRateRing(hitRate: 0.67, resolvedCount: 3)
}
