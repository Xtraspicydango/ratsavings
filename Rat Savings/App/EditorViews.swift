import SwiftUI

// MARK: - Set-aside

/// Adds a new set-aside, or edits an existing one when `editing` is given.
struct AddDepositView: View {
    @EnvironmentObject var model: LedgerViewModel
    @Environment(\.dismiss) private var dismiss
    private let editing: Deposit?
    @State private var amount: Double?
    @State private var date: Date
    @State private var note: String
    @State private var cardID: UUID?
    @State private var accountID: UUID?
    @FocusState private var focused: Bool

    init(editing: Deposit? = nil) {
        self.editing = editing
        _amount = State(initialValue: editing?.amount)
        _date = State(initialValue: editing?.date ?? .now)
        _note = State(initialValue: editing?.note ?? "")
        _cardID = State(initialValue: editing?.cardID)
        _accountID = State(initialValue: editing?.accountID)
    }

    private var card: Card? { model.state.card(cardID) }
    private var account: SavingsAccount? { model.state.account(accountID) }
    private var canSave: Bool { (amount ?? 0) > 0 && card != nil && account != nil }

    var body: some View {
        NavigationStack {
            Form {
                Section("Amount set aside") {
                    TextField("RM 0.00", value: $amount, format: .number.precision(.fractionLength(2)))
                        .keyboardType(.decimalPad)
                        .font(Ledger.serif(30, .medium))
                        .focused($focused)
                }
                if model.state.cards.isEmpty || model.state.accounts.isEmpty {
                    Section {
                        Text("Add a card and a savings account in Settings first.")
                            .font(Ledger.serif(14)).italic().foregroundStyle(.secondary)
                    }
                } else {
                    Section {
                        Picker(selection: $cardID) {
                            ForEach(model.state.cards) { c in
                                Label(c.name, systemImage: c.symbol).tag(Optional(c.id))
                            }
                        } label: { Label("Spent on", systemImage: "creditcard") }
                        Picker(selection: $accountID) {
                            ForEach(model.state.accounts) { a in
                                Label(a.name, systemImage: a.symbol).tag(Optional(a.id))
                            }
                        } label: { Label("Parked in", systemImage: "building.columns") }
                    }
                }
                Section {
                    // Time matters: e.g. Shopee Money+ counts top-ups made before 2pm MYT in that day's credit.
                    DatePicker("Date", selection: $date, displayedComponents: [.date, .hourAndMinute])
                    TextField("What was it for? (optional)", text: $note)
                }
                if let a = amount, a > 0, let card, let account {
                    Section("This adds") {
                        LabeledContent("Cashback", value: RM.string(a * card.cashbackRate))
                        LabeledContent("Interest per day", value: RM.string(account.yearlyInterest(on: a) / 365))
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
                            model.update(editing.id, amount: amount ?? 0, on: date, note: note,
                                         cardID: cardID, accountID: accountID)
                        } else {
                            model.add(amount ?? 0, on: date, note: note, cardID: cardID, accountID: accountID)
                        }
                        dismiss()
                    }
                    .disabled(!canSave)
                }
            }
            .onAppear {
                // New set-asides default to the card and account you used last.
                if card == nil { cardID = model.state.lastUsedCardID }
                if account == nil { accountID = model.state.lastUsedAccountID }
                if editing == nil { focused = true }
            }
        }
    }
}

// MARK: - Settings

struct SettingsView: View {
    @EnvironmentObject var model: LedgerViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var newBank: BankPreset?

    var body: some View {
        NavigationStack {
            Form {
                Section("Budget") {
                    MoneyField(title: "Monthly budget", value: optional($model.state.settings.monthlyBudget))
                }

                Section {
                    ForEach(model.state.cards) { card in
                        NavigationLink { CardEditor(card: card) } label: {
                            row(card.name, card.symbol,
                                detail: "\(RM.percent(card.cashbackRate)) · due \(card.dueDate.formatted(.dateTime.day().month()))")
                        }
                    }
                    NavigationLink { CardEditor(card: nil) } label: {
                        Label("Add card", systemImage: "plus.circle.fill")
                    }
                } header: { Text("Cards") } footer: {
                    Text("Each card has its own cashback rate, monthly cap and statement due date.")
                }

                Section {
                    ForEach(model.state.accounts) { account in
                        NavigationLink { AccountEditor(account: account, preset: account.preset) } label: {
                            row(account.name, account.symbol, detail: account.tiers.first.map { RM.percent($0.rate) + " p.a." } ?? "")
                        }
                    }
                    Menu {
                        ForEach(BankPreset.allCases) { preset in
                            Button { newBank = preset } label: { Label(preset.name, systemImage: preset.symbol) }
                        }
                    } label: {
                        Label("Add bank", systemImage: "plus.circle.fill")
                    }
                } header: { Text("Savings accounts") } footer: {
                    Text("Pick a bank, then fill in its current rates.")
                }

                Section("Crest") {
                    TextField("Monogram", text: $model.state.settings.monogram)
                        .textInputAutocapitalization(.characters)
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .navigationDestination(item: $newBank) { preset in AccountEditor(account: nil, preset: preset) }
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button("Done") { dismiss() } } }
        }
    }

