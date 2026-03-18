import Foundation
import SwiftData

@Model
final class PantryItem {
    var id: UUID
    var ingredientName: String
    var category: IngredientCategory
    var quantityOnHand: Double
    var unit: MeasurementUnit
    var lastUpdated: Date
    var lowStockThreshold: Double

    init(
        ingredientName: String,
        category: IngredientCategory = .other,
        quantityOnHand: Double,
        unit: MeasurementUnit = .grams,
        lowStockThreshold: Double = 50
    ) {
        self.id = UUID()
        self.ingredientName = ingredientName
        self.category = category
        self.quantityOnHand = quantityOnHand
        self.unit = unit
        self.lastUpdated = .now
        self.lowStockThreshold = lowStockThreshold
    }

    var isLowStock: Bool {
        quantityOnHand <= lowStockThreshold
    }

    var isEmpty: Bool {
        quantityOnHand <= 0
    }
}
