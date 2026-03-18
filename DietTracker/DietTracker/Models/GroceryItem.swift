import Foundation
import SwiftData

@Model
final class GroceryItem {
    var id: UUID
    var ingredientName: String
    var category: IngredientCategory
    var quantity: Double
    var unit: MeasurementUnit
    var isPurchased: Bool
    var listDate: Date

    init(
        ingredientName: String,
        category: IngredientCategory = .other,
        quantity: Double,
        unit: MeasurementUnit = .grams,
        isPurchased: Bool = false
    ) {
        self.id = UUID()
        self.ingredientName = ingredientName
        self.category = category
        self.quantity = quantity
        self.unit = unit
        self.isPurchased = isPurchased
        self.listDate = .now
    }
}
