import SwiftUI

struct RecipeFilterView: View {
    @Bindable var viewModel: RecipeViewModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                Section("Meal Type") {
                    Picker("Meal Type", selection: $viewModel.selectedMealType) {
                        Text("All").tag(nil as MealType?)
                        ForEach(MealType.allCases) { type in
                            Label(type.rawValue, systemImage: type.icon)
                                .tag(type as MealType?)
                        }
                    }
                    .pickerStyle(.menu)
                }

                Section("Max Calories per Serving") {
                    VStack {
                        Text("\(Int(viewModel.maxCalories)) kcal")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                        Slider(value: $viewModel.maxCalories, in: 100...1000, step: 50)
                    }
                }

                Section {
                    Toggle("Favorites Only", isOn: $viewModel.onlyFavorites)
                }

                Section {
                    Button("Reset Filters") {
                        viewModel.resetFilters()
                    }
                    .foregroundStyle(.red)
                }
            }
            .navigationTitle("Filter Recipes")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}
