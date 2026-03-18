import SwiftUI
import Charts

struct WeightChartView: View {
    let weightEntries: [WeightEntry]
    let milestones: [WeightMilestone]

    var body: some View {
        if weightEntries.isEmpty && milestones.isEmpty {
            ContentUnavailableView(
                "No Weight Data",
                systemImage: "chart.line.downtrend.xyaxis",
                description: Text("Log your weight to see progress here")
            )
        } else {
            Chart {
                // Milestone target line
                ForEach(milestones.prefix(33)) { milestone in
                    LineMark(
                        x: .value("Date", milestone.date),
                        y: .value("Weight", milestone.targetWeightKg)
                    )
                    .foregroundStyle(.blue.opacity(0.4))
                    .lineStyle(StrokeStyle(lineWidth: 2, dash: [5, 5]))
                    .interpolationMethod(.catmullRom)
                }

                // Actual weight entries
                ForEach(weightEntries.sorted(by: { $0.date < $1.date }), id: \.id) { entry in
                    LineMark(
                        x: .value("Date", entry.date),
                        y: .value("Weight", entry.weightKg)
                    )
                    .foregroundStyle(.green)
                    .lineStyle(StrokeStyle(lineWidth: 3))
                    .interpolationMethod(.catmullRom)

                    PointMark(
                        x: .value("Date", entry.date),
                        y: .value("Weight", entry.weightKg)
                    )
                    .foregroundStyle(.green)
                    .symbolSize(40)
                }
            }
            .chartYAxisLabel("kg")
            .chartLegend(position: .bottom) {
                HStack(spacing: 16) {
                    HStack(spacing: 4) {
                        Circle().fill(.green).frame(width: 8, height: 8)
                        Text("Actual").font(.caption)
                    }
                    HStack(spacing: 4) {
                        Rectangle()
                            .fill(.blue.opacity(0.4))
                            .frame(width: 16, height: 2)
                        Text("Target").font(.caption)
                    }
                }
            }
            .frame(height: 250)
        }
    }
}
