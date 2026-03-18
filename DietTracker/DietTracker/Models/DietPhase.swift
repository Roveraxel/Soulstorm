import Foundation

enum DietPhaseType: Int, Codable, CaseIterable, Identifiable {
    case aggressive = 1   // Phase 1: 700-800 kcal deficit
    case maintenance = 2  // Phase 2: maintenance, let body breathe
    case moderate = 3     // Phase 3: ~400 kcal/day deficit

    var id: Int { rawValue }

    var name: String {
        switch self {
        case .aggressive: return "Aggressive Cut"
        case .maintenance: return "Maintenance"
        case .moderate: return "Moderate Cut"
        }
    }

    var shortName: String {
        switch self {
        case .aggressive: return "Phase 1"
        case .maintenance: return "Phase 2"
        case .moderate: return "Phase 3"
        }
    }

    var description: String {
        switch self {
        case .aggressive:
            return "3.5 weeks of discipline. 700-800 kcal deficit to hit 98kg by April 11."
        case .maintenance:
            return "Ease off into maintenance. Let the body breathe and recover."
        case .moderate:
            return "~400 kcal/day deficit. Sustainable alongside heavy marathon training."
        }
    }

    var dailyDeficitRange: ClosedRange<Int> {
        switch self {
        case .aggressive: return 700...800
        case .maintenance: return 0...0
        case .moderate: return 350...450
        }
    }

    var color: String {
        switch self {
        case .aggressive: return "red"
        case .maintenance: return "green"
        case .moderate: return "orange"
        }
    }
}

struct PhaseConfig: Codable, Identifiable {
    let id: UUID
    let phase: DietPhaseType
    let startDate: Date
    let endDate: Date
    let trainingDayCaloriesLow: Int
    let trainingDayCaloriesHigh: Int
    let restDayCaloriesLow: Int
    let restDayCaloriesHigh: Int
    let targetWeightKg: Double

    var durationDays: Int {
        Calendar.current.dateComponents([.day], from: startDate, to: endDate).day ?? 0
    }

    var durationWeeks: Double {
        Double(durationDays) / 7.0
    }
}

struct DietPlan: Codable {
    let startDate: Date
    let startWeightKg: Double
    let goalWeightKg: Double
    let totalWeeks: Int
    let phases: [PhaseConfig]

    var endDate: Date {
        Calendar.current.date(byAdding: .weekOfYear, value: totalWeeks, to: startDate) ?? startDate
    }
}
