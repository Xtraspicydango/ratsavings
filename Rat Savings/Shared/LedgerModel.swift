import Foundation
import WidgetKit

// MARK: - Shared storage
// The app and the widget read the same data through an App Group.
// If you change this id, change it in both .entitlements files and in project.yml too.
enum AppGroup {
    static let id = "group.com.xtraspicydango.ratsavings"
    static var defaults: UserDefaults { UserDefaults(suiteName: id) ?? .standard }
}

// MARK: - Models

/// One amount you set aside into Money+ to cover card spending.
struct Deposit: Codable, Identifiable, Hashable {
    var id = UUID()
    var amount: Double
    var date: Date
    var note: String = ""
}

/// A statement you have paid off. Kept so lifetime savings survive a reset.
struct ClosedCycle: Codable, Identifiable, Hashable {
    var id = UUID()
    var closedOn: Date
    var parked: Double
    var cashback: Double
    var interest: Double
    var saved: Double { cashback + interest }
}

struct LedgerSettings: Codable, Hashable {
    /// Maybank FC Barcelona cashback on the statement value. 1% = 0.01.
    var cashbackRate: Double = 0.01
    /// Optional cap on cashback per statement, in RM. 0 means no cap.
    var cashbackCap: Double = 0
    /// Money+ yearly rate. 5% p.a. = 0.05.
    var interestRate: Double = 0.05
    /// Money+ pays the headline rate only on the first RM 10,000.
    var interestCap: Double = 10_000
    /// What you allow yourself to spend in a calendar month.
    var monthlyBudget: Double = 3_000
    /// Letters shown in the crest on the widget.
    var monogram: String = "R"
}

struct LedgerState: Codable, Hashable {
    var deposits: [Deposit] = []
    var cycleStart: Date = Calendar.current.startOfDay(for: .now)
    var dueDate: Date = Calendar.current.date(byAdding: .day, value: 25, to: .now) ?? .now
    var history: [ClosedCycle] = []
    var settings = LedgerSettings()

    var lifetimeSaved: Double { history.reduce(0) { $0 + $1.saved } }
}

// MARK: - Store

enum LedgerStore {
    private static let key = "ledger.state.v1"

    static func load() -> LedgerState {
        guard let data = AppGroup.defaults.data(forKey: key),
              let state = try? JSONDecoder().decode(LedgerState.self, from: data)
        else { return LedgerState() }
        return state
    }

    static func save(_ state: LedgerState) {
        if let data = try? JSONEncoder().encode(state) {
            AppGroup.defaults.set(data, forKey: key)
        }
        WidgetCenter.shared.reloadAllTimelines()
    }
}

// MARK: - Calculations

struct LedgerSummary: Hashable {
    var parked: Double            // total set aside in Money+ this cycle
    var cashback: Double          // card cashback on that amount
    var interestToDate: Double    // Money+ interest earned so far
    var interestByDue: Double     // Money+ interest if left until the due date
    var dueDate: Date
    var daysToDue: Int

    var monthBudget: Double
    var monthSpent: Double
    var daysLeftInMonth: Int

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
        parked: 938.84, cashback: 9.39, interestToDate: 2.06, interestByDue: 3.86,
        dueDate: Calendar.current.date(byAdding: .day, value: 14, to: .now) ?? .now, daysToDue: 14,
        monthBudget: 3_000, monthSpent: 938.84, daysLeftInMonth: 16,
        lifetimeSaved: 42.74, monogram: "R")
}

