import Foundation
import WidgetKit

// MARK: - Shared storage
// The app and the widget read the same data through an App Group.
// If you change this id, change it in both .entitlements files too.
enum AppGroup {
    static let id = "group.com.xtraspicydango.ratsavings"
    static var defaults: UserDefaults { UserDefaults(suiteName: id) ?? .standard }
}

// MARK: - Theme colours

/// Colours you can give a card or account. All are dark enough for the ivory text and gold
/// rules on the widget. The SwiftUI colours live in LedgerTheme.swift.
enum LedgerColor: String, Codable, CaseIterable, Identifiable, Hashable {
    // Ordered by hue for the swatch picker. Raw values are what's saved, so order can change freely.
    case navy, sapphire, slate, teal, green, emerald, olive, ochre, tobacco, terracotta, claret, plum, charcoal

    var id: String { rawValue }

    var name: String {
        switch self {
        case .navy: "Navy"
        case .green: "Racing green"
        case .claret: "Claret"
        case .charcoal: "Charcoal"
        case .tobacco: "Tobacco"
        case .sapphire: "Sapphire"
        case .slate: "Slate"
        case .teal: "Teal"
        case .emerald: "Emerald"
        case .olive: "Olive"
        case .ochre: "Ochre"
        case .terracotta: "Terracotta"
        case .plum: "Plum"
        }
    }
}

// MARK: - Cards

/// A credit card you spend on. Its cashback is earned on the set-asides logged against it.
struct Card: Codable, Identifiable, Hashable {
    var id = UUID()
    var name: String
    var symbol: String = "creditcard.fill"
    /// Theme colour; nil (older data) shows as navy.
    var color: LedgerColor?
    /// Cashback on the statement value. 1% = 0.01.
    var cashbackRate: Double
    /// Most cashback paid per statement, in RM. 0 means no cap.
    var cashbackCap: Double = 0
    /// When this card's statement must be paid.
    var dueDate: Date

    static let symbols = ["creditcard.fill", "creditcard.circle.fill", "creditcard.and.123", "wallet.pass.fill",
                          "wallet.bifold.fill", "giftcard.fill", "banknote.fill", "star.circle.fill", "crown.fill",
                          "trophy.fill", "soccerball", "basketball.fill", "tennisball.fill", "football.fill",
                          "airplane", "car.fill", "cart.fill", "bag.fill", "fork.knife", "cup.and.saucer.fill",
                          "gamecontroller.fill", "music.note", "film.fill", "heart.fill", "flame.fill", "bolt.fill",
                          "sparkles", "moon.stars.fill", "sun.max.fill", "globe.asia.australia.fill"]

    /// Cashback on `spent`, respecting the cap.
    func cashback(on spent: Double) -> Double {
        let raw = spent * cashbackRate
        return cashbackCap > 0 ? min(raw, cashbackCap) : raw
    }
}

// MARK: - Savings accounts

/// One band of a tiered interest rate. Limits are cumulative balances:
/// e.g. [5% up to 10,000] then [2% up to 50,000] pays 2% on the part between 10k and 50k.
struct RateTier: Codable, Hashable {
    /// Yearly rate. 5% p.a. = 0.05.
    var rate: Double
    /// Balance this rate applies up to. nil = no limit.
    var upTo: Double?
}

/// When interest is credited.
struct CreditRule: Codable, Hashable {
    /// Hour of day (Malaysia time) at which the day's interest is credited.
    var cutoffHour: Int
    /// If true, credits happen on business days only, and each credit also pays for the
    /// weekend/holiday days since the previous business day (how Shopee Money+ works).
    var businessDaysOnly: Bool

    static let everyDay = CreditRule(cutoffHour: 0, businessDaysOnly: false)
    static let shopee = CreditRule(cutoffHour: 14, businessDaysOnly: true)
}

/// Bank presets. A preset only sets up the account's name, icon and the benefit fields
/// (interest rate p.a., "rate applies up to", more tiers); you fill in the actual numbers.
enum BankPreset: String, Codable, CaseIterable, Identifiable, Hashable {
    case shopeeMoneyPlus, ryt, gx, aeon, other

