import SwiftUI

struct ProgressBarView: View {
    let value: Double // 0.0 to 1.0
    let label: String
    let color: Color
    let height: CGFloat

    init(value: Double, label: String = "", color: Color = .blue, height: CGFloat = 8) {
        self.value = min(1.0, max(0, value))
        self.label = label
        self.color = color
        self.height = height
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            if !label.isEmpty {
                HStack {
                    Text(label)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Spacer()
                    Text("\(Int(value * 100))%")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: height / 2)
                        .fill(Color.gray.opacity(0.2))
                        .frame(height: height)

                    RoundedRectangle(cornerRadius: height / 2)
                        .fill(color)
                        .frame(width: geometry.size.width * value, height: height)
                        .animation(.easeInOut(duration: 0.3), value: value)
                }
            }
            .frame(height: height)
        }
    }
}

struct MacroBarView: View {
    let protein: Double
    let carbs: Double
    let fat: Double

    private var total: Double {
        protein + carbs + fat
    }

    var body: some View {
        VStack(spacing: 8) {
            HStack(spacing: 4) {
                MacroTag(label: "P", value: protein, color: .blue)
                MacroTag(label: "C", value: carbs, color: .orange)
                MacroTag(label: "F", value: fat, color: .red)
            }

            if total > 0 {
                GeometryReader { geometry in
                    HStack(spacing: 1) {
                        RoundedRectangle(cornerRadius: 2)
                            .fill(.blue)
                            .frame(width: geometry.size.width * (protein / total))
                        RoundedRectangle(cornerRadius: 2)
                            .fill(.orange)
                            .frame(width: geometry.size.width * (carbs / total))
                        RoundedRectangle(cornerRadius: 2)
                            .fill(.red)
                            .frame(width: geometry.size.width * (fat / total))
                    }
                }
                .frame(height: 6)
            }
        }
    }
}

struct MacroTag: View {
    let label: String
    let value: Double
    let color: Color

    var body: some View {
        HStack(spacing: 2) {
            Circle()
                .fill(color)
                .frame(width: 6, height: 6)
            Text("\(label): \(value, specifier: "%.0f")g")
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
    }
}
