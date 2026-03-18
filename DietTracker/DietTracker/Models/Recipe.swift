import Foundation
import SwiftData

enum MealType: String, Codable, CaseIterable, Identifiable {
    case breakfast = "Breakfast"
    case lunch = "Lunch"
    case dinner = "Dinner"
    case snack = "Snack"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .breakfast: return "sunrise"
        case .lunch: return "sun.max"
        case .dinner: return "moon.stars"
        case .snack: return "leaf"
        }
    }
}

@Model
final class Recipe {
    var id: UUID
    var name: String
    var mealType: MealType
    var servings: Int
    var caloriesPerServing: Int
    var proteinPerServing: Double
    var carbsPerServing: Double
    var fatPerServing: Double
    var instructions: String
    var prepTimeMinutes: Int
    var cookTimeMinutes: Int
    var isFavorite: Bool

    @Relationship(deleteRule: .cascade)
    var ingredients: [RecipeIngredient]

    init(
        name: String,
        mealType: MealType,
        servings: Int,
        caloriesPerServing: Int,
        proteinPerServing: Double,
        carbsPerServing: Double,
        fatPerServing: Double,
        instructions: String,
        prepTimeMinutes: Int = 10,
        cookTimeMinutes: Int = 20,
        isFavorite: Bool = false,
        ingredients: [RecipeIngredient] = []
    ) {
        self.id = UUID()
        self.name = name
        self.mealType = mealType
        self.servings = servings
        self.caloriesPerServing = caloriesPerServing
        self.proteinPerServing = proteinPerServing
        self.carbsPerServing = carbsPerServing
        self.fatPerServing = fatPerServing
        self.instructions = instructions
        self.prepTimeMinutes = prepTimeMinutes
        self.cookTimeMinutes = cookTimeMinutes
        self.isFavorite = isFavorite
        self.ingredients = ingredients
    }

    var totalCalories: Int { caloriesPerServing * servings }
    var totalTimeMinutes: Int { prepTimeMinutes + cookTimeMinutes }
}