    var id: String { rawValue }

    var name: String {
        switch self {
        case .shopeeMoneyPlus: "Shopee Money+"
        case .ryt: "RYT Bank"
        case .gx: "GX Bank"
        case .aeon: "AEON Bank"
        case .other: "Other bank"
        }
    }

    var symbol: String {
        switch self {
        case .shopeeMoneyPlus: "bag.fill"
        case .ryt: "bolt.fill"
        case .gx: "sparkles"
        case .aeon: "leaf.fill"
        case .other: "building.columns.fill"
        }
    }

    /// Shopee's rule is confirmed against real postings; the others default to daily
    /// crediting and can be changed in the account editor.
    var creditRule: CreditRule { self == .shopeeMoneyPlus ? .shopee : .everyDay }
}

/// Somewhere you park money to earn interest until the card bill is due.
struct SavingsAccount: Codable, Identifiable, Hashable {
    var id = UUID()
    var preset: BankPreset
    var name: String
    var symbol: String
    /// Theme colour; nil (older data) shows as navy.
    var color: LedgerColor?
    var tiers: [RateTier]
    var creditRule: CreditRule

    static let symbols = ["building.columns.fill", "building.2.fill", "banknote.fill", "dollarsign.circle.fill",
                          "chart.line.uptrend.xyaxis", "chart.bar.fill", "chart.pie.fill", "percent", "bag.fill",
                          "leaf.fill", "bolt.fill", "sparkles", "lock.fill", "lock.shield.fill", "shield.fill",
                          "star.circle.fill", "crown.fill", "diamond.fill", "seal.fill", "drop.fill", "flame.fill",
                          "moon.fill", "sun.max.fill", "globe.asia.australia.fill", "atom", "gearshape.fill",
                          "arrow.triangle.2.circlepath", "hourglass", "clock.fill", "gift.fill"]

    /// Interest for a whole year on `balance`, summed across the rate tiers.
    func yearlyInterest(on balance: Double) -> Double {
        var remaining = max(balance, 0)
        var floor = 0.0
        var total = 0.0
        for tier in tiers {
            let top = tier.upTo ?? .infinity
            let portion = min(remaining, max(top - floor, 0))
            total += portion * tier.rate
            remaining -= portion
            floor = top
            if remaining <= 0 { break }
        }
        return total
    }
}

// MARK: - Set-asides and history

/// One amount you set aside into a savings account to cover card spending.
struct Deposit: Codable, Identifiable, Hashable {
    var id = UUID()
    var amount: Double
    var date: Date
    var note: String = ""
    /// Card the spending went on (sets the cashback).
    var cardID: UUID?
    /// Savings account the money went into (sets the interest).
    var accountID: UUID?
    /// Budget pocket the spending counts against. nil = unsorted.
    var pocketID: UUID?
    /// Set when the card's statement was paid. Paid set-asides still count toward the month's
    /// spending and pockets, but no longer toward cashback/interest, and are hidden from the list.
    var paidOn: Date?

    var isPaid: Bool { paidOn != nil }
}

// MARK: - Pockets

/// A slice of the monthly budget, e.g. Food, Needs, Wants.
struct Pocket: Codable, Identifiable, Hashable {
    var id = UUID()
    var name: String
    var symbol: String = "tray.fill"
    var color: LedgerColor? = .navy
    /// Budget for each calendar month, in RM.
    var monthlyBudget: Double
    /// If true, unspent money (or overspending) carries into the next month.
    var rollsOver: Bool = false
    /// Roll-over is counted from the start of this date's month.
    var startDate: Date = .now

