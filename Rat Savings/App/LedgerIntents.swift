import AppIntents
import WidgetKit

/// Lets you log a set-aside from Shortcuts, Siri, Back Tap or the Action button
/// without opening the app: "Hey Siri, set aside in Ledger".
struct AddSetAsideIntent: AppIntent {
    static let title: LocalizedStringResource = "Set Aside in Money+"
    static let description = IntentDescription("Record an amount you moved into Money+ to cover card spending.")

    @Parameter(title: "Amount (RM)") var amount: Double
    @Parameter(title: "Note", default: "") var note: String

    // The app target defaults to main-actor isolation, so the shared store and
    // math helpers are main-actor here; run the intent there too.
    @MainActor
    func perform() async throws -> some IntentResult & ProvidesDialog {
        var state = LedgerStore.load()
        // Uses the card, account and pocket of your most recent set-aside.
        state.deposits.append(Deposit(amount: amount, date: .now, note: note,
                                      cardID: state.lastUsedCardID, accountID: state.lastUsedAccountID,
                                      pocketID: state.lastUsedPocketID))
        state.deposits.sort { $0.date > $1.date }
        LedgerStore.save(state)
        let s = LedgerMath.summary(state)
        return .result(dialog: "Added \(RM.string(amount)). You're on track to save \(RM.string(s.savedByDue)) this statement.")
    }
}

struct LedgerShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(intent: AddSetAsideIntent(),
                    phrases: ["Set aside in \(.applicationName)", "Log a top-up in \(.applicationName)"],
                    shortTitle: "Set Aside",
                    systemImageName: "banknote")
    }
}
