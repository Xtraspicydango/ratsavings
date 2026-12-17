import SwiftUI

struct ContentView: View {
    @EnvironmentObject var model: LedgerViewModel
    @State private var showAdd = false
    @State private var showSettings = false
    @State private var payingCard: Card?
    @State private var editingDeposit: Deposit?
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// The Settings switch, overridden by iOS Reduce Motion.
    private var motion: Bool { model.state.settings.animateSymbols && !reduceMotion }

    var body: some View {
        NavigationStack {
            List {
                // Live copy of the widget (combined view).
                Section {
                    ZStack {
                        LedgerBackground()
                        DoubleRule(inset: 6)
                        LedgerCard(s: model.summary)
                    }
                    .frame(height: 165)
                    // Same continuous corner for the clip and for the gold rules inside.
                    .containerShape(.rect(cornerRadius: 22, style: .continuous))
                    .clipShape(.rect(cornerRadius: 22, style: .continuous))
                    // Gold money symbols burst out of the card on little wins.
                    .overlay { SymbolBurst(trigger: model.celebration) }
                    .listRowInsets(EdgeInsets())
                    .listRowBackground(Color.clear)
                }

                if model.state.cards.isEmpty || model.state.accounts.isEmpty {
                    Section {
                        Text("Add your credit card and a savings account to start.")
                            .font(Ledger.serif(14)).italic().foregroundStyle(.secondary)
                        Button { showSettings = true } label: {
                            Label("Open Settings", systemImage: "slider.horizontal.3").font(Ledger.serif(16, .medium))
                        }
                    }
                }

                // One statement per card.
                ForEach(model.state.cards) { card in
                    cardSection(card)
                }

                if !model.state.accounts.isEmpty {
                    Section {
                        ForEach(model.state.accounts) { account in
                            let s = model.summary(.account(account.id))
                            HStack {
                                Label {
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(account.name).font(Ledger.serif(15))
                                        Text("\(RM.string(s.interestToDate)) interest so far")
                                            .font(.caption).foregroundStyle(.secondary)
                                    }
                                } icon: {
                                    AnimatedSymbol(name: account.symbol, trigger: s.interestToDate, delay: 0.5,
                                                   palette: (account.color ?? .navy).palette)
                                }
                                Spacer()
                                Text(RM.string(s.parked)).font(Ledger.serif(15, .medium)).monospacedDigit()
                            }
                        }
                    } header: { header("Savings accounts") }
                }

                Section {
                    ForEach(model.summary.pockets) { p in
                        pocketRow(p)
                    }
                    if model.state.pockets.isEmpty {
                        Button { showSettings = true } label: {
                            Label("Add budget pockets in Settings", systemImage: "tray.2").font(Ledger.serif(15))
                        }
                    }
                    let unsorted = unsortedThisMonth
                    if unsorted > 0 {
                        row("Unsorted", RM.string(unsorted))
                    }
                    row("Monthly budget", RM.string(model.summary.monthBudget))
                    row("Spent this month", RM.string(model.summary.monthSpent))
                    row("Left to spend", RM.string(model.summary.monthRemaining))
                    row("Per day for \(model.summary.daysLeftInMonth) days", RM.string(model.summary.dailyAllowance))
                } header: { header("Budget") } footer: {
                    Text("Spending counts every set-aside this month, including ones on statements you've already paid.")
                }

                Section {
                    let open = model.state.activeDeposits
                    if open.isEmpty {
                        Text("Nothing set aside yet. Tap + after each card purchase, or after you top up your savings.")
                            .font(Ledger.serif(14)).italic().foregroundStyle(.secondary)
                    }
                    ForEach(open) { d in
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(d.note.isEmpty ? "Set-aside" : d.note).font(Ledger.serif(15))
                                Text(d.date.formatted(date: .abbreviated, time: .shortened))
                                    .font(.caption).foregroundStyle(.secondary)
                                links(for: d)
                            }
                            Spacer()
                            Text(RM.string(d.amount)).font(Ledger.serif(15, .medium)).monospacedDigit()
                        }
                        // Tap anywhere on the row to edit it; keeps the row's look unchanged.
                        .contentShape(Rectangle())
                        .onTapGesture { editingDeposit = d }
                    }
                    .onDelete { offsets in model.delete(offsets.map { open[$0].id }) }
                } header: { header("Set-asides") } footer: {
                    Text("Tap an entry to edit it. Swipe left to remove it.")
                }

