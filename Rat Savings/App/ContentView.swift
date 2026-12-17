import SwiftUI

struct ContentView: View {
    @EnvironmentObject var model: LedgerViewModel
    @State private var showAdd = false
    @State private var showSettings = false
    @State private var payingCard: Card?
    @State private var editingDeposit: Deposit?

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
                    .clipShape(RoundedRectangle(cornerRadius: 22))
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
                                    Image(systemName: account.symbol).foregroundStyle(Ledger.gold)
                                }
                                Spacer()
                                Text(RM.string(s.parked)).font(Ledger.serif(15, .medium)).monospacedDigit()
                            }
                        }
                    } header: { header("Savings accounts") }
                }

                Section {
                    row("Monthly budget", RM.string(model.state.settings.monthlyBudget))
                    row("Spent this month", RM.string(model.summary.monthSpent))
                    row("Left to spend", RM.string(model.summary.monthRemaining))
                    row("Per day for \(model.summary.daysLeftInMonth) days", RM.string(model.summary.dailyAllowance))
                } header: { header("Budget") }

                Section {
                    if model.state.deposits.isEmpty {
                        Text("Nothing set aside yet. Tap + after each card purchase, or after you top up your savings.")
                            .font(Ledger.serif(14)).italic().foregroundStyle(.secondary)
                    }
                    ForEach(model.state.deposits) { d in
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
                    .onDelete(perform: model.delete)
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
                    Button { showSettings = true } label: { Image(systemName: "slider.horizontal.3") }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button { showAdd = true } label: { Image(systemName: "plus.circle.fill").font(.title3) }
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
                Label("Statement paid, clear balance", systemImage: "checkmark.seal")
                    .font(Ledger.serif(16, .medium))
            }
            .disabled(s.parked == 0)
        } header: {
            HStack(spacing: 5) {
                Image(systemName: card.symbol).font(.system(size: 11, weight: .semibold)).foregroundStyle(Ledger.gold)
                header(card.name)
            }
        } footer: {
            Text("Paying the statement moves its savings into your lifetime total, clears this card's set-asides and moves its due date on one month.")
        }
    }

    /// Small card · account line under a set-aside.
    @ViewBuilder
    private func links(for d: Deposit) -> some View {
        let card = model.state.card(d.cardID)
        let account = model.state.account(d.accountID)
        if card != nil || account != nil {
            HStack(spacing: 8) {
                if let card { Label(card.name, systemImage: card.symbol) }
                if let account { Label(account.name, systemImage: account.symbol) }
            }
            .font(.caption2).foregroundStyle(Ledger.gold)
            .labelStyle(.titleAndIcon)
            .lineLimit(1)
        }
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