    static let symbols = ["fork.knife", "cup.and.saucer.fill", "takeoutbag.and.cup.and.straw.fill", "cart.fill",
                          "basket.fill", "house.fill", "lightbulb.fill", "bolt.house.fill", "wifi", "phone.fill",
                          "car.fill", "fuelpump.fill", "bus.fill", "tram.fill", "bicycle", "airplane",
                          "beach.umbrella.fill", "tent.fill", "mountain.2.fill", "heart.fill", "cross.case.fill",
                          "pills.fill", "dumbbell.fill", "figure.run", "tshirt.fill", "bag.fill", "gift.fill",
                          "party.popper.fill", "birthday.cake.fill", "gamecontroller.fill", "popcorn.fill",
                          "film.fill", "music.note", "book.fill", "graduationcap.fill", "pawprint.fill",
                          "leaf.fill", "sparkles", "tray.fill", "banknote.fill"]
}

/// One pocket's position for a month.
struct PocketLine: Hashable, Identifiable {
    var id: UUID
    var name: String
    var symbol: String
    var color: LedgerColor?
    /// This month's budget plus anything rolled over (can be less than the budget after overspending).
    var available: Double
    var carriedOver: Double
    var spent: Double

    var left: Double { available - spent }
    var used: Double { available > 0 ? min(max(spent / available, 0), 1) : (spent > 0 ? 1 : 0) }
}

/// A statement you have paid off. Kept so lifetime savings survive a reset.
struct ClosedCycle: Codable, Identifiable, Hashable {
    var id = UUID()
    var closedOn: Date
    var parked: Double
    var cashback: Double
    var interest: Double
    var cardID: UUID?
    var cardName: String?
    var saved: Double { cashback + interest }
}

struct LedgerSettings: Codable, Hashable {
    /// The single monthly budget from before pockets. Only used to create the first pocket;
    /// the budget is now the sum of the pockets.
    var monthlyBudget: Double = 3_000
    /// Letters shown in the crest on the widget.
    var monogram: String = "R"
    /// Animated SF Symbols in the app (always off when iOS Reduce Motion is on).
    var animateSymbols: Bool = true
}

extension LedgerSettings {
    /// Tolerant decoding, so adding a setting never makes older saved data unreadable.
    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        monthlyBudget = try c.decodeIfPresent(Double.self, forKey: .monthlyBudget) ?? 3_000
        monogram = try c.decodeIfPresent(String.self, forKey: .monogram) ?? "R"
        animateSymbols = try c.decodeIfPresent(Bool.self, forKey: .animateSymbols) ?? true
    }
}

struct LedgerState: Codable, Hashable {
    var cards: [Card] = []
    var accounts: [SavingsAccount] = []
    var pockets: [Pocket] = []
    /// Every set-aside, including paid ones (which stay for the monthly budget).
    var deposits: [Deposit] = []
    var history: [ClosedCycle] = []
    var settings = LedgerSettings()

    var lifetimeSaved: Double { history.reduce(0) { $0 + $1.saved } }

    /// Set-asides whose statement isn't paid yet: these earn cashback and interest.
    var activeDeposits: [Deposit] { deposits.filter { !$0.isPaid } }

    func card(_ id: UUID?) -> Card? { cards.first { $0.id == id } }
    func account(_ id: UUID?) -> SavingsAccount? { accounts.first { $0.id == id } }
    func pocket(_ id: UUID?) -> Pocket? { pockets.first { $0.id == id } }

    /// The card, account and pocket used most recently, as defaults for the next set-aside.
    private var latest: Deposit? { deposits.max { $0.date < $1.date } }
    var lastUsedCardID: UUID? { latest?.cardID.flatMap { card($0)?.id } ?? cards.first?.id }
    var lastUsedAccountID: UUID? { latest?.accountID.flatMap { account($0)?.id } ?? accounts.first?.id }
    var lastUsedPocketID: UUID? { latest?.pocketID.flatMap { pocket($0)?.id } ?? pockets.first?.id }

    /// Puts the old single monthly budget into one "General" pocket and files every set-aside in it.
    mutating func addStarterPocket() {
        let start = deposits.map(\.date).min() ?? .now
        let general = Pocket(name: "General", symbol: "tray.fill", color: .navy,
                             monthlyBudget: settings.monthlyBudget, startDate: start)
        pockets = [general]
        for i in deposits.indices where deposits[i].pocketID == nil { deposits[i].pocketID = general.id }
    }
}

