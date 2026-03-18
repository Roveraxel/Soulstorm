import Foundation

extension Double {
    var formattedWeight: String {
        String(format: "%.1f kg", self)
    }

    var formattedCalories: String {
        String(format: "%.0f kcal", self)
    }

    var formattedGrams: String {
        String(format: "%.1fg", self)
    }

    var formattedPercent: String {
        String(format: "%.0f%%", self * 100)
    }
}

extension Int {
    var formattedCalories: String {
        "\(self) kcal"
    }

    var calorieRangeFormatted: String {
        "\(self) kcal"
    }
}

extension ClosedRange where Bound == Int {
    var formattedCalorieRange: String {
        "\(lowerBound)-\(upperBound) kcal"
    }
}
