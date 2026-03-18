import Foundation
import SwiftData

enum IngredientCategory: String, Codable, CaseIterable, Identifiable {
    case protein = "Protein"
    case dairy = "Dairy"
    case produce = "Produce"
    case grain = "Grains"
    case spice = "Spices"
    case oil = "Oils & Fats"
    case other = "Other"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .protein: return "🥩"
        case .dairy: return "🥛"
        case .produce: return "🥬"
        case .grain: return "🌾"
        case .spice: return "🧂"
        case .oil: return "🫒"
        case .other: return "📦"
        }
    }
}

enum MeasurementUnit: String, Codable, CaseIterable, Identifiable {
    case grams = "g"
    case kilograms = "kg"
    case milliliters = "ml"
    case liters = "L"
    case pieces = "pcs"
    case tablespoons = "tbsp"
    case teaspoons = "tsp"
    case cups = "cups"

    var id: String { rawValue }
}

@Model
final class Ingredient {
    var id: UUID
    var name: String
    var category: IngredientCategory
    var defaultUnit: MeasurementUnit
    var caloriesPer100g: Double

    init(name: String, category: IngredientCategory, defaultUnit: MeasurementUnit = .grams, caloriesPer100g: Double) {
        self.id = UUID()
        self.name = name
        self.category = category
        self.defaultUnit = defaultUnit
        self.caloriesPer100g = caloriesPer100g
    }
}
