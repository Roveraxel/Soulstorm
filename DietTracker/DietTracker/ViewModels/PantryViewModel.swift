import Foundation
import SwiftData
import SwiftUI

@Observable
final class PantryViewModel {
    var showAddItem: Bool = false
    var searchText: String = ""

    // Add item form
    var newItemName: String = ""
    var newItemCategory: IngredientCategory = .other
    var newItemQuantity: String = ""
    var newItemUnit: MeasurementUnit = .grams

    func filteredItems(allItems: [PantryItem]) -> [PantryItem] {
        if searchText.isEmpty {
            return allItems.sorted { $0.ingredientName < $1.ingredientName }
        }
        return allItems
            .filter { $0.ingredientName.localizedCaseInsensitiveContains(searchText) }
            .sorted { $0.ingredientName < $1.ingredientName }
    }

    func groupedByCategory(allItems: [PantryItem]) -> [(IngredientCategory, [PantryItem])] {
        let filtered = filteredItems(allItems: allItems)
        let grouped = Dictionary(grouping: filtered, by: { $0.category })
        return grouped.sorted { $0.key.rawValue < $1.key.rawValue }
    }

    func lowStockItems(allItems: [PantryItem]) -> [PantryItem] {
        allItems.filter { $0.isLowStock && !$0.isEmpty }
    }

    func emptyItems(allItems: [PantryItem]) -> [PantryItem] {
        allItems.filter { $0.isEmpty }
    }

    func createPantryItem() -> PantryItem? {
        guard !newItemName.isEmpty,
              let quantity = Double(newItemQuantity), quantity > 0 else {
            return nil
        }

        let item = PantryItem(
            ingredientName: newItemName,
            category: newItemCategory,
            quantityOnHand: quantity,
            unit: newItemUnit
        )

        resetForm()
        return item
    }

    func deductIngredients(recipe: Recipe, servings: Double, pantryItems: [PantryItem]) {
        for recipeIngredient in recipe.ingredients {
            let needed = recipeIngredient.quantity * servings
            if let pantryItem = pantryItems.first(where: {
                $0.ingredientName.lowercased() == recipeIngredient.ingredientName.lowercased()
            }) {
                pantryItem.quantityOnHand = max(0, pantryItem.quantityOnHand - needed)
                pantryItem.lastUpdated = .now
            }
        }
    }

    func resetForm() {
        newItemName = ""
        newItemCategory = .other
        newItemQuantity = ""
        newItemUnit = .grams
    }
}