extension LedgerState {
    /// Tolerant decoding: any field missing from older saved data gets its default instead of
    /// failing (which would otherwise lose everything). Saved data from before pockets gets a
    /// starter "General" pocket.
    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        cards = try c.decodeIfPresent([Card].self, forKey: .cards) ?? []
        accounts = try c.decodeIfPresent([SavingsAccount].self, forKey: .accounts) ?? []
        deposits = try c.decodeIfPresent([Deposit].self, forKey: .deposits) ?? []
        history = try c.decodeIfPresent([ClosedCycle].self, forKey: .history) ?? []
        settings = try c.decodeIfPresent(LedgerSettings.self, forKey: .settings) ?? LedgerSettings()
        if let saved = try c.decodeIfPresent([Pocket].self, forKey: .pockets) {
            pockets = saved
        } else {
            addStarterPocket()
        }
    }
}

// MARK: - Store

enum LedgerStore {
    private static let key = "ledger.state.v2"
    /// Pre-cards format. Read once to migrate, and left in place as a backup.
    private static let legacyKey = "ledger.state.v1"

    static func load() -> LedgerState {
        let defaults = AppGroup.defaults
        if let data = defaults.data(forKey: key),
           let state = try? JSONDecoder().decode(LedgerState.self, from: data) {
            // If this load just created the starter pocket, save it so its id stays the same
            // for the app and the widget.
            if (try? JSONDecoder().decode(PocketsProbe.self, from: data))?.pockets == nil {
                if let encoded = try? JSONEncoder().encode(state) { defaults.set(encoded, forKey: key) }
            }
            return state
        }
        if let data = defaults.data(forKey: legacyKey),
           let old = try? JSONDecoder().decode(LegacyStateV1.self, from: data) {
            // Save straight away so the new card/account ids stay the same for the app and widget.
            let state = old.migrated()
            if let encoded = try? JSONEncoder().encode(state) { defaults.set(encoded, forKey: key) }
            return state
        }
        return LedgerState()
    }

    static func save(_ state: LedgerState) {
        if let data = try? JSONEncoder().encode(state) {
            AppGroup.defaults.set(data, forKey: key)
        }
        WidgetCenter.shared.reloadAllTimelines()
    }
}

/// Only checks whether saved data already has pockets.
private struct PocketsProbe: Decodable {
    var pockets: [Pocket]?
}

/// The original single-card, single-account format.
private struct LegacyStateV1: Decodable {
    struct Settings: Decodable {
        var cashbackRate: Double
        var cashbackCap: Double
        var interestRate: Double
        var interestCap: Double
        var monthlyBudget: Double
        var monogram: String
    }
    var deposits: [Deposit]
    var dueDate: Date
    var history: [ClosedCycle]
    var settings: Settings

    /// Turns the old data into one card ("Maybank FC Barcelona") and one account
    /// ("Shopee Money+"), with every existing set-aside linked to both.
    func migrated() -> LedgerState {
        let card = Card(name: "Maybank FC Barcelona", symbol: "soccerball",
                        cashbackRate: settings.cashbackRate, cashbackCap: settings.cashbackCap, dueDate: dueDate)
        let account = SavingsAccount(preset: .shopeeMoneyPlus, name: BankPreset.shopeeMoneyPlus.name,
                                     symbol: BankPreset.shopeeMoneyPlus.symbol,
                                     tiers: [RateTier(rate: settings.interestRate, upTo: settings.interestCap)],
                                     creditRule: .shopee)
        var state = LedgerState()
        state.cards = [card]
        state.accounts = [account]
        state.deposits = deposits.map {
            var d = $0
            d.cardID = card.id
            d.accountID = account.id
            return d
        }
        state.history = history.map {
            var c = $0
            c.cardID = c.cardID ?? card.id
            c.cardName = c.cardName ?? card.name
            return c
        }
        state.settings = LedgerSettings(monthlyBudget: settings.monthlyBudget, monogram: settings.monogram)
        state.addStarterPocket()
        return state
    }
}