enum LedgerMath {
    static func summary(_ s: LedgerState, now: Date = .now) -> LedgerSummary {
        let cal = Calendar.current
        let cfg = s.settings
        let parked = s.deposits.reduce(0) { $0 + $1.amount }

        var cashback = parked * cfg.cashbackRate
        if cfg.cashbackCap > 0 { cashback = min(cashback, cfg.cashbackCap) }

        let toDate = interest(s.deposits, until: now, rate: cfg.interestRate, cap: cfg.interestCap)
        // Include the due date's own 2pm credit, if it is a business day.
        let dueCutoff = MoneyPlus.cutoff(on: MoneyPlus.calendar.startOfDay(for: s.dueDate))
        let byDue = interest(s.deposits, until: max(dueCutoff, now), rate: cfg.interestRate, cap: cfg.interestCap)

        let today = cal.startOfDay(for: now)
        let daysToDue = max(cal.dateComponents([.day], from: today, to: cal.startOfDay(for: s.dueDate)).day ?? 0, 0)

        let month = cal.dateInterval(of: .month, for: now)
        let monthSpent = s.deposits
            .filter { month?.contains($0.date) ?? false }
            .reduce(0) { $0 + $1.amount }
        let monthEnd = month?.end ?? now
        // Count today as a day you can still spend.
        let daysLeft = max(cal.dateComponents([.day], from: today, to: monthEnd).day ?? 0, 1)

        return LedgerSummary(
            parked: parked, cashback: cashback,
            interestToDate: toDate, interestByDue: byDue,
            dueDate: s.dueDate, daysToDue: daysToDue,
            monthBudget: cfg.monthlyBudget, monthSpent: monthSpent, daysLeftInMonth: daysLeft,
            lifetimeSaved: s.lifetimeSaved, monogram: cfg.monogram)
    }

    /// Money+ interest credited up to `end`, following Shopee's posting rule:
    /// at 2pm MYT on each business day, the balance held at that moment earns
    /// rate/365 for every calendar day since the previous business day's cutoff
    /// (so Monday's credit also pays the weekend, and any public holiday before it).
    /// Matches Shopee: RM413.80 (Sat 21:43) + RM524.68 (Mon 09:59) earned 4 days on
    /// the full balance in Monday 14 Dec's credit (Fri 11 Dec was a holiday), then 1 day on Tuesday.
    static func interest(_ deposits: [Deposit], until end: Date, rate: Double, cap: Double) -> Double {
        let cal = MoneyPlus.calendar
        guard let first = deposits.map(\.date).min() else { return 0 }
        var day = cal.startOfDay(for: first)
        // The business day before the first deposit's day is where the first credit's span starts.
        var previous = MoneyPlus.previousBusinessDay(before: day)
        var total = 0.0
        while MoneyPlus.cutoff(on: day) <= end {
            if MoneyPlus.isBusinessDay(day) {
                let cutoff = MoneyPlus.cutoff(on: day)
                let balance = deposits
                    .filter { $0.date < cutoff }
                    .reduce(0) { $0 + $1.amount }
                let days = cal.dateComponents([.day], from: previous, to: day).day ?? 1
                total += min(balance, cap) * rate / 365 * Double(days)
                previous = day
            }
            guard let next = cal.date(byAdding: .day, value: 1, to: day) else { break }
            day = next
        }
        return total
    }

    /// "Statement paid": bank this cycle's savings into history and start fresh.
    static func closeCycle(_ s: inout LedgerState, now: Date = .now) {
        let sum = summary(s, now: now)
        if sum.parked > 0 {
            s.history.insert(ClosedCycle(closedOn: now, parked: sum.parked,
                                         cashback: sum.cashback, interest: sum.interestToDate), at: 0)
        }
        s.deposits.removeAll()
        s.cycleStart = Calendar.current.startOfDay(for: now)
        s.dueDate = Calendar.current.date(byAdding: .month, value: 1, to: s.dueDate) ?? now
    }
}

// MARK: - Money+ business calendar

/// Shopee Money+ processes on Malaysian business days, with a 2pm MYT cutoff.
enum MoneyPlus {
    /// Gregorian calendar fixed to Malaysia time, whatever time zone the phone is in.
    static let calendar: Calendar = {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "Asia/Kuala_Lumpur") ?? .current
        return c
    }()

    static let cutoffHour = 14

    /// Weekday holidays with no processing (year, month, day). Weekends are handled automatically.
    /// 2026-12-11 is confirmed by Shopee's 14 Dec posting covering 4 days.
    /// Add future public holidays here as they come up.
    static let holidays: Set<[Int]> = [
        [2026, 12, 11],   // Sultan of Selangor's Birthday
        [2026, 12, 25],   // Christmas Day
        [2027, 1, 1],     // New Year's Day
    ]

    /// 2pm MYT on the given day.
    static func cutoff(on day: Date) -> Date {
        calendar.date(bySettingHour: cutoffHour, minute: 0, second: 0, of: day) ?? day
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
}
