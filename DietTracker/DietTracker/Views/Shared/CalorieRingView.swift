import SwiftUI

struct CalorieRingView: View {
    let consumed: Int
    let target: Int
    let lineWidth: CGFloat

    init(consumed: Int, target: Int, lineWidth: CGFloat = 20) {
        self.consumed = consumed
        self.target = target
        self.lineWidth = lineWidth
    }

    private var progress: Double {
        guard target > 0 else { return 0 }
        return min(1.0, Double(consumed) / Double(target))
    }

    private var ringColor: Color {
        if progress >= 1.0 {
            return .red
        } else if progress >= 0.9 {
            return .orange
        } else {
            return .green
        }
    }

    private var remaining: Int {
        max(0, target - consumed)
    }

    var body: some View {
        ZStack {
            // Background ring
            Circle()
                .stroke(Color.gray.opacity(0.2), lineWidth: lineWidth)

            // Progress ring
            Circle()
                .trim(from: 0, to: progress)
                .stroke(
                    ringColor,
                    style: StrokeStyle(lineWidth: lineWidth, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
                .animation(.easeInOut(duration: 0.5), value: progress)

            // Center text
            VStack(spacing: 4) {
                Text("\(consumed)")
                    .font(.system(size: 32, weight: .bold, design: .rounded))
                    .foregroundStyle(ringColor)

                Text("of \(target) kcal")
                    .font(.caption)
                    .foregroundStyle(.secondary)

                if remaining > 0 {
                    Text("\(remaining) left")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                } else {
                    Text("Over limit!")
                        .font(.caption2)
                        .foregroundStyle(.red)
                        .bold()
                }
            }
        }
    }
}

#Preview {
    CalorieRingView(consumed: 1400, target: 2200)
        .frame(width: 200, height: 200)
        .padding()
}
