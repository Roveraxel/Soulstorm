import SwiftUI
import SwiftData

struct AddMealView: View {
    @Bindable var viewModel: MealTrackingViewModel
    let modelContext: ModelContext
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                Section("Meal Info") {
                    TextField("Meal name", text: $viewModel.newMealName)
                    Picker("Type", selection: $viewModel.newMealType) {
                        ForEach(MealType.allCases) { type in
                            Label(type.rawValue, systemImage: type.icon)
                                .tag(type)
                        }
                    }
                }

                Section("Calories") {
                    HStack {
                        TextField("Calories", text: $viewModel.newMealCalories)
                            .keyboardType(.numberPad)
                        Text("kcal")
                            .foregroundStyle(.secondary)
                    }
                }

                Section("Macros (optional)") {
                    HStack {
                        TextField("Protein", text: $viewModel.newMealProtein)
                            .keyboardType(.decimalPad)
                        Text("g").foregroundStyle(.secondary)
                    }
                    HStack {
                        TextField("Carbs", text: $viewModel.newMealCarbs)
                            .keyboardType(.decimalPad)
                        Text("g").foregroundStyle(.secondary)
                    }
                    HStack {
                        TextField("Fat", text: $viewModel.newMealFat)
                            .keyboardType(.decimalPad)
                        Text("g").foregroundStyle(.secondary)
                    }
                }

                Section("Servings") {
                    HStack {
                        TextField("Servings", text: $viewModel.newMealServings)
                            .keyboardType(.decimalPad)
                        Text("serving(s)")
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .navigationTitle("Add Meal")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        viewModel.resetForm()
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        if let meal = viewModel.createMeal() {
                            modelContext.insert(meal)
                            dismiss()
                        }
                    }
                    .bold()
                    .disabled(viewModel.newMealName.isEmpty || Int(viewModel.newMealCalories) == nil)
                }
            }
        }
    }
}
