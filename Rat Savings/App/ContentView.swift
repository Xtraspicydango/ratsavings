import SwiftUI

struct ContentView: View {
    @EnvironmentObject var model: LedgerViewModel
    @State private var showAdd = false
    @State private var showSettings = false
    @State private var confirmPaid = false
    @State private var editingDeposit: Deposit?

    var body: some View {
        NavigationStack {
            List {
                // Live copy of the widget.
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

                Section {
                    row("Set aside in Money+", RM.string(model.summary.parked))
                    row("Card cashback (\(pct(model.state.settings.cashbackRate)))", RM.string(model.summary.cashback))
                    row("Money+ interest so far", RM.string(model.summary.interestToDate))
                    row("Interest if held to \(model.state.dueDate.formatted(.dateTime.day().month()))",
                        RM.string(model.summary.interestByDue))
                    row("Effective return", String(format: "%.2f%%", model.summary.effectiveRate * 100))
                } header: { header("This statement") }

                Section {
                    row("Monthly budget", RM.string(model.state.settings.monthlyBudget))
                    row("Spent this month", RM.string(model.summary.monthSpent))
                    row("Left to spend", RM.string(model.summary.monthRemaining))
                    row("Per day for \(model.summary.daysLeftInMonth) days", RM.string(model.summary.dailyAllowance))
                } header: { header("Budget") }

                Section {
                    if model.state.deposits.isEmpty {
                        Text("Nothing set aside yet. Tap + after each card purchase, or after you top up Money+.")
                            .font(Ledger.serif(14)).italic().foregroundStyle(.secondary)
                    }
                    ForEach(model.state.deposits) { d in
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(d.note.isEmpty ? "Money+ top-up" : d.note).font(Ledger.serif(15))
                                Text(d.date.formatted(date: .abbreviated, time: .shortened))
                                    .font(.caption).foregroundStyle(.secondary)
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

                Section {
                    Button(role: .destructive) { confirmPaid = true } label: {
                        Label("Statement paid, clear balance", systemImage: "checkmark.seal")
                            .font(Ledger.serif(16, .medium))
                    }
                    .disabled(model.state.deposits.isEmpty)
                } footer: {
                    Text("Moves this statement's savings into your lifetime total, clears the set-asides and moves the due date forward one month.")
                }

                if !model.state.history.isEmpty {
                    Section {
                        row("Lifetime saved", RM.string(model.state.lifetimeSaved))
                        ForEach(model.state.history) { c in
                            row(c.closedOn.formatted(.dateTime.month(.wide).year()), "+" + RM.string(c.saved))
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
            .confirmationDialog("Has this statement been paid in full?", isPresented: $confirmPaid, titleVisibility: .visible) {
                Button("Yes, clear \(RM.string(model.summary.parked))", role: .destructive) { model.statementPaid() }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("\(RM.string(model.summary.savedToDate)) will be added to your lifetime savings.")
            }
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

    private func pct(_ r: Double) -> String { String(format: "%g%%", r * 100) }
}
