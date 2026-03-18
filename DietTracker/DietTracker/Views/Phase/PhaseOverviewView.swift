import SwiftUI
import SwiftData

struct PhaseOverviewView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \WeightEntry.date, order: .descending) private var weightEntries: [WeightEntry]
    @Query(sort: \MealEntry.date, order: .descending) private var meals: [MealEntry]

    @State private var viewModel = PhaseTrackingViewModel()

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    phaseCard
                    calorieSection
                    weightSection
                    milestoneSection
                }
                .padding()
            }
            .navigationTitle("Dashboard")
            .sheet(isPresented: $viewModel.showWeightEntry) {
                WeightEntryView()
            }
        }
    }

    // MARK: - Phase Card
    private var phaseCard: some View {
        VStack(spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(viewModel.currentPhase.shortName)
                        .font(.caption)
                        .fontWeight(.semibold)
                        .foregroundStyle(.white)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(phaseColor)
                        .clipShape(Capsule())

                    Text(viewModel.currentPhase.name)
                        .font(.title2)
                        .fontWeight(.bold)
                }
                Spacer()
                VStack(alignment: .trailing) {
                    Text("Week \(viewModel.weekNumber)")
                        .font(.headline)
                    Text("of \(AppConstants.totalProgramWeeks)")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

            Text(viewModel.currentPhase.description)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity, alignment: .leading)

            ProgressBarView(
                value: viewModel.phaseInfo.progress,
                label: "\(viewModel.phaseInfo.daysRemaining) days remaining in phase",
                color: phaseColor
            )

            ProgressBarView(
                value: viewModel.overallProgress,
                label: "Overall program progress",
                color: .blue
            )
        }
        .padding()
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.08), radius: 8, y: 4)
    }

    // MARK: - Calorie Section
    private var calorieSection: some View {
        VStack(spacing: 12) {
            HStack {
                Text("Today's Calories")
                    .font(.headline)
                Spacer()
                Toggle("Training Day", isOn: $viewModel.isTrainingDay)
                    .labelsHidden()
                Text(viewModel.isTrainingDay ? "Training" : "Rest")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            CalorieRingView(
                consumed: viewModel.caloriesConsumed(meals: meals),
                target: viewModel.calorieMidpoint
            )
            .frame(width: 180, height: 180)
            .frame(maxWidth: .infinity)

            HStack {
                VStack {
                    Text("Target Range")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text(viewModel.calorieTarget.formattedCalorieRange)
                        .font(.subheadline)
                        .fontWeight(.semibold)
                }
                Spacer()
                VStack {
                    Text("Deficit")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text(viewModel.currentPhase.dailyDeficitRange.formattedCalorieRange)
                        .font(.subheadline)
                        .fontWeight(.semibold)
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.08), radius: 8, y: 4)
    }

    // MARK: - Weight Section
    private var weightSection: some View {
        VStack(spacing: 12) {
            HStack {
                Text("Weight Progress")
                    .font(.headline)
                Spacer()
                Button {
                    viewModel.showWeightEntry = true
                } label: {
                    Label("Log Weight", systemImage: "plus.circle.fill")
                        .font(.subheadline)
                }
            }

            if let latest = viewModel.latestWeight(entries: weightEntries) {
                HStack {
                    VStack(alignment: .leading) {
                        Text("Current")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        Text(latest.formattedWeight)
                            .font(.title3)
                            .fontWeight(.bold)
                    }
                    Spacer()
                    VStack(alignment: .center) {
                        Text("Target")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        Text(viewModel.currentTargetWeight.formattedWeight)
                            .font(.title3)
                            .fontWeight(.bold)
                            .foregroundStyle(.blue)
                    }
                    Spacer()
                    VStack(alignment: .trailing) {
                        Text("Trend")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        Text(viewModel.weightTrend(entries: weightEntries))
                            .font(.caption)
                            .fontWeight(.medium)
                    }
                }
            }

            WeightChartView(
                weightEntries: weightEntries,
                milestones: viewModel.milestones
            )
        }
        .padding()
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.08), radius: 8, y: 4)
    }

    // MARK: - Milestone Section
    private var milestoneSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Upcoming Milestones")
                .font(.headline)

            let upcoming = viewModel.milestones.filter { $0.date >= Date.now }.prefix(5)
            ForEach(Array(upcoming)) { milestone in
                HStack {
                    Image(systemName: "flag.fill")
                        .foregroundStyle(.orange)
                    VStack(alignment: .leading) {
                        Text("Week \(milestone.weekNumber)")
                            .font(.subheadline)
                            .fontWeight(.medium)
                        Text(milestone.date.shortFormatted)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                    Text(milestone.targetWeightKg.formattedWeight)
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundStyle(.blue)
                }
                .padding(.vertical, 4)
                if milestone.id != upcoming.last?.id {
                    Divider()
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.08), radius: 8, y: 4)
    }

    private var phaseColor: Color {
        switch viewModel.currentPhase {
        case .aggressive: return .red
        case .maintenance: return .green
        case .moderate: return .orange
        }
    }
}
