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

    var summary: LedgerSummary { LedgerMath.summary(state) }

    func reload() { state = LedgerStore.load() }

    func add(_ amount: Double, on date: Date, note: String) {
        guard amount > 0 else { return }
        state.deposits.append(Deposit(amount: amount, date: date, note: note))
        state.deposits.sort { $0.date > $1.date }
    }

    /// Replaces an existing set-aside (matched by id) with edited values.
    func update(_ id: Deposit.ID, amount: Double, on date: Date, note: String) {
        guard amount > 0, let i = state.deposits.firstIndex(where: { $0.id == id }) else { return }
        state.deposits[i].amount = amount
        state.deposits[i].date = date
        state.deposits[i].note = note
        state.deposits.sort { $0.date > $1.date }
    }

    func delete(at offsets: IndexSet) {
        state.deposits.remove(atOffsets: offsets)
    }

    func statementPaid() {
        LedgerMath.closeCycle(&state)
    }
}
