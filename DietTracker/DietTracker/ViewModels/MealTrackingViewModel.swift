import Foundation
import SwiftData
import SwiftUI

@Observable
final class MealTrackingViewModel {
    var selectedDate: Date = Calendar.current.startOfDay(for: .now)
    var showAddMeal: Bool = false
    var showFromRecipe: Bool = false

    // New meal form
    var newMealName: String = ""
    var newMealType: MealType = .lunch
    var newMealCalories: String = ""
    var newMealProtein: String = ""
    var newMealCarbs: String = ""
    var newMealFat: String = ""
    var newMealServings: String = "1"

    func mealsForSelectedDate(allMeals: [MealEntry]) -> [MealEntry] {
        allMeals.filter { Calendar.current.isDate($0.date, inSameDayAs: selectedDate) }
            .sorted { $0.mealType.rawValue < $1.mealType.rawValue }
    }

    func totalCalories(for meals: [MealEntry]) -> Int {
        mealsForSelectedDate(allMeals: meals).reduce(0) { $0 + $1.calories }
    }

    func totalProtein(for meals: [MealEntry]) -> Double {
        mealsForSelectedDate(allMeals: meals).reduce(0) { $0 + $1.protein }
    }

    func totalCarbs(for meals: [MealEntry]) -> Double {
        mealsForSelectedDate(allMeals: meals).reduce(0) { $0 + $1.carbs }
    }

    func totalFat(for meals: [MealEntry]) -> Double {
        mealsForSelectedDate(allMeals: meals).reduce(0) { $0 + $1.fat }
    }

    func createMeal() -> MealEntry? {
        guard !newMealName.isEmpty,
              let calories = Int(newMealCalories), calories > 0 else {
            return nil
        }

        let meal = MealEntry(
            date: selectedDate,
            name: newMealName,
            mealType: newMealType,
            calories: calories,
            protein: Double(newMealProtein) ?? 0,
            carbs: Double(newMealCarbs) ?? 0,
            fat: Double(newMealFat) ?? 0,
            servings: Double(newMealServings) ?? 1.0
        )

        resetForm()
        return meal
    }

    func createMealFromRecipe(_ recipe: Recipe, servings: Double) -> MealEntry {
        let meal = MealEntry(
            date: selectedDate,
            name: recipe.name,
            mealType: recipe.mealType,
            calories: Int(Double(recipe.caloriesPerServing) * servings),
            protein: recipe.proteinPerServing * servings,
            carbs: recipe.carbsPerServing * servings,
            fat: recipe.fatPerServing * servings,
            recipeName: recipe.name,
            servings: servings
        )
        return meal
    }

    func resetForm() {
        newMealName = ""
        newMealType = .lunch
        newMealCalories = ""
        newMealProtein = ""
        newMealCarbs = ""
        newMealFat = ""
        newMealServings = "1"
    }

    func previousDay() {
        selectedDate = Calendar.current.date(byAdding: .day, value: -1, to: selectedDate) ?? selectedDate
    }

    func nextDay() {
        let tomorrow = Calendar.current.date(byAdding: .day, value: 1, to: selectedDate) ?? selectedDate
        if tomorrow <= Calendar.current.startOfDay(for: .now) {
            selectedDate = tomorrow
        }
    }

    func goToToday() {
        selectedDate = Calendar.current.startOfDay(for: .now)
    }
}
