import Foundation
import SwiftData

@Model
final class MealEntry {
    var id: UUID
    var date: Date
    var name: String
    var mealType: MealType
    var calories: Int
    var protein: Double
    var carbs: Double
    var fat: Double
    var recipeName: String?
    var servings: Double

    init(
        date: Date = .now,
        name: String,
        mealType: MealType = .lunch,
        calories: Int,
        protein: Double = 0,
        carbs: Double = 0,
        fat: Double = 0,
        recipeName: String? = nil,
        servings: Double = 1.0
    ) {
        self.id = UUID()
        self.date = Calendar.current.startOfDay(for: date)
        self.name = name
        self.mealType = mealType
        self.calories = calories
        self.protein = protein
        self.carbs = carbs
        self.fat = fat
        self.recipeName = recipeName
        self.servings = servings
    }
}