    private func row(_ title: String, _ symbol: String, detail: String) -> some View {
        HStack {
            Label(title, systemImage: symbol)
            Spacer()
            Text(detail).foregroundStyle(.secondary).font(.subheadline)
        }
    }

    /// Lets a non-optional Double use the optional number fields.
    private func optional(_ value: Binding<Double>) -> Binding<Double?> {
        Binding(get: { value.wrappedValue }, set: { value.wrappedValue = $0 ?? 0 })
    }
}

// MARK: - Card editor

struct CardEditor: View {
    @EnvironmentObject var model: LedgerViewModel
    @Environment(\.dismiss) private var dismiss
    private let original: Card?
    @State private var name: String
    @State private var symbol: String
    @State private var ratePercent: Double?
    @State private var cap: Double?
    @State private var dueDate: Date

    init(card: Card?) {
        original = card
        _name = State(initialValue: card?.name ?? "")
        _symbol = State(initialValue: card?.symbol ?? Card.symbols[0])
        _ratePercent = State(initialValue: card.map { $0.cashbackRate * 100 })
        _cap = State(initialValue: card.flatMap { $0.cashbackCap > 0 ? $0.cashbackCap : nil })
        _dueDate = State(initialValue: card?.dueDate
                         ?? Calendar.current.date(byAdding: .day, value: 25, to: .now) ?? .now)
    }

    private var canSave: Bool { !name.trimmingCharacters(in: .whitespaces).isEmpty && ratePercent != nil }

    var body: some View {
        Form {
            Section("Card") {
                TextField("Name, e.g. Maybank FC Barcelona", text: $name)
                SymbolPicker(selection: $symbol, options: Card.symbols)
            }
            Section {
                PercentField(title: "Cashback rate", value: $ratePercent)
                MoneyField(title: "Monthly cashback cap", value: $cap, placeholder: "No cap")
            } header: { Text("Cashback") } footer: {
                Text("Leave the cap empty if your card has none. Check your card's current terms.")
            }
            Section("Statement") {
                DatePicker("Payment due", selection: $dueDate, displayedComponents: .date)
            }
            if let original {
                let inUse = model.isInUse(cardID: original.id)
                Section {
                    Button("Delete card", role: .destructive) {
                        model.deleteCard(original.id)
                        dismiss()
                    }
                    .disabled(inUse)
                } footer: {
                    if inUse { Text("Mark this card's statement as paid, or move its set-asides, before deleting it.") }
                }
            }
        }
        .navigationTitle(original == nil ? "New card" : name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button("Save") {
                    var card = original ?? Card(name: "", cashbackRate: 0, dueDate: dueDate)
                    card.name = name.trimmingCharacters(in: .whitespaces)
                    card.symbol = symbol
                    card.cashbackRate = (ratePercent ?? 0) / 100
                    card.cashbackCap = cap ?? 0
                    card.dueDate = dueDate
                    model.save(card)
                    dismiss()
                }
                .disabled(!canSave)
            }
        }
    }
}

// MARK: - Savings account editor

struct AccountEditor: View {
    /// One rate band while editing; numbers stay empty until you type them.
    struct TierDraft: Identifiable {
        let id = UUID()
        var ratePercent: Double?
        var upTo: Double?
    }

    @EnvironmentObject var model: LedgerViewModel
    @Environment(\.dismiss) private var dismiss
    private let original: SavingsAccount?
    private let preset: BankPreset
    @State private var name: String
    @State private var symbol: String
    @State private var tiers: [TierDraft]
    @State private var businessDaysOnly: Bool
    @State private var cutoffHour: Int

    init(account: SavingsAccount?, preset: BankPreset) {
        original = account
        self.preset = preset
        _name = State(initialValue: account?.name ?? (preset == .other ? "" : preset.name))
        _symbol = State(initialValue: account?.symbol ?? preset.symbol)
        _tiers = State(initialValue: account?.tiers.map { TierDraft(ratePercent: $0.rate * 100, upTo: $0.upTo) }
                       ?? [TierDraft()])
        let rule = account?.creditRule ?? preset.creditRule
        _businessDaysOnly = State(initialValue: rule.businessDaysOnly)
        _cutoffHour = State(initialValue: rule.cutoffHour)
    }