// MARK: - Scope

/// What a summary (or a widget) covers.
enum LedgerScope: Hashable, Sendable {
    case all
    case card(UUID)
    case account(UUID)
    case pocket(UUID)

    var id: String {
        switch self {
        case .all: "all"
        case .card(let id): "card:\(id.uuidString)"
        case .account(let id): "account:\(id.uuidString)"
        case .pocket(let id): "pocket:\(id.uuidString)"
        }
    }

    init(id: String) {
        let parts = id.split(separator: ":", maxSplits: 1).map(String.init)
        guard parts.count == 2, let uuid = UUID(uuidString: parts[1]) else { self = .all; return }
        switch parts[0] {
        case "card": self = .card(uuid)
        case "account": self = .account(uuid)
        case "pocket": self = .pocket(uuid)
        default: self = .all
        }
    }
}

// MARK: - Calculations

struct LedgerSummary: Hashable {
    var title: String             // "The Ledger", or the card/account name
    var symbol: String?           // SF Symbol of a single card/account; nil shows the crest
    var tint: LedgerColor? = nil  // theme colour of a single card/account; nil = navy
    var parkedLabel: String       // e.g. "Parked in Shopee Money+"
    var parked: Double            // total set aside this cycle
    var cashback: Double          // card cashback on that amount
    var interestToDate: Double    // interest credited so far
    var interestByDue: Double     // interest if held until each card's due date
    var dueDate: Date
    var daysToDue: Int

    var monthBudget: Double       // available this month: pocket budgets plus any roll-over
    var monthSpent: Double
    var daysLeftInMonth: Int
    var pockets: [PocketLine] = [] // per-pocket bars (empty when showing a single pocket)

    var lifetimeSaved: Double
    var monogram: String

    var savedToDate: Double { cashback + interestToDate }
    var savedByDue: Double { cashback + interestByDue }
    /// What the whole strategy returns on what you spent, e.g. 0.014 = 1.4%.
    var effectiveRate: Double { parked > 0 ? savedByDue / parked : 0 }
    var monthRemaining: Double { monthBudget - monthSpent }
    var budgetUsed: Double { monthBudget > 0 ? min(max(monthSpent / monthBudget, 0), 1) : 0 }
    var dailyAllowance: Double { daysLeftInMonth > 0 ? max(monthRemaining, 0) / Double(daysLeftInMonth) : 0 }

    static let placeholder = LedgerSummary(
        title: "The Ledger", symbol: nil, parkedLabel: "Parked in Money+",
        parked: 938.48, cashback: 9.38, interestToDate: 0.64, interestByDue: 3.73,
        dueDate: Calendar.current.date(byAdding: .day, value: 14, to: .now) ?? .now, daysToDue: 14,
        monthBudget: 3_000, monthSpent: 938.48, daysLeftInMonth: 16,
        pockets: [
            PocketLine(id: UUID(), name: "Food", symbol: "fork.knife", color: .green, available: 800, carriedOver: 0, spent: 420),
            PocketLine(id: UUID(), name: "Needs", symbol: "house.fill", color: .navy, available: 1_500, carriedOver: 0, spent: 380),
            PocketLine(id: UUID(), name: "Wants", symbol: "bag.fill", color: .claret, available: 700, carriedOver: 0, spent: 138.48),
        ],
        lifetimeSaved: 42.74, monogram: "R")
}

