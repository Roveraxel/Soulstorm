import SwiftUI
import SwiftData

struct RecipeListView: View {
    @Query(sort: \Recipe.name) private var recipes: [Recipe]
    @State private var viewModel = RecipeViewModel()

    var body: some View {
        NavigationStack {
            List {
                let filtered = viewModel.filteredRecipes(allRecipes: recipes)
                let grouped = Dictionary(grouping: filtered, by: { $0.mealType })

                ForEach(MealType.allCases) { type in
                    if let typeRecipes = grouped[type], !typeRecipes.isEmpty {
                        Section {
                            ForEach(typeRecipes, id: \.id) { recipe in
                                NavigationLink {
                                    RecipeDetailView(recipe: recipe)
                                } label: {
                                    RecipeRowView(recipe: recipe) {
                                        viewModel.toggleFavorite(recipe)
                                    }
                                }
                            }
                        } header: {
                            Label(type.rawValue, systemImage: type.icon)
                        }
                    }
                }

                if filtered.isEmpty {
                    ContentUnavailableView.search(text: viewModel.searchText)
                }
            }
            .listStyle(.insetGrouped)
            .searchable(text: $viewModel.searchText, prompt: "Search recipes")
            .navigationTitle("Recipes")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        viewModel.showFilterSheet = true
                    } label: {
                        Image(systemName: "line.3.horizontal.decrease.circle")
                    }
                }
            }
            .sheet(isPresented: $viewModel.showFilterSheet) {
                RecipeFilterView(viewModel: viewModel)
            }
        }
    }
}

struct RecipeRowView: View {
    let recipe: Recipe
    let onFavoriteToggle: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            // Meal type icon
            Image(systemName: recipe.mealType.icon)
                .font(.title3)
                .foregroundStyle(.orange)
                .frame(width: 36, height: 36)
                .background(Color.orange.opacity(0.1))
                .clipShape(RoundedRectangle(cornerRadius: 8))

            VStack(alignment: .leading, spacing: 4) {
                Text(recipe.name)
                    .font(.subheadline)
                    .fontWeight(.medium)

                HStack(spacing: 8) {
                    Label("\(recipe.caloriesPerServing) kcal", systemImage: "flame")
                    Label("\(recipe.totalTimeMinutes) min", systemImage: "clock")
                }
                .font(.caption)
                .foregroundStyle(.secondary)
            }

            Spacer()

            Button {
                onFavoriteToggle()
            } label: {
                Image(systemName: recipe.isFavorite ? "heart.fill" : "heart")
                    .foregroundStyle(recipe.isFavorite ? .red : .gray)
            }
            .buttonStyle(.plain)
        }
        .padding(.vertical, 2)
    }
}
