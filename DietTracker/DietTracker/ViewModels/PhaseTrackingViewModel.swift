import Foundation
import SwiftData
import SwiftUI

@Observable
final class PhaseTrackingViewModel {
    private let calculator = PhaseCalculator.shared

    var isTrainingDay: Bool = false
    var showWeightEntry: Bool = false

    var currentPhase: DietPhaseType {
        calculator.currentPhase()
    }

    var phaseInfo: PhaseInfo {
        calculator.phaseInfo()
    }

    var calorieTarget: ClosedRange<Int> {
        calculator.calorieTarget(isTrainingDay: isTrainingDay)
    }

    var calorieMidpoint: Int {
        calculator.calorieMidpoint(isTrainingDay: isTrainingDay)
    }

    var overallProgress: Double {
        calculator.overallProgress()
    }

    var weekNumber: Int {
        calculator.weekNumber()
    }

    var milestones: [WeightMilestone] {
        calculator.milestones()
    }

    var currentTargetWeight: Double {
        calculator.targetWeight(at: .now)
    }

    var phase1End: Date { calculator.phase1EndDate() }
    var phase2End: Date { calculator.phase2EndDate() }
    var programEnd: Date { calculator.programEndDate() }

    func caloriesConsumed(meals: [MealEntry]) -> Int {
        let today = Calendar.current.startOfDay(for: .now)
        return meals
            .filter { Calendar.current.isDate($0.date, inSameDayAs: today) }
            .reduce(0) { $0 + $1.calories }
    }

    func calorieProgress(consumed: Int) -> Double {
        guard calorieMidpoint > 0 else { return 0 }
        return min(1.0, Double(consumed) / Double(calorieMidpoint))
    }

    func latestWeight(entries: [WeightEntry]) -> Double? {
        entries.sorted(by: { $0.date > $1.date }).first?.weightKg
    }

    func weightTrend(entries: [WeightEntry]) -> String {
        let sorted = entries.sorted(by: { $0.date < $1.date })
        guard sorted.count >= 2 else { return "Not enough data" }
        let last = sorted.last!.weightKg
        let prev = sorted[sorted.count - 2].weightKg
        let diff = last - prev
        if diff < -0.1 {
            return String(format: "%.1f kg (trending down)", diff)
        } else if diff > 0.1 {
            return String(format: "+%.1f kg (trending up)", diff)
        } else {
            return "Stable"
        }
    }
}
