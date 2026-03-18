import Foundation
import SwiftData

@Model
final class RecipeIngredient {
    var id: UUID
    var ingredientName: String
    var ingredientCategory: IngredientCategory
    var quantity: Double
    var unit: MeasurementUnit
    var caloriesPer100g: Double

    @Relationship(inverse: \Recipe.ingredients)
    var recipe: Recipe?

    init(ingredientName: String, ingredientCategory: IngredientCategory = .other, quantity: Double, unit: MeasurementUnit = .grams, caloriesPer100g: Double = 0) {
        self.id = UUID()
        self.ingredientName = ingredientName
        self.ingredientCategory = ingredientCategory
        self.quantity = quantity
        self.unit = unit
        self.caloriesPer100g = caloriesPer100g
    }
}
