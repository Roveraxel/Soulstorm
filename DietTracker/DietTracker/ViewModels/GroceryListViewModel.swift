import Foundation
import SwiftData
import SwiftUI

@Observable
final class GroceryListViewModel {
    var selectedRecipes: [Recipe] = []
    var servingMultipliers: [UUID: Double] = [:]
    var showRecipePicker: Bool = false
    var showGeneratedList: Bool = false

    func addRecipe(_ recipe: Recipe) {
        if !selectedRecipes.contains(where: { $0.id == recipe.id }) {
            selectedRecipes.append(recipe)
            servingMultipliers[recipe.id] = Double(recipe.servings)
        }
    }

    func removeRecipe(_ recipe: Recipe) {
        selectedRecipes.removeAll { $0.id == recipe.id }
        servingMultipliers.removeValue(forKey: recipe.id)
    }

    func multiplier(for recipe: Recipe) -> Double {
        servingMultipliers[recipe.id] ?? Double(recipe.servings)
    }

    func setMultiplier(_ value: Double, for recipe: Recipe) {
        servingMultipliers[recipe.id] = value
    }

    func generateGroceryList(pantryItems: [PantryItem]) -> [GroceryNeed] {
        let recipePairs = selectedRecipes.map { recipe in
            (recipe: recipe, servingMultiplier: multiplier(for: recipe))
        }
        return GroceryGenerator.generate(from: recipePairs, pantryItems: pantryItems)
    }

    func createGroceryItems(from needs: [GroceryNeed], modelContext: ModelContext) {
        for need in needs {
            let item = GroceryItem(
                ingredientName: need.ingredientName,
                category: need.category,
                quantity: need.toBuy,
                unit: need.unit
            )
            modelContext.insert(item)
        }
    }

    func markPurchased(_ item: GroceryItem, modelContext: ModelContext) {
        item.isPurchased = true
        // Add to pantry
        let pantryItem = PantryItem(
            ingredientName: item.ingredientName,
            category: item.category,
            quantityOnHand: item.quantity,
            unit: item.unit
        )
        modelContext.insert(pantryItem)
    }

    func clearList() {
        selectedRecipes.removeAll()
        servingMultipliers.removeAll()
    }

    func groupedByCategory(_ items: [GroceryItem]) -> [(IngredientCategory, [GroceryItem])] {
        let grouped = Dictionary(grouping: items, by: { $0.category })
        return grouped.sorted { $0.key.rawValue < $1.key.rawValue }
    }
}
