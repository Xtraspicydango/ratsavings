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
    @State private var pocketID: UUID?
    @FocusState private var focused: Bool

    init(editing: Deposit? = nil) {
        self.editing = editing
        _amount = State(initialValue: editing?.amount)
        _date = State(initialValue: editing?.date ?? .now)
        _note = State(initialValue: editing?.note ?? "")
        _cardID = State(initialValue: editing?.cardID)
        _accountID = State(initialValue: editing?.accountID)
        _pocketID = State(initialValue: editing?.pocketID)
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
                        Picker(selection: $pocketID) {
                            Text("Unsorted").tag(UUID?.none)
                            ForEach(model.state.pockets) { p in
                                Label(p.name, systemImage: p.symbol).tag(Optional(p.id))
                            }
                        } label: { Label("Pocket", systemImage: "tray.2") }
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
                                         cardID: cardID, accountID: accountID, pocketID: pocketID)
                        } else {
                            model.add(amount ?? 0, on: date, note: note,
                                      cardID: cardID, accountID: accountID, pocketID: pocketID)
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
                if editing == nil && pocketID == nil { pocketID = model.state.lastUsedPocketID }
                if editing == nil { focused = true }
            }
        }
    }
}

// MARK: - Settings

struct SettingsView: View {
    @EnvironmentObject var model: LedgerViewModel
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var newBank: BankPreset?

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    ForEach(model.state.pockets) { pocket in
                        NavigationLink { PocketEditor(pocket: pocket) } label: {
                            row(pocket.name, pocket.symbol, pocket.color,
                                detail: RM.short(pocket.monthlyBudget) + (pocket.rollsOver ? " · rolls over" : ""))
                        }
                    }
                    NavigationLink { PocketEditor(pocket: nil) } label: {
                        Label("Add pocket", systemImage: "plus.circle.fill")
                    }
                } header: { Text("Budget pockets") } footer: {
                    let total = model.state.pockets.reduce(0) { $0 + $1.monthlyBudget }
                    Text("Your monthly budget is the sum of your pockets: \(RM.string(total)).")
                }

                Section {
                    ForEach(model.state.cards) { card in
                        NavigationLink { CardEditor(card: card) } label: {
                            row(card.name, card.symbol, card.color,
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
                            row(account.name, account.symbol, account.color, detail: account.tiers.first.map { RM.percent($0.rate) + " p.a." } ?? "")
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

                Section {
                    Toggle(isOn: $model.state.settings.animateSymbols) {
                        Label {
                            Text("Animate icons")
                        } icon: {
                            AnimatedSymbol(name: "sparkles", trigger: model.state.settings.animateSymbols, delay: 0.1)
                                .foregroundStyle(Ledger.gold)
                        }
                    }
                    .disabled(reduceMotion)
                } header: { Text("Motion") } footer: {
                    Text(reduceMotion
                         ? "Off because Reduce Motion is on in iOS Settings → Accessibility → Motion."
                         : "Icons bounce, wiggle, spin or breathe when things change; multi-part icons drop in piece by piece and graphs draw themselves. A burst of gold celebrates each set-aside and paid statement. The widget always stays still.")
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .navigationDestination(item: $newBank) { preset in AccountEditor(account: nil, preset: preset) }
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button("Done") { dismiss() } } }
        }
    }

    private func row(_ title: String, _ symbol: String, _ color: LedgerColor?, detail: String) -> some View {
        HStack {
            Label {
                Text(title)
            } icon: {
                Image(systemName: symbol).foregroundStyle((color ?? .navy).color)
            }
            Spacer()
            Text(detail).foregroundStyle(.secondary).font(.subheadline)
        }
    }

}

// MARK: - Pocket editor

struct PocketEditor: View {
    @EnvironmentObject var model: LedgerViewModel
    @Environment(\.dismiss) private var dismiss
    private let original: Pocket?
    @State private var name: String
    @State private var symbol: String
    @State private var color: LedgerColor
    @State private var budget: Double?
    @State private var rollsOver: Bool
    @State private var confirmDelete = false

