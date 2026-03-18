import Foundation
import SwiftData

final class SeedDataService {
    private static let hasSeededKey = "hasSeededData_v1"

    static func seedIfNeeded(modelContext: ModelContext) {
        guard !UserDefaults.standard.bool(forKey: hasSeededKey) else { return }

        seedRecipes(modelContext: modelContext)
        UserDefaults.standard.set(true, forKey: hasSeededKey)

        do {
            try modelContext.save()
        } catch {
            print("Failed to save seed data: \(error)")
        }
    }

    private static func seedRecipes(modelContext: ModelContext) {
        let recipes = createRecipes()
        for recipe in recipes {
            modelContext.insert(recipe)
        }
    }

    // MARK: - Built-in Recipes

    static func createRecipes() -> [Recipe] {
        return [
            // MARK: - Breakfast
            makeRecipe(
                name: "Greek Yogurt Power Bowl",
                type: .breakfast, servings: 1, cal: 350, protein: 30, carbs: 35, fat: 10,
                prep: 5, cook: 0,
                instructions: "1. Add 200g Greek yogurt to a bowl\n2. Top with 30g oats, 50g mixed berries\n3. Drizzle 10g honey\n4. Sprinkle 15g almonds",
                ingredients: [
                    ("Greek yogurt", .dairy, 200, .grams, 59),
                    ("Oats", .grain, 30, .grams, 389),
                    ("Mixed berries", .produce, 50, .grams, 57),
                    ("Honey", .other, 10, .grams, 304),
                    ("Almonds", .other, 15, .grams, 579),
                ]
            ),
            makeRecipe(
                name: "Egg White Veggie Omelette",
                type: .breakfast, servings: 1, cal: 280, protein: 32, carbs: 8, fat: 12,
                prep: 5, cook: 10,
                instructions: "1. Whisk 6 egg whites with salt and pepper\n2. Saut\u{00E9} 50g spinach, 30g bell pepper, 20g onion in olive oil\n3. Pour egg whites over veggies\n4. Cook until set, fold in half\n5. Top with 20g feta cheese",
                ingredients: [
                    ("Egg whites", .protein, 180, .grams, 52),
                    ("Spinach", .produce, 50, .grams, 23),
                    ("Bell pepper", .produce, 30, .grams, 31),
                    ("Onion", .produce, 20, .grams, 40),
                    ("Olive oil", .oil, 5, .milliliters, 884),
                    ("Feta cheese", .dairy, 20, .grams, 264),
                ]
            ),
            makeRecipe(
                name: "Overnight Protein Oats",
                type: .breakfast, servings: 1, cal: 420, protein: 35, carbs: 50, fat: 10,
                prep: 5, cook: 0,
                instructions: "1. Mix 60g oats with 200ml almond milk\n2. Stir in 30g protein powder, 1 tbsp chia seeds\n3. Add 1 mashed banana\n4. Refrigerate overnight\n5. Top with cinnamon in the morning",
                ingredients: [
                    ("Oats", .grain, 60, .grams, 389),
                    ("Almond milk", .dairy, 200, .milliliters, 15),
                    ("Protein powder", .other, 30, .grams, 400),
                    ("Chia seeds", .grain, 12, .grams, 486),
                    ("Banana", .produce, 120, .grams, 89),
                ]
            ),
            makeRecipe(
                name: "Avocado Toast with Eggs",
                type: .breakfast, servings: 1, cal: 380, protein: 18, carbs: 30, fat: 22,
                prep: 5, cook: 5,
                instructions: "1. Toast 2 slices whole wheat bread\n2. Mash half an avocado with lemon, salt, pepper\n3. Spread on toast\n4. Top with 2 poached eggs\n5. Season with chili flakes",
                ingredients: [
                    ("Whole wheat bread", .grain, 60, .grams, 247),
                    ("Avocado", .produce, 75, .grams, 160),
                    ("Eggs", .protein, 100, .grams, 155),
                    ("Lemon juice", .produce, 5, .milliliters, 22),
                ]
            ),

            // MARK: - Lunch
            makeRecipe(
                name: "Grilled Chicken Salad",
                type: .lunch, servings: 1, cal: 420, protein: 45, carbs: 15, fat: 20,
                prep: 10, cook: 15,
                instructions: "1. Season 200g chicken breast with herbs\n2. Grill until internal temp reaches 75\u{00B0}C\n3. Slice and place on mixed greens\n4. Add cherry tomatoes, cucumber, red onion\n5. Dress with olive oil and lemon",
                ingredients: [
                    ("Chicken breast", .protein, 200, .grams, 165),
                    ("Mixed greens", .produce, 100, .grams, 20),
                    ("Cherry tomatoes", .produce, 80, .grams, 18),
                    ("Cucumber", .produce, 60, .grams, 15),
                    ("Red onion", .produce, 20, .grams, 40),
                    ("Olive oil", .oil, 15, .milliliters, 884),
                ]
            ),
            makeRecipe(
                name: "Turkey & Quinoa Bowl",
                type: .lunch, servings: 1, cal: 450, protein: 40, carbs: 45, fat: 12,
                prep: 10, cook: 25,
                instructions: "1. Cook 80g quinoa per package directions\n2. Brown 180g ground turkey with garlic\n3. Season with cumin, paprika, chili powder\n4. Assemble bowl with quinoa, turkey, black beans\n5. Top with salsa and Greek yogurt",
                ingredients: [
                    ("Quinoa", .grain, 80, .grams, 368),
                    ("Ground turkey", .protein, 180, .grams, 170),
                    ("Black beans", .grain, 60, .grams, 132),
                    ("Garlic", .produce, 5, .grams, 149),
                    ("Salsa", .produce, 30, .grams, 36),
                    ("Greek yogurt", .dairy, 30, .grams, 59),
                ]
            ),
            makeRecipe(
                name: "Tuna Wrap",
                type: .lunch, servings: 1, cal: 380, protein: 35, carbs: 32, fat: 12,
                prep: 10, cook: 0,
                instructions: "1. Drain 150g canned tuna\n2. Mix with 15g light mayo, diced celery, lemon juice\n3. Place in whole wheat tortilla\n4. Add lettuce, tomato slices\n5. Wrap tightly and cut in half",
                ingredients: [
                    ("Canned tuna", .protein, 150, .grams, 132),
                    ("Light mayo", .oil, 15, .grams, 231),
                    ("Whole wheat tortilla", .grain, 60, .grams, 310),
                    ("Celery", .produce, 30, .grams, 14),
                    ("Lettuce", .produce, 40, .grams, 15),
                    ("Tomato", .produce, 40, .grams, 18),
                ]
            ),
            makeRecipe(
                name: "Lentil Soup",
                type: .lunch, servings: 2, cal: 320, protein: 22, carbs: 45, fat: 6,
                prep: 10, cook: 35,
                instructions: "1. Saut\u{00E9} diced onion, carrot, celery in olive oil\n2. Add 200g red lentils, 800ml vegetable stock\n3. Add cumin, turmeric, garlic\n4. Simmer 30 min until lentils are soft\n5. Season with salt, pepper, lemon juice\n6. Blend partially for creamy texture",
                ingredients: [
                    ("Red lentils", .grain, 200, .grams, 353),
                    ("Onion", .produce, 80, .grams, 40),
                    ("Carrot", .produce, 60, .grams, 41),
                    ("Celery", .produce, 40, .grams, 14),
                    ("Olive oil", .oil, 10, .milliliters, 884),
                    ("Vegetable stock", .other, 800, .milliliters, 7),
                ]
            ),

            // MARK: - Dinner
            makeRecipe(
                name: "Salmon with Sweet Potato",
                type: .dinner, servings: 1, cal: 520, protein: 42, carbs: 40, fat: 20,
                prep: 10, cook: 25,
                instructions: "1. Season 180g salmon fillet with lemon, dill\n2. Bake at 200\u{00B0}C for 15 min\n3. Cube 200g sweet potato, toss with olive oil\n4. Roast sweet potato at 200\u{00B0}C for 25 min\n5. Steam 100g broccoli\n6. Plate together",
                ingredients: [
                    ("Salmon fillet", .protein, 180, .grams, 208),
                    ("Sweet potato", .produce, 200, .grams, 86),
                    ("Broccoli", .produce, 100, .grams, 34),
                    ("Olive oil", .oil, 10, .milliliters, 884),
                    ("Lemon", .produce, 30, .grams, 29),
                    ("Dill", .spice, 5, .grams, 43),
                ]
            ),
            makeRecipe(
                name: "Lean Beef Stir-Fry",
                type: .dinner, servings: 1, cal: 480, protein: 40, carbs: 42, fat: 16,
                prep: 15, cook: 12,
                instructions: "1. Slice 180g lean beef into strips\n2. Marinate in soy sauce, ginger, garlic\n3. Stir-fry beef on high heat 3 min, set aside\n4. Stir-fry bell peppers, snap peas, broccoli\n5. Return beef, add sauce\n6. Serve over 100g brown rice",
                ingredients: [
                    ("Lean beef", .protein, 180, .grams, 250),
                    ("Brown rice", .grain, 100, .grams, 112),
                    ("Bell pepper", .produce, 80, .grams, 31),
                    ("Snap peas", .produce, 60, .grams, 42),
                    ("Broccoli", .produce, 60, .grams, 34),
                    ("Soy sauce", .spice, 15, .milliliters, 53),
                    ("Ginger", .spice, 5, .grams, 80),
                    ("Garlic", .produce, 5, .grams, 149),
                ]
            ),
            makeRecipe(
                name: "Herb Roasted Chicken Thighs",
                type: .dinner, servings: 2, cal: 450, protein: 38, carbs: 25, fat: 22,
                prep: 15, cook: 40,
                instructions: "1. Season 4 chicken thighs with rosemary, thyme, garlic\n2. Arrange on baking sheet with 300g mixed vegetables\n3. Drizzle with olive oil\n4. Roast at 200\u{00B0}C for 40 min\n5. Let rest 5 min before serving",
                ingredients: [
                    ("Chicken thighs", .protein, 400, .grams, 209),
                    ("Mixed vegetables", .produce, 300, .grams, 65),
                    ("Olive oil", .oil, 15, .milliliters, 884),
                    ("Rosemary", .spice, 3, .grams, 131),
                    ("Thyme", .spice, 3, .grams, 101),
                    ("Garlic", .produce, 10, .grams, 149),
                ]
            ),
            makeRecipe(
                name: "Shrimp & Zucchini Noodles",
                type: .dinner, servings: 1, cal: 350, protein: 38, carbs: 12, fat: 16,
                prep: 10, cook: 10,
                instructions: "1. Spiralize 2 medium zucchini\n2. Saut\u{00E9} 200g shrimp with garlic in olive oil\n3. Add cherry tomatoes, cook 2 min\n4. Toss in zucchini noodles, cook 2 min\n5. Season with lemon, red pepper flakes, parsley",
                ingredients: [
                    ("Shrimp", .protein, 200, .grams, 99),
                    ("Zucchini", .produce, 300, .grams, 17),
                    ("Cherry tomatoes", .produce, 80, .grams, 18),
                    ("Olive oil", .oil, 10, .milliliters, 884),
                    ("Garlic", .produce, 5, .grams, 149),
                    ("Lemon", .produce, 15, .grams, 29),
                ]
            ),
            makeRecipe(
                name: "Turkey Meatballs with Marinara",
                type: .dinner, servings: 2, cal: 400, protein: 36, carbs: 30, fat: 14,
                prep: 15, cook: 25,
                instructions: "1. Mix 400g ground turkey with breadcrumbs, egg, Italian seasoning\n2. Form into golf-ball sized meatballs\n3. Bake at 190\u{00B0}C for 20 min\n4. Heat 200ml marinara sauce\n5. Serve meatballs over sauce with 100g whole wheat pasta\n6. Top with fresh basil",
                ingredients: [
                    ("Ground turkey", .protein, 400, .grams, 170),
                    ("Breadcrumbs", .grain, 30, .grams, 395),
                    ("Eggs", .protein, 50, .grams, 155),
                    ("Marinara sauce", .produce, 200, .milliliters, 50),
                    ("Whole wheat pasta", .grain, 100, .grams, 348),
                    ("Basil", .spice, 5, .grams, 23),
                ]
            ),

            // MARK: - Snacks
            makeRecipe(
                name: "Protein Shake",
                type: .snack, servings: 1, cal: 200, protein: 30, carbs: 15, fat: 3,
                prep: 3, cook: 0,
                instructions: "1. Add 30g whey protein to shaker\n2. Add 250ml almond milk\n3. Add half a banana\n4. Shake vigorously for 30 seconds",
                ingredients: [
                    ("Whey protein", .other, 30, .grams, 400),
                    ("Almond milk", .dairy, 250, .milliliters, 15),
                    ("Banana", .produce, 60, .grams, 89),
                ]
            ),
            makeRecipe(
                name: "Cottage Cheese & Fruit",
                type: .snack, servings: 1, cal: 180, protein: 20, carbs: 18, fat: 3,
                prep: 3, cook: 0,
                instructions: "1. Scoop 150g low-fat cottage cheese into bowl\n2. Top with 50g pineapple chunks\n3. Sprinkle with cinnamon",
                ingredients: [
                    ("Cottage cheese", .dairy, 150, .grams, 98),
                    ("Pineapple", .produce, 50, .grams, 50),
                ]
            ),
            makeRecipe(
                name: "Rice Cakes with Almond Butter",
                type: .snack, servings: 1, cal: 220, protein: 8, carbs: 25, fat: 11,
                prep: 2, cook: 0,
                instructions: "1. Take 2 rice cakes\n2. Spread 15g almond butter on each\n3. Top with sliced banana and a drizzle of honey",
                ingredients: [
                    ("Rice cakes", .grain, 18, .pieces, 387),
                    ("Almond butter", .other, 30, .grams, 614),
                    ("Banana", .produce, 40, .grams, 89),
                    ("Honey", .other, 5, .grams, 304),
                ]
            ),
            makeRecipe(
                name: "Hard-Boiled Eggs with Veggies",
                type: .snack, servings: 1, cal: 190, protein: 16, carbs: 8, fat: 11,
                prep: 2, cook: 12,
                instructions: "1. Boil 2 eggs for 10 min, cool in ice water\n2. Peel and halve\n3. Serve with carrot sticks, cucumber slices\n4. Season with salt, pepper, paprika",
                ingredients: [
                    ("Eggs", .protein, 100, .grams, 155),
                    ("Carrots", .produce, 60, .grams, 41),
                    ("Cucumber", .produce, 60, .grams, 15),
                ]
            ),
            makeRecipe(
                name: "Edamame Bowl",
                type: .snack, servings: 1, cal: 190, protein: 17, carbs: 13, fat: 8,
                prep: 2, cook: 5,
                instructions: "1. Steam 150g frozen edamame for 5 min\n2. Drain and season with sea salt\n3. Add a squeeze of lemon\n4. Sprinkle with chili flakes if desired",
                ingredients: [
                    ("Edamame", .protein, 150, .grams, 121),
                    ("Lemon", .produce, 10, .grams, 29),
                    ("Sea salt", .spice, 2, .grams, 0),
                ]
            ),
        ]
    }

    private static func makeRecipe(
        name: String,
        type: MealType,
        servings: Int,
        cal: Int,
        protein: Double,
        carbs: Double,
        fat: Double,
        prep: Int,
        cook: Int,
        instructions: String,
        ingredients: [(String, IngredientCategory, Double, MeasurementUnit, Double)]
    ) -> Recipe {
        let recipeIngredients = ingredients.map { item in
            RecipeIngredient(
                ingredientName: item.0,
                ingredientCategory: item.1,
                quantity: item.2,
                unit: item.3,
                caloriesPer100g: item.4
            )
        }

        return Recipe(
            name: name,
            mealType: type,
            servings: servings,
            caloriesPerServing: cal,
            proteinPerServing: protein,
            carbsPerServing: carbs,
            fatPerServing: fat,
            instructions: instructions,
            prepTimeMinutes: prep,
            cookTimeMinutes: cook,
            ingredients: recipeIngredients
        )
    }
}
