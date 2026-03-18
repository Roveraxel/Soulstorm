import Foundation
import SwiftData

struct GroceryNeed: Identifiable {
    let id = UUID()
    let ingredientName: String
    let category: IngredientCategory
    let totalNeeded: Double
    let onHand: Double
    let toBuy: Double
    let unit: MeasurementUnit
}

final class GroceryGenerator {
    /// Generates a grocery list from selected recipes, subtracting what's in the pantry
    static func generate(
        from recipes: [(recipe: Recipe, servingMultiplier: Double)],
        pantryItems: [PantryItem]
    ) -> [GroceryNeed] {
        // Aggregate all ingredients across recipes
        var aggregated: [String: (quantity: Double, unit: MeasurementUnit, category: IngredientCategory)] = [:]

        for (recipe, multiplier) in recipes {
            for ingredient in recipe.ingredients {
                let key = ingredient.ingredientName.lowercased()
                let needed = ingredient.quantity * multiplier
                if let existing = aggregated[key] {
                    aggregated[key] = (existing.quantity + needed, existing.unit, existing.category)
                } else {
                    aggregated[key] = (needed, ingredient.unit, ingredient.ingredientCategory)
                }
            }
        }

        // Build pantry lookup
        let pantryLookup = Dictionary(
            pantryItems.map { ($0.ingredientName.lowercased(), $0.quantityOnHand) },
            uniquingKeysWith: { $0 + $1 }
        )

        // Calculate what to buy
        return aggregated.compactMap { key, value in
            let onHand = pantryLookup[key] ?? 0
            let toBuy = max(0, value.quantity - onHand)

            guard toBuy > 0 else { return nil }

            return GroceryNeed(
                ingredientName: key.capitalized,
                category: value.category,
                totalNeeded: value.quantity,
                onHand: onHand,
                toBuy: toBuy,
                unit: value.unit
            )
        }.sorted { $0.category.rawValue < $1.category.rawValue }
    }

    /// Creates GroceryItem models from needs
    static func createGroceryItems(from needs: [GroceryNeed]) -> [GroceryItem] {
        needs.map { need in
            GroceryItem(
                ingredientName: need.ingredientName,
                category: need.category,
                quantity: need.toBuy,
                unit: need.unit
            )
        }
    }
}
