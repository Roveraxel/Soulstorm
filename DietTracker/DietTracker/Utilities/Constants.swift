import Foundation

enum AppConstants {
    // MARK: - Diet Plan Parameters

    /// Program start date: March 18, 2026
    static let programStartDate: Date = {
        var components = DateComponents()
        components.year = 2026
        components.month = 3
        components.day = 18
        return Calendar.current.date(from: components)!
    }()

    /// Starting weight in kg
    static let startWeightKg: Double = 102.0

    /// Ultimate goal weight in kg
    static let goalWeightKg: Double = 88.0

    /// Total program duration in weeks
    static let totalProgramWeeks: Int = 32

    // MARK: - Phase 1: Aggressive Cut
    /// Phase 1 duration: 3.5 weeks (24.5 days) to hit 98kg by April 11
    static let phase1DurationDays: Int = 25
    static let phase1TargetWeightKg: Double = 98.0
    static let phase1DeficitLow: Int = 700
    static let phase1DeficitHigh: Int = 800
    static let phase1TrainingCaloriesLow: Int = 2200
    static let phase1TrainingCaloriesHigh: Int = 2400
    static let phase1RestCaloriesLow: Int = 1800
    static let phase1RestCaloriesHigh: Int = 2000

    // MARK: - Phase 2: Maintenance
    /// Phase 2 duration: ~4 weeks maintenance
    static let phase2DurationWeeks: Int = 4
    static let phase2TrainingCaloriesLow: Int = 2800
    static let phase2TrainingCaloriesHigh: Int = 3000
    static let phase2RestCaloriesLow: Int = 2400
    static let phase2RestCaloriesHigh: Int = 2600

    // MARK: - Phase 3: Moderate Cut
    /// Phase 3: ~400 kcal/day deficit, sustainable with marathon training
    static let phase3DeficitLow: Int = 350
    static let phase3DeficitHigh: Int = 450
    static let phase3TrainingCaloriesLow: Int = 2500
    static let phase3TrainingCaloriesHigh: Int = 2700
    static let phase3RestCaloriesLow: Int = 2100
    static let phase3RestCaloriesHigh: Int = 2300

    // MARK: - UI
    static let calorieWarningThreshold: Double = 0.9  // 90% of target
    static let weightEntryReminderHour: Int = 8       // 8 AM reminder

    // MARK: - Macros Default Split (percentage)
    static let defaultProteinPercent: Double = 0.30
    static let defaultCarbsPercent: Double = 0.40
    static let defaultFatPercent: Double = 0.30
}
