import SwiftUI
import Combine

@main
struct LedgerApp: App {
    @StateObject private var model = LedgerViewModel()
    @Environment(\.scenePhase) private var phase

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(model)
                .tint(Ledger.navy)
                .onChange(of: phase) { _, newPhase in
                    // Pick up deposits logged from Shortcuts while the app was closed.
                    if newPhase == .active { model.reload() }
                }
        }
    }
}

@MainActor
final class LedgerViewModel: ObservableObject {
    @Published var state: LedgerState = LedgerStore.load() {
        didSet { LedgerStore.save(state) }
    }

    /// Goes up on little wins (adding a set-aside, paying a statement) to play the symbol burst.
    @Published var celebration = 0

    var summary: LedgerSummary { LedgerMath.summary(state) }

    func summary(_ scope: LedgerScope) -> LedgerSummary { LedgerMath.summary(state, scope: scope) }

    func reload() { state = LedgerStore.load() }

    // MARK: Set-asides

    func add(_ amount: Double, on date: Date, note: String, cardID: UUID?, accountID: UUID?, pocketID: UUID?) {
        guard amount > 0 else { return }
        state.deposits.append(Deposit(amount: amount, date: date, note: note,
                                      cardID: cardID, accountID: accountID, pocketID: pocketID))
        state.deposits.sort { $0.date > $1.date }
        celebration += 1
    }

    /// Replaces an existing set-aside (matched by id) with edited values.
    func update(_ id: Deposit.ID, amount: Double, on date: Date, note: String,
                cardID: UUID?, accountID: UUID?, pocketID: UUID?) {
        guard amount > 0, let i = state.deposits.firstIndex(where: { $0.id == id }) else { return }
        state.deposits[i].amount = amount
        state.deposits[i].date = date
        state.deposits[i].note = note
        state.deposits[i].cardID = cardID
        state.deposits[i].accountID = accountID
        state.deposits[i].pocketID = pocketID
        state.deposits.sort { $0.date > $1.date }
    }

    /// Removes set-asides by id (the list only shows unpaid ones, so offsets can't be used).
    func delete(_ ids: [Deposit.ID]) {
        state.deposits.removeAll { ids.contains($0.id) }
    }

    func statementPaid(cardID: UUID) {
        LedgerMath.closeStatement(&state, cardID: cardID)
        celebration += 1
    }

    // MARK: Cards and accounts

    func save(_ card: Card) {
        if let i = state.cards.firstIndex(where: { $0.id == card.id }) { state.cards[i] = card }
        else { state.cards.append(card) }
    }

    func save(_ account: SavingsAccount) {
        if let i = state.accounts.firstIndex(where: { $0.id == account.id }) { state.accounts[i] = account }
        else { state.accounts.append(account) }
    }

    func save(_ pocket: Pocket) {
        if let i = state.pockets.firstIndex(where: { $0.id == pocket.id }) { state.pockets[i] = pocket }
        else { state.pockets.append(pocket) }
    }

    /// Deleting a pocket leaves its set-asides unsorted; they still count toward the total budget.
    func deletePocket(_ id: UUID) {
        state.pockets.removeAll { $0.id == id }
        for i in state.deposits.indices where state.deposits[i].pocketID == id { state.deposits[i].pocketID = nil }
    }

    /// A card or account can only be removed once no unpaid set-aside points at it.
    func isInUse(cardID: UUID) -> Bool { state.activeDeposits.contains { $0.cardID == cardID } }
    func isInUse(accountID: UUID) -> Bool { state.activeDeposits.contains { $0.accountID == accountID } }

    func deleteCard(_ id: UUID) {
        guard !isInUse(cardID: id) else { return }
        state.cards.removeAll { $0.id == id }
    }

    func deleteAccount(_ id: UUID) {
        guard !isInUse(accountID: id) else { return }
        state.accounts.removeAll { $0.id == id }
    }
}