    init(pocket: Pocket?) {
        original = pocket
        _name = State(initialValue: pocket?.name ?? "")
        _symbol = State(initialValue: pocket?.symbol ?? Pocket.symbols[0])
        _color = State(initialValue: pocket?.color ?? .navy)
        _budget = State(initialValue: pocket?.monthlyBudget)
        _rollsOver = State(initialValue: pocket?.rollsOver ?? false)
    }

    private var canSave: Bool { !name.trimmingCharacters(in: .whitespaces).isEmpty && (budget ?? -1) >= 0 }

    var body: some View {
        Form {
            Section("Pocket") {
                TextField("Name, e.g. Food, Needs, Wants", text: $name)
                SymbolPicker(selection: $symbol, options: Pocket.symbols, tint: color)
                ColorSwatchPicker(selection: $color)
            }
            Section {
                MoneyField(title: "Monthly budget", value: $budget)
                Toggle("Roll over unspent money", isOn: $rollsOver)
            } header: { Text("Budget") } footer: {
                Text(rollsOver
                     ? "What you don't spend carries into next month, and overspending carries over as a shortfall. Good for savings goals like Travel."
                     : "Starts fresh at the full budget on the 1st of every month.")
            }
            if let original {
                let line = LedgerMath.pocketLine(original, deposits: model.state.deposits, now: .now)
                Section("This month") {
                    if original.rollsOver {
                        LabeledContent("Rolled over", value: RM.string(line.carriedOver))
                    }
                    LabeledContent("Available", value: RM.string(line.available))
                    LabeledContent("Spent", value: RM.string(line.spent))
                    LabeledContent("Left", value: RM.string(line.left))
                }
                Section {
                    Button("Delete pocket", role: .destructive) { confirmDelete = true }
                } footer: {
                    Text("Its set-asides become unsorted, and still count toward your total.")
                }
            }
        }
        .navigationTitle(original == nil ? "New pocket" : name)
        .navigationBarTitleDisplayMode(.inline)
        .confirmationDialog("Delete this pocket?", isPresented: $confirmDelete, titleVisibility: .visible) {
            Button("Delete", role: .destructive) {
                if let original { model.deletePocket(original.id) }
                dismiss()
            }
        }
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button("Save") {
                    var pocket = original ?? Pocket(name: "", monthlyBudget: 0,
                                                    startDate: Calendar.current.dateInterval(of: .month, for: .now)?.start ?? .now)
                    pocket.name = name.trimmingCharacters(in: .whitespaces)
                    pocket.symbol = symbol
                    pocket.color = color
                    pocket.monthlyBudget = budget ?? 0
                    pocket.rollsOver = rollsOver
                    model.save(pocket)
                    dismiss()
                }
                .disabled(!canSave)
            }
        }
    }
}

// MARK: - Card editor

struct CardEditor: View {
    @EnvironmentObject var model: LedgerViewModel
    @Environment(\.dismiss) private var dismiss
    private let original: Card?
    @State private var name: String
    @State private var symbol: String
    @State private var color: LedgerColor
    @State private var ratePercent: Double?
    @State private var cap: Double?
    @State private var dueDate: Date