enum LedgerMath {
    static func summary(_ s: LedgerState, scope: LedgerScope = .all, now: Date = .now) -> LedgerSummary {
        let cal = Calendar.current

        // Savings only come from set-asides whose statement isn't paid yet.
        let active = s.activeDeposits
        let inScope: [Deposit] = active.filter {
            switch scope {
            case .all: true
            case .card(let id): $0.cardID == id
            case .account(let id): $0.accountID == id
            case .pocket(let id): $0.pocketID == id
            }
        }
        let parked = inScope.reduce(0) { $0 + $1.amount }

        // Cashback: each card's capped cashback, pro-rated to the part of its spending in scope.
        var cashback = 0.0
        for card in s.cards {
            let cardTotal = active.filter { $0.cardID == card.id }.reduce(0) { $0 + $1.amount }
            let scoped = inScope.filter { $0.cardID == card.id }.reduce(0) { $0 + $1.amount }
            if cardTotal > 0 { cashback += card.cashback(on: cardTotal) * scoped / cardTotal }
        }

        // Interest is worked out per account on the whole balance (so tiers apply correctly),
        // then shared out to the set-asides in that account.
        let scopedIDs = Set(inScope.map(\.id))
        func scopedInterest(until end: Date, for ids: Set<UUID>) -> Double {
            var total = 0.0
            for account in s.accounts {
                let shares = interestShares(active.filter { $0.accountID == account.id }, account: account, until: end)
                total += shares.filter { ids.contains($0.key) }.reduce(0) { $0 + $1.value }
            }
            return total
        }
        let toDate = scopedInterest(until: now, for: scopedIDs)

        // By due: each card's set-asides are held until that card's due date (including its 2pm credit).
        var byDue = 0.0
        for card in s.cards {
            let ids = Set(inScope.filter { $0.cardID == card.id }.map(\.id))
            guard !ids.isEmpty else { continue }
            let dueCutoff = BankCalendar.cutoff(on: BankCalendar.calendar.startOfDay(for: card.dueDate), hour: 14)
            byDue += scopedInterest(until: max(dueCutoff, now), for: ids)
        }
        let unlinked = Set(inScope.filter { s.card($0.cardID) == nil }.map(\.id))
        if !unlinked.isEmpty { byDue += scopedInterest(until: now, for: unlinked) }

        // The next statement due among the cards involved.
        let relevantCards: [Card] = {
            switch scope {
            case .card(let id): return s.cards.filter { $0.id == id }
            case .all, .account, .pocket:
                let used = s.cards.filter { c in inScope.contains { $0.cardID == c.id } }
                return used.isEmpty ? s.cards : used
            }
        }()
        let dueDate = relevantCards.map(\.dueDate).min() ?? now
        let today = cal.startOfDay(for: now)
        let daysToDue = max(cal.dateComponents([.day], from: today, to: cal.startOfDay(for: dueDate)).day ?? 0, 0)

        // Budget: the sum of the pockets. Spending counts every set-aside this month, paid or not.
        let month = cal.dateInterval(of: .month, for: now)
        let lines = s.pockets.map { pocketLine($0, deposits: s.deposits, now: now) }
        let monthBudget: Double, monthSpent: Double, pocketBars: [PocketLine]
        if case .pocket(let id) = scope {
            let line = lines.first { $0.id == id }
            monthBudget = line?.available ?? 0
            monthSpent = line?.spent ?? 0
            pocketBars = []
        } else {
            monthBudget = lines.reduce(0) { $0 + $1.available }
            // Includes unsorted set-asides (no pocket), so nothing escapes the total.
            monthSpent = s.deposits
                .filter { month?.contains($0.date) ?? false }
                .reduce(0) { $0 + $1.amount }
            pocketBars = lines
        }
        let monthEnd = month?.end ?? now
        // Count today as a day you can still spend.
        let daysLeft = max(cal.dateComponents([.day], from: today, to: monthEnd).day ?? 0, 1)

        let title: String, symbol: String?, parkedLabel: String, lifetime: Double
        var tint: LedgerColor?
        switch scope {
        case .all:
            title = "The Ledger"
            symbol = nil
            parkedLabel = s.accounts.count == 1 ? "Parked in \(s.accounts[0].name)" : "Parked in savings"
            lifetime = s.lifetimeSaved
        case .card(let id):
            title = s.card(id)?.name ?? "Card"
            symbol = s.card(id)?.symbol ?? "creditcard.fill"
            tint = s.card(id)?.color
            parkedLabel = "Set aside"
            lifetime = s.history.filter { $0.cardID == id }.reduce(0) { $0 + $1.saved }
        case .account(let id):
            title = s.account(id)?.name ?? "Account"
            symbol = s.account(id)?.symbol ?? "building.columns.fill"
            tint = s.account(id)?.color
            parkedLabel = "Parked here"
            lifetime = s.lifetimeSaved
        case .pocket(let id):
            title = s.pocket(id)?.name ?? "Pocket"
            symbol = s.pocket(id)?.symbol ?? "tray.fill"
            tint = s.pocket(id)?.color
            parkedLabel = "Set aside"
            lifetime = s.lifetimeSaved
        }

        return LedgerSummary(
            title: title, symbol: symbol, tint: tint, parkedLabel: parkedLabel,
            parked: parked, cashback: cashback,
            interestToDate: toDate, interestByDue: byDue,
            dueDate: dueDate, daysToDue: daysToDue,
            monthBudget: monthBudget, monthSpent: monthSpent, daysLeftInMonth: daysLeft,
            pockets: pocketBars,
            lifetimeSaved: lifetime, monogram: s.settings.monogram)
    }

