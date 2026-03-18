import SwiftUI
import SwiftData

@main
struct DietTrackerApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(for: [
            WeightEntry.self,
            MealEntry.self,
            Recipe.self,
            RecipeIngredient.self,
            PantryItem.self,
            GroceryItem.self
        ])
    }
}
