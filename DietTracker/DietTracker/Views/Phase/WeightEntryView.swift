import SwiftUI
import SwiftData

struct WeightEntryView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @State private var weightText: String = ""
    @State private var selectedDate: Date = .now
    @State private var note: String = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("Weight") {
                    HStack {
                        TextField("Weight in kg", text: $weightText)
                            .keyboardType(.decimalPad)
                            .font(.title2)
                        Text("kg")
                            .foregroundStyle(.secondary)
                    }
                }

                Section("Date") {
                    DatePicker("Date", selection: $selectedDate, displayedComponents: .date)
                }

                Section("Note (optional)") {
                    TextField("How are you feeling?", text: $note)
                }
            }
            .navigationTitle("Log Weight")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        saveWeight()
                    }
                    .disabled(Double(weightText) == nil)
                    .bold()
                }
            }
        }
    }

    private func saveWeight() {
        guard let weight = Double(weightText), weight > 0 else { return }

        let entry = WeightEntry(
            date: selectedDate,
            weightKg: weight,
            note: note
        )
        modelContext.insert(entry)
        dismiss()
    }
}
