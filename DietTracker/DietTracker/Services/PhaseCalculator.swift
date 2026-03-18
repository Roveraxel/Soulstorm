import Foundation

struct PhaseInfo {
    let type: DietPhaseType
    let dayInPhase: Int
    let totalDaysInPhase: Int
    let daysRemaining: Int
    let progress: Double // 0.0 to 1.0
}

struct CalorieTarget {
    let trainingDay: ClosedRange<Int>
    let restDay: ClosedRange<Int>

    func range(isTrainingDay: Bool) -> ClosedRange<Int> {
        isTrainingDay ? trainingDay : restDay
    }

    func midpoint(isTrainingDay: Bool) -> Int {
        let r = range(isTrainingDay: isTrainingDay)
        return (r.lowerBound + r.upperBound) / 2
    }
}

struct WeightMilestone: Identifiable {
    let id = UUID()
    let weekNumber: Int
    let targetWeightKg: Double
    let date: Date
}

final class PhaseCalculator {
    static let shared = PhaseCalculator()

    private let startDate: Date
    private let startWeight: Double
    private let goalWeight: Double
    private let totalWeeks: Int

    // Phase boundaries
    private let phase1End: Date
    private let phase2End: Date
    private let programEnd: Date

    init(
        startDate: Date = AppConstants.programStartDate,
        startWeight: Double = AppConstants.startWeightKg,
        goalWeight: Double = AppConstants.goalWeightKg,
        totalWeeks: Int = AppConstants.totalProgramWeeks
    ) {
        self.startDate = startDate
        self.startWeight = startWeight
        self.goalWeight = goalWeight
        self.totalWeeks = totalWeeks

        self.phase1End = startDate.adding(days: AppConstants.phase1DurationDays)
        self.phase2End = phase1End.adding(weeks: AppConstants.phase2DurationWeeks)
        self.programEnd = startDate.adding(weeks: totalWeeks)
    }

    // MARK: - Phase Detection

    func currentPhase(for date: Date = .now) -> DietPhaseType {
        let day = Calendar.current.startOfDay(for: date)

        if day < phase1End {
            return .aggressive
        } else if day < phase2End {
            return .maintenance
        } else {
            return .moderate
        }
    }

    func phaseInfo(for date: Date = .now) -> PhaseInfo {
        let day = Calendar.current.startOfDay(for: date)
        let phase = currentPhase(for: day)

        let phaseStart: Date
        let phaseEnd: Date

        switch phase {
        case .aggressive:
            phaseStart = startDate
            phaseEnd = phase1End
        case .maintenance:
            phaseStart = phase1End
            phaseEnd = phase2End
        case .moderate:
            phaseStart = phase2End
            phaseEnd = programEnd
        }

        let totalDays = max(1, Calendar.current.dateComponents([.day], from: phaseStart, to: phaseEnd).day ?? 1)
        let dayIn = max(0, Calendar.current.dateComponents([.day], from: phaseStart, to: day).day ?? 0)
        let remaining = max(0, totalDays - dayIn)
        let progress = min(1.0, Double(dayIn) / Double(totalDays))

        return PhaseInfo(
            type: phase,
            dayInPhase: dayIn + 1,
            totalDaysInPhase: totalDays,
            daysRemaining: remaining,
            progress: progress
        )
    }

    // MARK: - Calorie Targets

    func calorieTarget(for phase: DietPhaseType) -> CalorieTarget {
        switch phase {
        case .aggressive:
            return CalorieTarget(
                trainingDay: AppConstants.phase1TrainingCaloriesLow...AppConstants.phase1TrainingCaloriesHigh,
                restDay: AppConstants.phase1RestCaloriesLow...AppConstants.phase1RestCaloriesHigh
            )
        case .maintenance:
            return CalorieTarget(
                trainingDay: AppConstants.phase2TrainingCaloriesLow...AppConstants.phase2TrainingCaloriesHigh,
                restDay: AppConstants.phase2RestCaloriesLow...AppConstants.phase2RestCaloriesHigh
            )
        case .moderate:
            return CalorieTarget(
                trainingDay: AppConstants.phase3TrainingCaloriesLow...AppConstants.phase3TrainingCaloriesHigh,
                restDay: AppConstants.phase3RestCaloriesLow...AppConstants.phase3RestCaloriesHigh
            )
        }
    }

    func calorieTarget(for date: Date = .now, isTrainingDay: Bool = false) -> ClosedRange<Int> {
        let phase = currentPhase(for: date)
        let target = calorieTarget(for: phase)
        return target.range(isTrainingDay: isTrainingDay)
    }

    func calorieMidpoint(for date: Date = .now, isTrainingDay: Bool = false) -> Int {
        let range = calorieTarget(for: date, isTrainingDay: isTrainingDay)
        return (range.lowerBound + range.upperBound) / 2
    }

    // MARK: - Weight Milestones

    func milestones() -> [WeightMilestone] {
        let totalLoss = startWeight - goalWeight
        let lossPerWeek = totalLoss / Double(totalWeeks)

        return (0...totalWeeks).map { week in
            WeightMilestone(
                weekNumber: week,
                targetWeightKg: startWeight - (lossPerWeek * Double(week)),
                date: startDate.adding(weeks: week)
            )
        }
    }

    func targetWeight(at date: Date) -> Double {
        let totalLoss = startWeight - goalWeight
        let totalDays = Double(totalWeeks) * 7.0
        let daysSinceStart = Double(max(0, Calendar.current.dateComponents([.day], from: startDate, to: date).day ?? 0))
        let progress = min(1.0, daysSinceStart / totalDays)
        return startWeight - (totalLoss * progress)
    }

    // MARK: - Program Progress

    func overallProgress(for date: Date = .now) -> Double {
        let totalDays = Double(totalWeeks) * 7.0
        let daysSinceStart = Double(max(0, Calendar.current.dateComponents([.day], from: startDate, to: date).day ?? 0))
        return min(1.0, daysSinceStart / totalDays)
    }

    func weekNumber(for date: Date = .now) -> Int {
        let days = Calendar.current.dateComponents([.day], from: startDate, to: date).day ?? 0
        return max(0, days / 7) + 1
    }

    func phase1EndDate() -> Date { phase1End }
    func phase2EndDate() -> Date { phase2End }
    func programEndDate() -> Date { programEnd }
}
