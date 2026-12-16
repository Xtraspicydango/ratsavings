import SwiftUI

/// Adds a new set-aside, or edits an existing one when `editing` is given.
struct AddDepositView: View {
    @EnvironmentObject var model: LedgerViewModel
    @Environment(\.dismiss) private var dismiss
    private let editing: Deposit?
    @State private var amount: Double?
    @State private var date: Date
    @State private var note: String
    @FocusState private var focused: Bool

    init(editing: Deposit? = nil) {
        self.editing = editing
        _amount = State(initialValue: editing?.amount)
        _date = State(initialValue: editing?.date ?? .now)
        _note = State(initialValue: editing?.note ?? "")
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Amount set aside in Money+") {
                    TextField("RM 0.00", value: $amount, format: .number.precision(.fractionLength(2)))
                        .keyboardType(.decimalPad)
                        .font(Ledger.serif(30, .medium))
                        .focused($focused)
                }
                Section {
                    // Time matters: Money+ counts top-ups made before 2pm MYT in that day's credit.
                    DatePicker("Date", selection: $date, displayedComponents: [.date, .hourAndMinute])
                    TextField("What was it for? (optional)", text: $note)
                }
                if let a = amount, a > 0 {
                    Section("This adds") {
                        LabeledContent("Cashback", value: RM.string(a * model.state.settings.cashbackRate))
                        LabeledContent("Interest per day", value: RM.string(a * model.state.settings.interestRate / 365))
                    }
                }
            }
            .navigationTitle(editing == nil ? "Set aside" : "Edit set-aside")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button(editing == nil ? "Add" : "Save") {
                        if let editing {
                            model.update(editing.id, amount: amount ?? 0, on: date, note: note)
                        } else {
                            model.add(amount ?? 0, on: date, note: note)
                        }
                        dismiss()
                    }
                    .disabled((amount ?? 0) <= 0)
                }
            }
            .onAppear { focused = true }
        }
    }
}

struct SettingsView: View {
    @EnvironmentObject var model: LedgerViewModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                Section("Statement") {
                    DatePicker("Payment due", selection: $model.state.dueDate, displayedComponents: .date)
                }
                Section("Budget") {
                    money("Monthly budget", $model.state.settings.monthlyBudget)
                }
                Section {
                    percent("Cashback rate", $model.state.settings.cashbackRate)
                    money("Cashback cap per statement (0 = none)", $model.state.settings.cashbackCap)
                } header: { Text("Maybank FC Barcelona card") } footer: {
                    Text("Check your card's current terms for any monthly cap, and enter it here.")
                }
                Section("Shopee Money+") {
                    percent("Interest rate p.a.", $model.state.settings.interestRate)
                    money("Rate applies up to", $model.state.settings.interestCap)
                }
                Section("Crest") {
                    TextField("Monogram", text: $model.state.settings.monogram)
                        .textInputAutocapitalization(.characters)
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button("Done") { dismiss() } } }
        }
    }

    private func money(_ title: String, _ value: Binding<Double>) -> some View {
        LabeledContent(title) {
            TextField("0", value: value, format: .number.precision(.fractionLength(0...2)))
                .keyboardType(.decimalPad).multilineTextAlignment(.trailing)
        }
    }

    /// Shows 0.05 as "5" and stores "5" as 0.05.
    private func percent(_ title: String, _ value: Binding<Double>) -> some View {
        let shown = Binding<Double>(get: { value.wrappedValue * 100 }, set: { value.wrappedValue = $0 / 100 })
        return LabeledContent(title) {
            HStack(spacing: 2) {
                TextField("0", value: shown, format: .number.precision(.fractionLength(0...2)))
                    .keyboardType(.decimalPad).multilineTextAlignment(.trailing)
                Text("%").foregroundStyle(.secondary)
            }
        }
    }
}
