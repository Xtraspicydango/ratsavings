import WidgetKit
import SwiftUI
import AppIntents

// MARK: - Configuration (long-press → Edit Widget)

/// A choice in Edit Widget: everything combined, one card, or one savings account.
struct LedgerScopeEntity: AppEntity {
    static let typeDisplayRepresentation: TypeDisplayRepresentation = "Card, account or pocket"
    static let defaultQuery = LedgerScopeQuery()

    let id: String
    let name: String
    let symbol: String

    var displayRepresentation: DisplayRepresentation {
        DisplayRepresentation(title: "\(name)", image: .init(systemName: symbol))
    }

    static let all = LedgerScopeEntity(id: LedgerScope.all.id, name: "All cards & accounts", symbol: "square.stack.3d.up.fill")

    /// Every option, read from the shared App Group data.
    static func options() -> [LedgerScopeEntity] {
        let state = LedgerStore.load()
        return [all]
            + state.cards.map { LedgerScopeEntity(id: LedgerScope.card($0.id).id, name: $0.name, symbol: $0.symbol) }
            + state.accounts.map { LedgerScopeEntity(id: LedgerScope.account($0.id).id, name: $0.name, symbol: $0.symbol) }
            + state.pockets.map { LedgerScopeEntity(id: LedgerScope.pocket($0.id).id, name: "\($0.name) pocket", symbol: $0.symbol) }
    }
}

struct LedgerScopeQuery: EntityQuery {
    func entities(for identifiers: [String]) async throws -> [LedgerScopeEntity] {
        LedgerScopeEntity.options().filter { identifiers.contains($0.id) }
    }

    func suggestedEntities() async throws -> [LedgerScopeEntity] {
        LedgerScopeEntity.options()
    }

    func defaultResult() async -> LedgerScopeEntity? { .all }
}

struct LedgerWidgetIntent: WidgetConfigurationIntent {
    static let title: LocalizedStringResource = "The Ledger"
    static let description = IntentDescription("Show everything combined, or one card, savings account or budget pocket.")

    @Parameter(title: "Show")
    var scope: LedgerScopeEntity?
}

// MARK: - Timeline

struct LedgerEntry: TimelineEntry {
    let date: Date
    let summary: LedgerSummary
}

struct LedgerProvider: AppIntentTimelineProvider {
    func placeholder(in context: Context) -> LedgerEntry {
        LedgerEntry(date: .now, summary: .placeholder)
    }

    func snapshot(for configuration: LedgerWidgetIntent, in context: Context) async -> LedgerEntry {
        let state = LedgerStore.load()
        let summary = state.deposits.isEmpty && context.isPreview
            ? .placeholder
            : LedgerMath.summary(state, scope: scope(configuration))
        return LedgerEntry(date: .now, summary: summary)
    }

    func timeline(for configuration: LedgerWidgetIntent, in context: Context) async -> Timeline<LedgerEntry> {
        // Interest is credited at each account's cutoff (Malaysia time) and the budget rolls over
        // at midnight, so draw an entry at each of those moments for the next week.
        // The app also reloads the widget whenever you change anything.
        let state = LedgerStore.load()
        let scope = scope(configuration)
        let now = Date.now
        let cal = Calendar.current
        let today = cal.startOfDay(for: now)
        let bankToday = BankCalendar.calendar.startOfDay(for: now)
        let cutoffHours = Set(state.accounts.map(\.creditRule.cutoffHour))
        var moments: Set<Date> = []
        for d in 0...7 {
            if let day = cal.date(byAdding: .day, value: d, to: today) { moments.insert(day) }
            if let day = BankCalendar.calendar.date(byAdding: .day, value: d, to: bankToday) {
                for hour in cutoffHours { moments.insert(BankCalendar.cutoff(on: day, hour: hour)) }
            }
        }
        let entries = [LedgerEntry(date: now, summary: LedgerMath.summary(state, scope: scope, now: now))]
            + moments.filter { $0 > now }.sorted()
                .map { LedgerEntry(date: $0, summary: LedgerMath.summary(state, scope: scope, now: $0)) }
        return Timeline(entries: entries, policy: .atEnd)
    }

    private func scope(_ configuration: LedgerWidgetIntent) -> LedgerScope {
        LedgerScope(id: configuration.scope?.id ?? LedgerScope.all.id)
    }
}

// MARK: - Widget

struct LedgerWidgetView: View {
    var entry: LedgerEntry
    var body: some View {
        ZStack {
            DoubleRule(inset: 6)
            LedgerCard(s: entry.summary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .containerBackground(for: .widget) { LedgerBackground(tint: entry.summary.tint) }
    }
}

struct LedgerWidget: Widget {
    let kind = "LedgerWidget"
    var body: some WidgetConfiguration {
        AppIntentConfiguration(kind: kind, intent: LedgerWidgetIntent.self, provider: LedgerProvider()) { entry in
            LedgerWidgetView(entry: entry)
        }
        .configurationDisplayName("The Ledger")
        .description("Cashback and interest saved, and what's left to spend this month. Long-press → Edit Widget to show one card, account or pocket.")
        .supportedFamilies([.systemMedium])
        .contentMarginsDisabled()
    }
}

@main
struct LedgerWidgetBundle: WidgetBundle {
    var body: some Widget { LedgerWidget() }
}

#Preview(as: .systemMedium) {
    LedgerWidget()
} timeline: {
    LedgerEntry(date: .now, summary: .placeholder)
}