                if !model.state.history.isEmpty {
                    Section {
                        row("Lifetime saved", RM.string(model.state.lifetimeSaved))
                        ForEach(model.state.history) { c in
                            let month = c.closedOn.formatted(.dateTime.month(.wide).year())
                            row(c.cardName.map { "\(month) · \($0)" } ?? month, "+" + RM.string(c.saved))
                        }
                    } header: { header("Past statements") }
                }
            }
            .scrollContentBackground(.hidden)
            .background(Ledger.ivory.ignoresSafeArea())
            .navigationTitle("The Ledger")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button { showSettings = true } label: {
                        Image(systemName: "slider.horizontal.3").funSymbol("slider.horizontal.3", trigger: showSettings)
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button { showAdd = true } label: {
                        Image(systemName: "plus.circle.fill").font(.title3)
                            .funSymbol("plus.circle.fill", trigger: model.celebration)
                    }
                }
            }
            .sheet(isPresented: $showAdd) { AddDepositView() }
            .sheet(item: $editingDeposit) { d in AddDepositView(editing: d) }
            .sheet(isPresented: $showSettings) { SettingsView() }
            .confirmationDialog("Has this statement been paid in full?",
                                isPresented: Binding(get: { payingCard != nil }, set: { if !$0 { payingCard = nil } }),
                                titleVisibility: .visible, presenting: payingCard) { card in
                let s = model.summary(.card(card.id))
                Button("Yes, clear \(RM.string(s.parked))", role: .destructive) { model.statementPaid(cardID: card.id) }
                Button("Cancel", role: .cancel) {}
            } message: { card in
                let s = model.summary(.card(card.id))
                Text("\(RM.string(s.savedToDate)) from \(card.name) will be added to your lifetime savings.")
            }
        }
        // Outermost, so the sheets (Settings, editors) inherit it too.
        .environment(\.symbolMotion, motion)
    }

    // MARK: Pieces

    @ViewBuilder
    private func cardSection(_ card: Card) -> some View {
        let s = model.summary(.card(card.id))
        Section {
            row("Set aside", RM.string(s.parked))
            row("Cashback (\(RM.percent(card.cashbackRate))\(card.cashbackCap > 0 ? ", cap \(RM.short(card.cashbackCap))" : ""))",
                RM.string(s.cashback))
            row("Interest so far", RM.string(s.interestToDate))
            row("Interest if held to \(card.dueDate.formatted(.dateTime.day().month()))", RM.string(s.interestByDue))
            row("Effective return", String(format: "%.2f%%", s.effectiveRate * 100))
            Button(role: .destructive) { payingCard = card } label: {
                Label {
                    Text("Statement paid, clear balance")
                } icon: {
                    Image(systemName: "checkmark.seal").funSymbol("checkmark.seal", trigger: payingCard == card)
                }
                .font(Ledger.serif(16, .medium))
            }
            .disabled(s.parked == 0)
        } header: {
            HStack(spacing: 5) {
                AnimatedSymbol(name: card.symbol, trigger: s.cashback, delay: 0.35,
                               palette: (card.color ?? .navy).palette)
                    .font(.system(size: 11, weight: .semibold))
                header(card.name)
            }
        } footer: {
            Text("Paying the statement moves its savings into your lifetime total, clears this card's set-asides from the list (they still count in this month's budget) and moves its due date on one month.")
        }
    }

    /// Small card · account line under a set-aside.
    @ViewBuilder
    private func links(for d: Deposit) -> some View {
        let card = model.state.card(d.cardID)
        let account = model.state.account(d.accountID)
        let pocket = model.state.pocket(d.pocketID)
        if card != nil || account != nil || pocket != nil {
            HStack(spacing: 8) {
                if let card { Label(card.name, systemImage: card.symbol) }
                if let account { Label(account.name, systemImage: account.symbol) }
                if let pocket { Label(pocket.name, systemImage: pocket.symbol) }
            }
            .font(.caption2).foregroundStyle(Ledger.gold)
            .labelStyle(.titleAndIcon)
            .lineLimit(1)
        }
    }

    /// Spending this month that isn't in any pocket.
    private var unsortedThisMonth: Double {
        let month = Calendar.current.dateInterval(of: .month, for: .now)
        return model.state.deposits
            .filter { model.state.pocket($0.pocketID) == nil && (month?.contains($0.date) ?? false) }
            .reduce(0) { $0 + $1.amount }
    }

    /// A pocket with what's left and a bar in its colour.
    private func pocketRow(_ p: PocketLine) -> some View {
        let tint = (p.color ?? .navy).color
        return VStack(alignment: .leading, spacing: 6) {
            HStack {
                Label {
                    Text(p.name).font(Ledger.serif(15))
                } icon: {
                    // Plays its animation when spending lands in it; pulses claret while overspent.
                    AnimatedSymbol(name: p.symbol, trigger: p.spent, delay: 0.65,
                                   palette: (p.left < 0 ? .claret : (p.color ?? .navy)).palette)
                        .symbolEffect(.pulse, options: .repeating, isActive: motion && p.left < 0)
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 1) {
                    Text("\(RM.string(p.left)) left").font(Ledger.serif(15, .medium)).monospacedDigit()
                        .foregroundStyle(p.left < 0 ? Ledger.claret : Ledger.ink)
                    Text("of \(RM.short(p.available))\(p.carriedOver != 0 ? " incl. \(RM.short(p.carriedOver)) rolled over" : "")")
                        .font(.caption).foregroundStyle(.secondary)
                }
            }
            GeometryReader { g in
                ZStack(alignment: .leading) {
                    Capsule().fill(tint.opacity(0.15))
                    Capsule().fill(p.left < 0 ? Ledger.claret : tint)
                        .frame(width: max(g.size.width * p.used, 3))
                        .modifier(GrowIn(delay: 0.45))
                }
            }
            .frame(height: 4)
        }
        .padding(.vertical, 2)
    }

    private func row(_ title: String, _ value: String) -> some View {
        HStack {
            Text(title).font(Ledger.serif(15))
            Spacer()
            Text(value).font(Ledger.serif(15, .medium)).monospacedDigit()
        }
    }

    private func header(_ t: String) -> some View {
        Text(t).font(Ledger.label(12)).tracking(1.2).foregroundStyle(Ledger.gold)
    }
}
