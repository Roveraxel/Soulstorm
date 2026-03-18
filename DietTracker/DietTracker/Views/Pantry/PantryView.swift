import SwiftUI
import SwiftData

struct PantryView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \PantryItem.ingredientName) private var pantryItems: [PantryItem]

    @State private var viewModel = PantryViewModel()

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Low stock alerts
                if !viewModel.lowStockItems(allItems: pantryItems).isEmpty {
                    lowStockBanner
                }

                if pantryItems.isEmpty {
                    ContentUnavailableView(
                        "Pantry is Empty",
                        systemImage: "refrigerator",
                        description: Text("Items will appear here when you purchase groceries or add them manually.")
                    )
                } else {
                    pantryList
                }
            }
            .searchable(text: $viewModel.searchText, prompt: "Search pantry")
            .navigationTitle("Pantry")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        viewModel.showAddItem = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                    }
                }
            }
            .sheet(isPresented: $viewModel.showAddItem) {
                AddPantryItemView(viewModel: viewModel, modelContext: modelContext)
            }
        }
    }

    // MARK: - Low Stock Banner
    private var lowStockBanner: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: "exclamationmark.triangle.fill")
                    .foregroundStyle(.orange)
                Text("Low Stock Items")
                    .font(.subheadline)
                    .fontWeight(.semibold)
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(viewModel.lowStockItems(allItems: pantryItems), id: \.id) { item in
                        HStack(spacing: 4) {
                            Text(item.ingredientName)
                                .font(.caption)
                            Text("(\(item.quantityOnHand, specifier: "%.0f") \(item.unit.rawValue))")
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                        }
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color.orange.opacity(0.15))
                        .clipShape(Capsule())
                    }
                }
            }
        }
        .padding()
        .background(Color.orange.opacity(0.05))
    }

    // MARK: - Pantry List
    private var pantryList: some View {
        List {
            let grouped = viewModel.groupedByCategory(allItems: pantryItems)
            ForEach(grouped, id: \.0) { category, items in
                Section {
                    ForEach(items, id: \.id) { item in
                        PantryItemRow(item: item)
                    }
                    .onDelete { indexSet in
                        for index in indexSet {
                            modelContext.delete(items[index])
                        }
                    }
                } header: {
                    Label(category.rawValue, systemImage: "folder")
                }
            }
        }
        .listStyle(.insetGrouped)
    }
}

struct PantryItemRow: View {
    let item: PantryItem

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(item.ingredientName)
                    .font(.subheadline)
                    .fontWeight(.medium)
                Text("Updated: \(item.lastUpdated.shortFormatted)")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            VStack(alignment: .trailing) {
                Text("\(item.quantityOnHand, specifier: "%.0f") \(item.unit.rawValue)")
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundStyle(item.isLowStock ? .orange : .primary)

                if item.isEmpty {
                    Text("OUT OF STOCK")
                        .font(.caption2)
                        .foregroundStyle(.red)
                        .fontWeight(.bold)
                } else if item.isLowStock {
                    Text("Low stock")
                        .font(.caption2)
                        .foregroundStyle(.orange)
                }
            }
        }
    }
}