    init(card: Card?) {
        original = card
        _name = State(initialValue: card?.name ?? "")
        _symbol = State(initialValue: card?.symbol ?? Card.symbols[0])
        _color = State(initialValue: card?.color ?? .navy)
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
                SymbolPicker(selection: $symbol, options: Card.symbols, tint: color)
                ColorSwatchPicker(selection: $color)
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
                    card.color = color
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
    @State private var color: LedgerColor
    @State private var tiers: [TierDraft]
    @State private var businessDaysOnly: Bool
    @State private var cutoffHour: Int

    init(account: SavingsAccount?, preset: BankPreset) {
        original = account
        self.preset = preset
        _name = State(initialValue: account?.name ?? (preset == .other ? "" : preset.name))
        _symbol = State(initialValue: account?.symbol ?? preset.symbol)
        _color = State(initialValue: account?.color ?? .navy)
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
                SymbolPicker(selection: $symbol, options: SavingsAccount.symbols, tint: color)
                ColorSwatchPicker(selection: $color)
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
                    account.color = color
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

/// A two-row scrolling grid of SF Symbols. Tapping one plays its animation.
struct SymbolPicker: View {
    @Binding var selection: String
    var options: [String]
    /// The chosen theme colour, so the selected icon previews in it.
    var tint: LedgerColor = .navy
    @State private var taps: [String: Int] = [:]
    @Environment(\.symbolMotion) private var motion

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView(.horizontal, showsIndicators: false) {
                LazyHGrid(rows: [GridItem(.fixed(40)), GridItem(.fixed(40))], spacing: 10) {
                    ForEach(options, id: \.self) { name in
                        let selected = selection == name
                        Button {
                            withAnimation(motion ? .spring(duration: 0.35, bounce: 0.5) : nil) { selection = name }
                            taps[name, default: 0] += 1
                        } label: {
                            // Tapping plays the icon's animation, in the chosen colourway. On the selected
                            // (filled) circle the icon turns ivory, keeping its accent for the details.
                            AnimatedSymbol(name: name, trigger: taps[name, default: 0],
                                           palette: selected ? SymbolColors(fill: Ledger.ivory, accent: tint.accent) : tint.palette,
                                           greets: false)
                                .font(.system(size: 17, weight: .medium))
                                .frame(width: 38, height: 38)
                                .background(Circle().fill(selected ? tint.color : Ledger.parchment))
                                .overlay(Circle().stroke(Ledger.gold.opacity(selected ? 0.9 : 0), lineWidth: 1))
                                .scaleEffect(selected && motion ? 1.08 : 1)
                        }
                        .buttonStyle(.plain)
                        .id(name)
                        .accessibilityLabel(name)
                        .accessibilityAddTraits(selected ? .isSelected : [])
                    }
                }
                .padding(.vertical, 4)
            }
            // Bring an existing choice into view when the editor opens.
            .onAppear { proxy.scrollTo(selection, anchor: .center) }
        }
    }
}

/// A row of theme colour swatches, ringed in gold when selected.
struct ColorSwatchPicker: View {
    @Binding var selection: LedgerColor
    @Environment(\.symbolMotion) private var motion

    var body: some View {
        // A wrapping grid, since there are more colours than fit on one line.
        VStack(alignment: .leading, spacing: 6) {
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 36), spacing: 8)], spacing: 8) {
                ForEach(LedgerColor.allCases) { c in
                    Button {
                        withAnimation(motion ? .spring(duration: 0.35, bounce: 0.45) : nil) { selection = c }
                    } label: {
                        // The theme colour, ringed in its accent, so each swatch shows the whole colourway.
                        Circle()
                            .fill(LinearGradient(colors: [c.color, c.deep], startPoint: .topLeading, endPoint: .bottomTrailing))
                            .overlay(Circle().inset(by: 2.5).stroke(c.accent, lineWidth: 2))
                            .frame(width: 30, height: 30)
                            .overlay {
                                if selection == c {
                                    // The tick pops in with a little spin.
                                    Image(systemName: "checkmark").font(.system(size: 12, weight: .bold))
                                        .foregroundStyle(c.accent)
                                        .transition(.scale(scale: 0.2).combined(with: .opacity))
                                }
                            }
                            .rotationEffect(.degrees(selection == c && motion ? 360 : 0))
                            .padding(3)
                            .overlay(Circle().stroke(Ledger.gold, lineWidth: selection == c ? 1.5 : 0))
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(c.name)
                    .accessibilityAddTraits(selection == c ? .isSelected : [])
                }
            }
            Text(selection.name).font(.subheadline).foregroundStyle(.secondary)
        }
        .padding(.vertical, 4)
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
