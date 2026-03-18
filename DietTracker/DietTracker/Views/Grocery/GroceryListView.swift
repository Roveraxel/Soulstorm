import SwiftUI
import SwiftData

struct GroceryListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \GroceryItem.ingredientName) private var groceryItems: [GroceryItem]
    @Query(sort: \Recipe.name) private var recipes: [Recipe]
    @Query private var pantryItems: [PantryItem]

    @State private var viewModel = GroceryListViewModel()

    private var unpurchased: [GroceryItem] {
        groceryItems.filter { !$0.isPurchased }
    }

    private var purchased: [GroceryItem] {
        groceryItems.filter { $0.isPurchased }
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Big "I'm going to do groceries" button
                groceryButton

                if groceryItems.isEmpty {
                    ContentUnavailableView(
                        "No Grocery List",
                        systemImage: "cart",
                        description: Text("Tap the button above to plan your groceries!")
                    )
                } else {
                    groceryList
                }
            }
            .navigationTitle("Grocery")
            .toolbar {
                if !groceryItems.isEmpty {
                    ToolbarItem(placement: .primaryAction) {
                        Button("Clear All") {
                            for item in groceryItems {
                                modelContext.delete(item)
                            }
                        }
                        .foregroundStyle(.red)
                    }
                }
            }
            .sheet(isPresented: $viewModel.showRecipePicker) {
                GroceryRecipePickerView(
                    recipes: recipes,
                    viewModel: viewModel,
                    pantryItems: pantryItems,
                    modelContext: modelContext
                )
            }
        }
    }

    // MARK: - Grocery Button
    private var groceryButton: some View {
        Button {
            viewModel.showRecipePicker = true
        } label: {
            HStack(spacing: 12) {
                Image(systemName: "cart.fill")
                    .font(.title2)
                Text("I'm going to do groceries!")
                    .font(.headline)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(
                LinearGradient(
                    colors: [.green, .green.opacity(0.8)],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .foregroundStyle(.white)
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .shadow(color: .green.opacity(0.3), radius: 8, y: 4)
        }
        .padding()
    }

    // MARK: - Grocery List
    private var groceryList: some View {
        List {
            if !unpurchased.isEmpty {
                Section("To Buy") {
                    let grouped = Dictionary(grouping: unpurchased, by: { $0.category })
                    ForEach(grouped.keys.sorted(by: { $0.rawValue < $1.rawValue }), id: \.self) { category in
                        if let items = grouped[category] {
                            ForEach(items, id: \.id) { item in
                                GroceryItemRow(item: item) {
                                    viewModel.markPurchased(item, modelContext: modelContext)
                                }
                            }
                        }
                    }
                }
            }

            if !purchased.isEmpty {
                Section("Purchased") {
                    ForEach(purchased, id: \.id) { item in
                        HStack {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundStyle(.green)
                            Text(item.ingredientName)
                                .strikethrough()
                                .foregroundStyle(.secondary)
                            Spacer()
                            Text("\(item.quantity, specifier: "%.0f") \(item.unit.rawValue)")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .onDelete { indexSet in
                        for index in indexSet {
                            modelContext.delete(purchased[index])
                        }
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
    }
}

struct GroceryItemRow: View {
    let item: GroceryItem
    let onPurchase: () -> Void

    var body: some View {
        HStack {
            Button {
                onPurchase()
            } label: {
                Image(systemName: "circle")
                    .foregroundStyle(.gray)
            }
            .buttonStyle(.plain)

            VStack(alignment: .leading) {
                Text(item.ingredientName)
                    .font(.subheadline)
                Text(item.category.rawValue)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Text("\(item.quantity, specifier: "%.0f") \(item.unit.rawValue)")
                .font(.subheadline)
                .fontWeight(.medium)
                .foregroundStyle(.orange)
        }
    }
}

// MARK: - Recipe Picker for Grocery
struct GroceryRecipePickerView: View {
    let recipes: [Recipe]
    @Bindable var viewModel: GroceryListViewModel
    let pantryItems: [PantryItem]
    let modelContext: ModelContext
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            VStack {
                // Selected recipes
                if !viewModel.selectedRecipes.isEmpty {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack {
                            ForEach(viewModel.selectedRecipes, id: \.id) { recipe in
                                HStack(spacing: 4) {
                                    Text(recipe.name)
                                        .font(.caption)
                                        .lineLimit(1)
                                    Button {
                                        viewModel.removeRecipe(recipe)
                                    } label: {
                                        Image(systemName: "xmark.circle.fill")
                                            .font(.caption)
                                    }
                                }
                                .padding(.horizontal, 10)
                                .padding(.vertical, 6)
                                .background(Color.green.opacity(0.2))
                                .clipShape(Capsule())
                            }
                        }
                        .padding(.horizontal)
                    }
                }

                // Recipe list
                List {
                    ForEach(MealType.allCases) { type in
                        let typeRecipes = recipes.filter { $0.mealType == type }
                        if !typeRecipes.isEmpty {
                            Section(type.rawValue) {
                                ForEach(typeRecipes, id: \.id) { recipe in
                                    Button {
                                        viewModel.addRecipe(recipe)
                                    } label: {
                                        HStack {
                                            VStack(alignment: .leading) {
                                                Text(recipe.name)
                                                    .font(.subheadline)
                                                    .foregroundStyle(.primary)
                                                Text("\(recipe.caloriesPerServing) kcal/serving")
                                                    .font(.caption)
                                                    .foregroundStyle(.secondary)
                                            }
                                            Spacer()
                                            if viewModel.selectedRecipes.contains(where: { $0.id == recipe.id }) {
                                                Image(systemName: "checkmark.circle.fill")
                                                    .foregroundStyle(.green)
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
                .listStyle(.insetGrouped)
            }
            .navigationTitle("Plan Your Meals")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        viewModel.clearList()
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Generate List") {
                        let needs = viewModel.generateGroceryList(pantryItems: pantryItems)
                        viewModel.createGroceryItems(from: needs, modelContext: modelContext)
                        viewModel.clearList()
                        dismiss()
                    }
                    .bold()
                    .disabled(viewModel.selectedRecipes.isEmpty)
                }
            }
        }
    }
}
