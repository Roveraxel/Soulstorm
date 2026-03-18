import Foundation
import SwiftData
import SwiftUI

@Observable
final class RecipeViewModel {
    var searchText: String = ""
    var selectedMealType: MealType? = nil
    var maxCalories: Double = 800
    var onlyFavorites: Bool = false
    var showFilterSheet: Bool = false

    func filteredRecipes(allRecipes: [Recipe]) -> [Recipe] {
        var result = allRecipes

        if !searchText.isEmpty {
            result = result.filter {
                $0.name.localizedCaseInsensitiveContains(searchText)
            }
        }

        if let mealType = selectedMealType {
            result = result.filter { $0.mealType == mealType }
        }

        result = result.filter { Double($0.caloriesPerServing) <= maxCalories }

        if onlyFavorites {
            result = result.filter { $0.isFavorite }
        }

        return result.sorted { $0.name < $1.name }
    }

    func toggleFavorite(_ recipe: Recipe) {
        recipe.isFavorite.toggle()
    }

    func resetFilters() {
        searchText = ""
        selectedMealType = nil
        maxCalories = 800
        onlyFavorites = false
    }

    func recipesByMealType(allRecipes: [Recipe]) -> [MealType: [Recipe]] {
        Dictionary(grouping: filteredRecipes(allRecipes: allRecipes), by: { $0.mealType })
    }
}