    private var canSave: Bool {
        !name.trimmingCharacters(in: .whitespaces).isEmpty && tiers.allSatisfy { $0.ratePercent != nil }
    }

    var body: some View {
        Form {
            Section("Account") {
                TextField("Bank or account name", text: $name)
                SymbolPicker(selection: $symbol, options: SavingsAccount.symbols)
            }

            ForEach($tiers) { $tier in
                let index = tiers.firstIndex { $0.id == tier.id } ?? 0
                Section {
                    PercentField(title: index == 0 ? "Interest rate p.a." : "Then, rate p.a.", value: $tier.ratePercent)
                    MoneyField(title: "Rate applies up to", value: $tier.upTo, placeholder: "No limit")
                    if index > 0 {
                        Button("Remove this tier", role: .destructive) { tiers.removeAll { $0.id == tier.id } }
                    }
                } header: {
                    if index == 0 { Text("Benefits") }
                } footer: {
                    if index == tiers.count - 1 {
                        Text("Enter this bank's current rates. For a tiered rate, add a tier for each band: each rate applies up to its limit (total balance), and the next tier takes over above it. Leave the last limit empty if there is none.")
                    }
                }
            }
            Section {
                Button { tiers.append(TierDraft()) } label: { Label("Add another tier", systemImage: "plus") }
            }

            Section {
                Toggle("Credits on business days only", isOn: $businessDaysOnly)
                Picker("Daily cutoff (MYT)", selection: $cutoffHour) {
                    ForEach(0..<24, id: \.self) { h in
                        Text(Calendar.current.date(bySettingHour: h, minute: 0, second: 0, of: .now)?
                            .formatted(date: .omitted, time: .shortened) ?? "\(h):00").tag(h)
                    }
                }
            } header: { Text("Interest crediting") } footer: {
                Text("Shopee Money+ credits at 2pm MYT on business days; Monday's credit also pays the weekend. For other banks, check how they credit and adjust.")
            }

            if let original {
                let inUse = model.isInUse(accountID: original.id)
                Section {
                    Button("Delete account", role: .destructive) {
                        model.deleteAccount(original.id)
                        dismiss()
                    }
                    .disabled(inUse)
                } footer: {
                    if inUse { Text("Set-asides still point at this account. Pay off or move them before deleting it.") }
                }
            }
        }
        .navigationTitle(original == nil ? "Add \(preset.name)" : name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button("Save") {
                    var account = original ?? SavingsAccount(preset: preset, name: "", symbol: symbol,
                                                             tiers: [], creditRule: preset.creditRule)
                    account.name = name.trimmingCharacters(in: .whitespaces)
                    account.symbol = symbol
                    account.tiers = tiers.map { RateTier(rate: ($0.ratePercent ?? 0) / 100, upTo: $0.upTo) }
                    account.creditRule = CreditRule(cutoffHour: cutoffHour, businessDaysOnly: businessDaysOnly)
                    model.save(account)
                    dismiss()
                }
                .disabled(!canSave)
            }
        }
    }
}

// MARK: - Fields

/// A row of SF Symbols to choose from.
struct SymbolPicker: View {
    @Binding var selection: String
    var options: [String]

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                ForEach(options, id: \.self) { name in
                    Button { selection = name } label: {
                        Image(systemName: name)
                            .font(.system(size: 17, weight: .medium))
                            .frame(width: 38, height: 38)
                            .foregroundStyle(selection == name ? Ledger.ivory : Ledger.navy)
                            .background(Circle().fill(selection == name ? Ledger.navy : Ledger.parchment))
                            .overlay(Circle().stroke(Ledger.gold.opacity(selection == name ? 0.9 : 0), lineWidth: 1))
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(name)
                    .accessibilityAddTraits(selection == name ? .isSelected : [])
                }
            }
            .padding(.vertical, 4)
        }
    }
}

/// An RM amount, empty until typed.
struct MoneyField: View {
    var title: String
    @Binding var value: Double?
    var placeholder = "0"

    var body: some View {
        LabeledContent(title) {
            TextField(placeholder, value: $value, format: .number.precision(.fractionLength(0...2)))
                .keyboardType(.decimalPad).multilineTextAlignment(.trailing)
        }
    }
}

/// A percentage typed as "5" for 5%, empty until typed.
struct PercentField: View {
    var title: String
    @Binding var value: Double?

    var body: some View {
        LabeledContent(title) {
            HStack(spacing: 2) {
                TextField("0", value: $value, format: .number.precision(.fractionLength(0...2)))
                    .keyboardType(.decimalPad).multilineTextAlignment(.trailing)
                Text("%").foregroundStyle(.secondary)
            }
        }
    }
}
