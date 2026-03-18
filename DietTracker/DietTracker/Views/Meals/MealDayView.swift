import SwiftUI
import SwiftData

struct MealDayView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \MealEntry.date, order: .descending) private var allMeals: [MealEntry]
    @Query(sort: \Recipe.name) private var recipes: [Recipe]
    @Query private var pantryItems: [PantryItem]

    @State private var viewModel = MealTrackingViewModel()
    @State private var pantryVM = PantryViewModel()

    private var todaysMeals: [MealEntry] {
        viewModel.mealsForSelectedDate(allMeals: allMeals)
    }

    private var calculator: PhaseCalculator { .shared }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                dateSelector
                calorieHeader
                mealList
            }
            .navigationTitle("Meals")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Menu {
                        Button {
                            viewModel.showAddMeal = true
                        } label: {
                            Label("Manual Entry", systemImage: "pencil")
                        }
                        Button {
                            viewModel.showFromRecipe = true
                        } label: {
                            Label("From Recipe", systemImage: "book")
                        }
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title3)
                    }
                }
            }
            .sheet(isPresented: $viewModel.showAddMeal) {
                AddMealView(viewModel: viewModel, modelContext: modelContext)
            }
            .sheet(isPresented: $viewModel.showFromRecipe) {
                RecipePickerForMeal(
                    recipes: recipes,
                    viewModel: viewModel,
                    pantryVM: pantryVM,
                    pantryItems: pantryItems,
                    modelContext: modelContext
                )
            }
        }
    }

    // MARK: - Date Selector
    private var dateSelector: some View {
        HStack {
            Button { viewModel.previousDay() } label: {
                Image(systemName: "chevron.left")
                    .font(.title3)
            }

            Spacer()

            VStack {
                Text(viewModel.selectedDate.dayOfWeekFormatted)
                    .font(.headline)
                if Calendar.current.isDateInToday(viewModel.selectedDate) {
                    Text("Today")
                        .font(.caption)
                        .foregroundStyle(.green)
                }
            }
            .onTapGesture { viewModel.goToToday() }

            Spacer()

            Button { viewModel.nextDay() } label: {
                Image(systemName: "chevron.right")
                    .font(.title3)
            }
            .disabled(Calendar.current.isDateInToday(viewModel.selectedDate))
        }
        .padding()
        .background(Color(.systemBackground))
    }

    // MARK: - Calorie Header
    private var calorieHeader: some View {
        let consumed = viewModel.totalCalories(for: allMeals)
        let target = calculator.calorieMidpoint()

        return VStack(spacing: 8) {
            HStack {
                VStack(alignment: .leading) {
                    Text("\(consumed) / \(target) kcal")
                        .font(.title3)
                        .fontWeight(.bold)
                }
                Spacer()
                MacroBarView(
                    protein: viewModel.totalProtein(for: allMeals),
                    carbs: viewModel.totalCarbs(for: allMeals),
                    fat: viewModel.totalFat(for: allMeals)
                )
                .frame(width: 160)
            }

            ProgressBarView(
                value: Double(consumed) / Double(max(1, target)),
                color: consumed > target ? .red : .green,
                height: 6
            )
        }
        .padding()
        .background(Color(.secondarySystemBackground))
    }

    // MARK: - Meal List
    private var mealList: some View {
        List {
            if todaysMeals.isEmpty {
                ContentUnavailableView(
                    "No meals logged",
                    systemImage: "fork.knife",
                    description: Text("Tap + to add a meal")
                )
            } else {
                ForEach(MealType.allCases) { mealType in
                    let mealsOfType = todaysMeals.filter { $0.mealType == mealType }
                    if !mealsOfType.isEmpty {
                        Section(mealType.rawValue) {
                            ForEach(mealsOfType, id: \.id) { meal in
                                MealRowView(meal: meal)
                            }
                            .onDelete { indexSet in
                                for index in indexSet {
                                    modelContext.delete(mealsOfType[index])
                                }
                            }
                        }
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
    }
}

// MARK: - Meal Row
struct MealRowView: View {
    let meal: MealEntry

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(meal.name)
                    .font(.subheadline)
                    .fontWeight(.medium)
                if let recipe = meal.recipeName {
                    Text("From: \(recipe)")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                HStack(spacing: 8) {
                    Text("P: \(meal.protein, specifier: "%.0f")g")
                    Text("C: \(meal.carbs, specifier: "%.0f")g")
                    Text("F: \(meal.fat, specifier: "%.0f")g")
                }
                .font(.caption2)
                .foregroundStyle(.secondary)
            }

            Spacer()

            Text("\(meal.calories) kcal")
                .font(.subheadline)
                .fontWeight(.semibold)
                .foregroundStyle(.orange)
        }
        .padding(.vertical, 2)
    }
}

// MARK: - Recipe Picker for Meal
struct RecipePickerForMeal: View {
    let recipes: [Recipe]
    let viewModel: MealTrackingViewModel
    let pantryVM: PantryViewModel
    let pantryItems: [PantryItem]
    @Environment(\.dismiss) private var dismiss
    let modelContext: ModelContext
    @State private var servings: Double = 1.0

    var body: some View {
        NavigationStack {
            List {
                ForEach(recipes, id: \.id) { recipe in
                    Button {
                        let meal = viewModel.createMealFromRecipe(recipe, servings: servings)
                        modelContext.insert(meal)
                        pantryVM.deductIngredients(recipe: recipe, servings: servings, pantryItems: pantryItems)
                        dismiss()
                    } label: {
                        HStack {
                            VStack(alignment: .leading) {
                                Text(recipe.name)
                                    .font(.subheadline)
                                    .fontWeight(.medium)
                                    .foregroundStyle(.primary)
                                Text(recipe.mealType.rawValue)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                            Text("\(recipe.caloriesPerServing) kcal")
                                .font(.subheadline)
                                .foregroundStyle(.orange)
                        }
                    }
                }
            }
            .navigationTitle("Pick a Recipe")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
    }
}