    /// A pocket's budget, roll-over and spending for the month containing `now`.
    /// Roll-over pockets carry every earlier month's (budget − spent) forward from their start month,
    /// so overspending carries over as a deficit too.
    static func pocketLine(_ p: Pocket, deposits: [Deposit], now: Date) -> PocketLine {
        let cal = Calendar.current
        let mine = deposits.filter { $0.pocketID == p.id }
        func spent(in interval: DateInterval) -> Double {
            mine.filter { interval.contains($0.date) }.reduce(0) { $0 + $1.amount }
        }
        guard let month = cal.dateInterval(of: .month, for: now) else {
            return PocketLine(id: p.id, name: p.name, symbol: p.symbol, color: p.color,
                              available: p.monthlyBudget, carriedOver: 0, spent: 0)
        }
        var carry = 0.0
        if p.rollsOver, var m = cal.dateInterval(of: .month, for: p.startDate) {
            while m.start < month.start {
                carry += p.monthlyBudget - spent(in: m)
                guard let next = cal.dateInterval(of: .month, for: m.end) else { break }
                m = next
            }
        }
        return PocketLine(id: p.id, name: p.name, symbol: p.symbol, color: p.color,
                          available: p.monthlyBudget + carry, carriedOver: carry, spent: spent(in: month))
    }

    /// Interest credited to one account up to `end`, split across its set-asides in
    /// proportion to their amounts at each credit.
    ///
    /// At each credit (the account's cutoff hour, Malaysia time), the balance held at that
    /// moment earns `yearlyInterest / 365` for every calendar day since the previous credit.
    /// With business-day crediting, Monday's credit therefore also pays the weekend and any
    /// holiday before it. Confirmed against Shopee Money+: RM413.80 (Sat 21:43) + RM524.68
    /// (Mon 09:59) earned 4 days on the full balance in Monday 14 Dec 2026's credit
    /// (Fri 11 Dec was a holiday), then 1 day on Tuesday.
    static func interestShares(_ deposits: [Deposit], account: SavingsAccount, until end: Date) -> [UUID: Double] {
        let cal = BankCalendar.calendar
        let rule = account.creditRule
        guard let first = deposits.map(\.date).min() else { return [:] }
        func isCreditDay(_ d: Date) -> Bool { !rule.businessDaysOnly || BankCalendar.isBusinessDay(d) }

        var day = cal.startOfDay(for: first)
        var previous = rule.businessDaysOnly
            ? BankCalendar.previousBusinessDay(before: day)
            : (cal.date(byAdding: .day, value: -1, to: day) ?? day)
        var shares: [UUID: Double] = [:]
        while BankCalendar.cutoff(on: day, hour: rule.cutoffHour) <= end {
            if isCreditDay(day) {
                let cutoff = BankCalendar.cutoff(on: day, hour: rule.cutoffHour)
                let held = deposits.filter { $0.date < cutoff && $0.amount > 0 }
                let balance = held.reduce(0) { $0 + $1.amount }
                if balance > 0 {
                    let days = Double(cal.dateComponents([.day], from: previous, to: day).day ?? 1)
                    let credit = account.yearlyInterest(on: balance) / 365 * days
                    for d in held { shares[d.id, default: 0] += credit * d.amount / balance }
                }
                previous = day
            }
            guard let next = cal.date(byAdding: .day, value: 1, to: day) else { break }
            day = next
        }
        return shares
    }

