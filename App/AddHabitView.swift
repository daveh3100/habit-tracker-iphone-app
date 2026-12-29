import SwiftUI

struct AddHabitView: View {
    @Environment(HabitStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var symbol = Theme.habitSymbols[0]
    @State private var colorIndex = 0

    private var trimmedName: String {
        name.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Name") {
                    TextField("e.g. Read 10 pages", text: $name)
                }
                Section("Icon") { symbolPicker }
                Section("Color") { colorPicker }
            }
            .navigationTitle("New Habit")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") {
                        store.add(name: trimmedName, symbol: symbol, colorIndex: colorIndex)
                        dismiss()
                    }
                    .disabled(trimmedName.isEmpty)
                }
            }
        }
    }

    private var symbolPicker: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 48))]) {
            ForEach(Theme.habitSymbols, id: \.self) { item in
                Button {
                    symbol = item
                } label: {
                    Image(systemName: item)
                        .frame(width: 44, height: 44)
                        .background(item == symbol ? Theme.color(colorIndex).opacity(0.25) : Color.clear, in: Circle())
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var colorPicker: some View {
        HStack {
            ForEach(Theme.habitColors.indices, id: \.self) { index in
                Button {
                    colorIndex = index
                } label: {
                    Circle()
                        .fill(Theme.color(index))
                        .frame(width: 28, height: 28)
                        .overlay {
                            if index == colorIndex {
                                Image(systemName: "checkmark")
                                    .font(.caption.bold())
                                    .foregroundStyle(.white)
                            }
                        }
                        .frame(maxWidth: .infinity, minHeight: 44)
                }
                .buttonStyle(.plain)
            }
        }
    }
}
