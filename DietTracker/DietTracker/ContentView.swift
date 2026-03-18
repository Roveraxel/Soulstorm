import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var selectedTab = 0
    @State private var hasSeeded = false

    var body: some View {
        TabView(selection: $selectedTab) {
            Tab("Phase", systemImage: "chart.line.uptrend.xyaxis", value: 0) {
                PhaseOverviewView()
            }

            Tab("Meals", systemImage: "fork.knife", value: 1) {
                MealDayView()
            }

            Tab("Recipes", systemImage: "book", value: 2) {
                RecipeListView()
            }

            Tab("Grocery", systemImage: "cart", value: 3) {
                GroceryListView()
            }

            Tab("Pantry", systemImage: "refrigerator", value: 4) {
                PantryView()
            }
        }
        .tint(.green)
        .onAppear {
            if !hasSeeded {
                SeedDataService.seedIfNeeded(modelContext: modelContext)
                hasSeeded = true
            }
        }
    }
}

#Preview {
    ContentView()
        .modelContainer(for: [
            WeightEntry.self,
            MealEntry.self,
            Recipe.self,
            RecipeIngredient.self,
            PantryItem.self,
            GroceryItem.self
        ], inMemory: true)
}
