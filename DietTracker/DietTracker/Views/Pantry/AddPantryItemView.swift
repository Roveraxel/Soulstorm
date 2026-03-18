import SwiftUI
import SwiftData

struct AddPantryItemView: View {
    @Bindable var viewModel: PantryViewModel
    let modelContext: ModelContext
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                Section("Item Details") {
                    TextField("Ingredient name", text: $viewModel.newItemName)

                    Picker("Category", selection: $viewModel.newItemCategory) {
                        ForEach(IngredientCategory.allCases) { category in
                            Text("\(category.icon) \(category.rawValue)")
                                .tag(category)
                        }
                    }
                }

                Section("Quantity") {
                    HStack {
                        TextField("Amount", text: $viewModel.newItemQuantity)
                            .keyboardType(.decimalPad)

                        Picker("Unit", selection: $viewModel.newItemUnit) {
                            ForEach(MeasurementUnit.allCases) { unit in
                                Text(unit.rawValue).tag(unit)
                            }
                        }
                        .pickerStyle(.menu)
                    }
                }
            }
            .navigationTitle("Add Pantry Item")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        viewModel.resetForm()
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") {
                        if let item = viewModel.createPantryItem() {
                            modelContext.insert(item)
                            dismiss()
                        }
                    }
                    .bold()
                    .disabled(viewModel.newItemName.isEmpty || Double(viewModel.newItemQuantity) == nil)
                }
            }
        }
    }
}
