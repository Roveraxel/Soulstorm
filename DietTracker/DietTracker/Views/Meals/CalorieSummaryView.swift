import SwiftUI
import SwiftData
import Charts

struct CalorieSummaryView: View {
    let meals: [MealEntry]

    private var last7Days: [Date] {
        (0..<7).reversed().map { offset in
            Calendar.current.date(byAdding: .day, value: -offset, to: Calendar.current.startOfDay(for: .now))!
        }
    }

    private func caloriesFor(date: Date) -> Int {
        meals.filter { Calendar.current.isDate($0.date, inSameDayAs: date) }
            .reduce(0) { $0 + $1.calories }
    }

    private var target: Int {
        PhaseCalculator.shared.calorieMidpoint()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("7-Day Calorie Trend")
                .font(.headline)

            Chart {
                // Target line
                RuleMark(y: .value("Target", target))
                    .foregroundStyle(.blue.opacity(0.5))
                    .lineStyle(StrokeStyle(lineWidth: 1, dash: [5, 5]))
                    .annotation(position: .trailing, alignment: .leading) {
                        Text("Target")
                            .font(.caption2)
                            .foregroundStyle(.blue)
                    }

                ForEach(last7Days, id: \.self) { date in
                    let cal = caloriesFor(date: date)
                    BarMark(
                        x: .value("Day", date, unit: .day),
                        y: .value("Calories", cal)
                    )
                    .foregroundStyle(cal > target ? .red : .green)
                    .cornerRadius(4)
                }
            }
            .chartYAxisLabel("kcal")
            .frame(height: 180)
        }
        .padding()
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.08), radius: 8, y: 4)
    }
}
