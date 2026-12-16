import WidgetKit
import SwiftUI

struct LedgerEntry: TimelineEntry {
    let date: Date
    let summary: LedgerSummary
}

struct LedgerProvider: TimelineProvider {
    func placeholder(in context: Context) -> LedgerEntry {
        LedgerEntry(date: .now, summary: .placeholder)
    }

    func getSnapshot(in context: Context, completion: @escaping (LedgerEntry) -> Void) {
        let state = LedgerStore.load()
        let summary = state.deposits.isEmpty && context.isPreview ? .placeholder : LedgerMath.summary(state)
        completion(LedgerEntry(date: .now, summary: summary))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<LedgerEntry>) -> Void) {
        // Interest is credited at 2pm MYT and the budget rolls over at midnight, so draw
        // an entry at each of those moments for the next week.
        // The app also reloads the widget whenever you change anything.
        let state = LedgerStore.load()
        let now = Date.now
        let cal = Calendar.current
        let today = cal.startOfDay(for: now)
        var moments: [Date] = []
        for d in 0...7 {
            if let day = cal.date(byAdding: .day, value: d, to: today) { moments.append(day) }
            if let day = MoneyPlus.calendar.date(byAdding: .day, value: d, to: MoneyPlus.calendar.startOfDay(for: now)) {
                moments.append(MoneyPlus.cutoff(on: day))
            }
        }
        let entries = [LedgerEntry(date: now, summary: LedgerMath.summary(state, now: now))]
            + moments.filter { $0 > now }.sorted()
                .map { LedgerEntry(date: $0, summary: LedgerMath.summary(state, now: $0)) }
        completion(Timeline(entries: entries, policy: .atEnd))
    }
}

struct LedgerWidgetView: View {
    var entry: LedgerEntry
    var body: some View {
        ZStack {
            DoubleRule(inset: 6)
            LedgerCard(s: entry.summary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .containerBackground(for: .widget) { LedgerBackground() }
    }
}

struct LedgerWidget: Widget {
    let kind = "LedgerWidget"
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: LedgerProvider()) { entry in
            LedgerWidgetView(entry: entry)
        }
        .configurationDisplayName("The Ledger")
        .description("Cashback and Money+ interest saved, and what's left to spend this month.")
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
