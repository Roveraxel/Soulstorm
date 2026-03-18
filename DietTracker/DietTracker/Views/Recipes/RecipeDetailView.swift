import SwiftUI

struct RecipeDetailView: View {
    let recipe: Recipe

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // Header
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Label(recipe.mealType.rawValue, systemImage: recipe.mealType.icon)
                            .font(.caption)
                            .foregroundStyle(.white)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 4)
                            .background(Color.orange)
                            .clipShape(Capsule())

                        Spacer()

                        if recipe.isFavorite {
                            Image(systemName: "heart.fill")
                                .foregroundStyle(.red)
                        }
                    }

                    Text(recipe.name)
                        .font(.title)
                        .fontWeight(.bold)
                }

                // Nutrition card
                nutritionCard

                // Time info
                HStack(spacing: 20) {
                    timeInfo(icon: "scissors", label: "Prep", value: "\(recipe.prepTimeMinutes) min")
                    timeInfo(icon: "flame", label: "Cook", value: "\(recipe.cookTimeMinutes) min")
                    timeInfo(icon: "clock", label: "Total", value: "\(recipe.totalTimeMinutes) min")
                    timeInfo(icon: "person.2", label: "Serves", value: "\(recipe.servings)")
                }

                // Ingredients
                VStack(alignment: .leading, spacing: 8) {
                    Text("Ingredients")
                        .font(.headline)

                    ForEach(recipe.ingredients, id: \.id) { ingredient in
                        HStack {
                            Image(systemName: "circle.fill")
                                .font(.system(size: 4))
                                .foregroundStyle(.secondary)
                            Text("\(ingredient.quantity, specifier: "%.0f") \(ingredient.unit.rawValue) \(ingredient.ingredientName)")
                                .font(.subheadline)
                            Spacer()
                        }
                        .padding(.vertical, 1)
                    }
                }

                // Instructions
                VStack(alignment: .leading, spacing: 8) {
                    Text("Instructions")
                        .font(.headline)

                    Text(recipe.instructions)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .lineSpacing(4)
                }
            }
            .padding()
        }
        .navigationBarTitleDisplayMode(.inline)
    }

    private var nutritionCard: some View {
        HStack {
            nutritionItem(label: "Calories", value: "\(recipe.caloriesPerServing)", unit: "kcal", color: .orange)
            Divider().frame(height: 40)
            nutritionItem(label: "Protein", value: String(format: "%.0f", recipe.proteinPerServing), unit: "g", color: .blue)
            Divider().frame(height: 40)
            nutritionItem(label: "Carbs", value: String(format: "%.0f", recipe.carbsPerServing), unit: "g", color: .green)
            Divider().frame(height: 40)
            nutritionItem(label: "Fat", value: String(format: "%.0f", recipe.fatPerServing), unit: "g", color: .red)
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private func nutritionItem(label: String, value: String, unit: String, color: Color) -> some View {
        VStack(spacing: 4) {
            Text(label)
                .font(.caption)
                .foregroundStyle(.secondary)
            Text(value)
                .font(.title3)
                .fontWeight(.bold)
                .foregroundStyle(color)
            Text(unit)
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
    }

    private func timeInfo(icon: String, label: String, value: String) -> some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .font(.subheadline)
                .foregroundStyle(.secondary)
            Text(value)
                .font(.subheadline)
                .fontWeight(.medium)
            Text(label)
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
    }
}