    /// "Statement paid" for one card: bank its savings into history, mark its set-asides as paid
    /// (they stay in the month's budget but stop earning), and move its due date on a month.
    static func closeStatement(_ s: inout LedgerState, cardID: UUID, now: Date = .now) {
        guard let i = s.cards.firstIndex(where: { $0.id == cardID }) else { return }
        let sum = summary(s, scope: .card(cardID), now: now)
        if sum.parked > 0 {
            s.history.insert(ClosedCycle(closedOn: now, parked: sum.parked, cashback: sum.cashback,
                                         interest: sum.interestToDate, cardID: cardID,
                                         cardName: s.cards[i].name), at: 0)
        }
        for j in s.deposits.indices where s.deposits[j].cardID == cardID && !s.deposits[j].isPaid {
            s.deposits[j].paidOn = now
        }
        s.cards[i].dueDate = Calendar.current.date(byAdding: .month, value: 1, to: s.cards[i].dueDate) ?? now
    }
}

// MARK: - Business calendar

/// Malaysian business days, used for accounts that credit on business days only.
enum BankCalendar {
    /// Gregorian calendar fixed to Malaysia time, whatever time zone the phone is in.
    static let calendar: Calendar = {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "Asia/Kuala_Lumpur") ?? .current
        return c
    }()

    /// Weekday holidays with no processing (year, month, day). Weekends are handled automatically.
    /// 2026-12-11 is confirmed by Shopee's 14 Dec posting covering 4 days.
    /// Add future public holidays here as they come up.
    static let holidays: Set<[Int]> = [
        [2026, 12, 11],   // Sultan of Selangor's Birthday
        [2026, 12, 25],   // Christmas Day
        [2027, 1, 1],     // New Year's Day
    ]

    /// The given hour (Malaysia time) on the given day.
    static func cutoff(on day: Date, hour: Int) -> Date {
        calendar.date(bySettingHour: hour, minute: 0, second: 0, of: day) ?? day
    }

    static func isBusinessDay(_ day: Date) -> Bool {
        if calendar.isDateInWeekend(day) { return false }
        let c = calendar.dateComponents([.year, .month, .day], from: day)
        return !holidays.contains([c.year ?? 0, c.month ?? 0, c.day ?? 0])
    }

    /// Start of the nearest business day strictly before `day`.
    static func previousBusinessDay(before day: Date) -> Date {
        var d = calendar.startOfDay(for: day)
        repeat {
            guard let prev = calendar.date(byAdding: .day, value: -1, to: d) else { break }
            d = prev
        } while !isBusinessDay(d)
        return d
    }
}

// MARK: - Formatting

enum RM {
    private static let full: NumberFormatter = {
        let f = NumberFormatter()
        f.numberStyle = .decimal
        f.minimumFractionDigits = 2
        f.maximumFractionDigits = 2
        return f
    }()
    private static let whole: NumberFormatter = {
        let f = NumberFormatter()
        f.numberStyle = .decimal
        f.maximumFractionDigits = 0
        return f
    }()

    /// "RM 938.84"
    static func string(_ v: Double) -> String {
        (v < 0 ? "−RM " : "RM ") + (full.string(from: NSNumber(value: abs(v))) ?? "0.00")
    }
    /// "RM 2,061" for tight spaces.
    static func short(_ v: Double) -> String {
        (v < 0 ? "−RM " : "RM ") + (whole.string(from: NSNumber(value: abs(v))) ?? "0")
    }
    /// "938.84" without the currency.
    static func bare(_ v: Double) -> String { full.string(from: NSNumber(value: v)) ?? "0.00" }
    /// "5%" / "1.5%"
    static func percent(_ rate: Double) -> String { String(format: "%g%%", rate * 100) }
}
