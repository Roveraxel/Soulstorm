import SwiftUI

struct MilestoneTimelineView: View {
    let milestones: [WeightMilestone]
    let weightEntries: [WeightEntry]

    private var currentWeek: Int {
        PhaseCalculator.shared.weekNumber()
    }

    var body: some View {
        NavigationStack {
            List {
                ForEach(milestones) { milestone in
                    HStack(spacing: 16) {
                        // Timeline indicator
                        VStack(spacing: 0) {
                            Rectangle()
                                .fill(milestone.weekNumber <= currentWeek ? Color.green : Color.gray.opacity(0.3))
                                .frame(width: 2)
                            Circle()
                                .fill(milestone.weekNumber == currentWeek ? Color.green : (milestone.weekNumber < currentWeek ? Color.green.opacity(0.6) : Color.gray.opacity(0.3)))
                                .frame(width: 12, height: 12)
                                .overlay {
                                    if milestone.weekNumber == currentWeek {
                                        Circle()
                                            .stroke(Color.green, lineWidth: 2)
                                            .frame(width: 18, height: 18)
                                    }
                                }
                            Rectangle()
                                .fill(milestone.weekNumber < currentWeek ? Color.green : Color.gray.opacity(0.3))
                                .frame(width: 2)
                        }
                        .frame(height: 50)

                        // Content
                        VStack(alignment: .leading, spacing: 2) {
                            HStack {
                                Text("Week \(milestone.weekNumber)")
                                    .font(.subheadline)
                                    .fontWeight(milestone.weekNumber == currentWeek ? .bold : .regular)
                                if milestone.weekNumber == currentWeek {
                                    Text("NOW")
                                        .font(.caption2)
                                        .fontWeight(.bold)
                                        .foregroundStyle(.white)
                                        .padding(.horizontal, 6)
                                        .padding(.vertical, 2)
                                        .background(Color.green)
                                        .clipShape(Capsule())
                                }
                            }
                            Text(milestone.date.shortFormatted)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }

                        Spacer()

                        // Target weight
                        VStack(alignment: .trailing) {
                            Text(milestone.targetWeightKg.formattedWeight)
                                .font(.subheadline)
                                .fontWeight(.semibold)
                                .foregroundStyle(milestone.weekNumber == currentWeek ? .green : .primary)

                            // Show actual weight if available
                            if let actual = actualWeight(for: milestone) {
                                let diff = actual - milestone.targetWeightKg
                                Text(String(format: "%+.1f kg", diff))
                                    .font(.caption)
                                    .foregroundStyle(diff <= 0 ? .green : .red)
                            }
                        }
                    }
                }
            }
            .listStyle(.plain)
            .navigationTitle("32-Week Milestones")
        }
    }

    private func actualWeight(for milestone: WeightMilestone) -> Double? {
        let weekStart = milestone.date.startOfWeek
        let weekEnd = milestone.date.endOfWeek
        return weightEntries
            .filter { $0.date >= weekStart && $0.date <= weekEnd }
            .sorted(by: { $0.date > $1.date })
            .first?.weightKg
    }
}
