import SwiftUI

// Old-money palette: club navy, ivory card stock, antique gold, racing green, claret.
enum Ledger {
    static let navy     = Color(red: 0.078, green: 0.129, blue: 0.239)   // #14213D
    static let navyDeep = Color(red: 0.047, green: 0.086, blue: 0.169)   // #0C162B
    static let ivory    = Color(red: 0.961, green: 0.937, blue: 0.882)   // #F5EFE1
    static let parchment = Color(red: 0.925, green: 0.890, blue: 0.812)  // #ECE3CF
    static let gold     = Color(red: 0.690, green: 0.553, blue: 0.341)   // #B08D57
    static let goldLight = Color(red: 0.831, green: 0.718, blue: 0.494)  // #D4B77E
    static let green    = Color(red: 0.122, green: 0.231, blue: 0.176)   // #1F3B2D
    static let claret   = Color(red: 0.420, green: 0.118, blue: 0.165)   // #6B1E2A
    static let ink      = Color(red: 0.106, green: 0.106, blue: 0.118)

    static func serif(_ size: CGFloat, _ weight: Font.Weight = .regular) -> Font {
        .system(size: size, weight: weight, design: .serif)
    }
    /// Small-caps label, e.g. "SAVED THIS STATEMENT".
    static func label(_ size: CGFloat = 8.5) -> Font {
        .system(size: size, weight: .semibold, design: .serif).smallCaps()
    }
}

/// Fine vertical pinstripes, like a suiting fabric.
/// `nonisolated` because `Shape.path(in:)` may be called off the main actor, and the
/// app target defaults to main-actor isolation. (No-op in the widget target.)
nonisolated struct Pinstripes: Shape {
    var spacing: CGFloat = 7
    func path(in rect: CGRect) -> Path {
        var p = Path()
        var x = rect.minX + spacing / 2
        while x < rect.maxX {
            p.move(to: CGPoint(x: x, y: rect.minY))
            p.addLine(to: CGPoint(x: x, y: rect.maxY))
            x += spacing
        }
        return p
    }
}

/// Navy ground with pinstripes and a double gold rule, used by the widget and the app header.
struct LedgerBackground: View {
    var body: some View {
        ZStack {
            LinearGradient(colors: [Ledger.navy, Ledger.navyDeep], startPoint: .topLeading, endPoint: .bottomTrailing)
            Pinstripes().stroke(Ledger.ivory.opacity(0.045), lineWidth: 0.5)
        }
    }
}

struct DoubleRule: View {
    var inset: CGFloat = 7
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 14).inset(by: inset)
                .stroke(Ledger.gold.opacity(0.75), lineWidth: 0.8)
            RoundedRectangle(cornerRadius: 12).inset(by: inset + 3)
                .stroke(Ledger.gold.opacity(0.35), lineWidth: 0.5)
        }
    }
}

/// Laurel crest with the monogram.
struct Crest: View {
    var monogram: String
    var size: CGFloat = 11
    var body: some View {
        HStack(spacing: 1) {
            Image(systemName: "laurel.leading").font(.system(size: size))
            Text(monogram).font(Ledger.serif(size + 1, .semibold)).italic()
            Image(systemName: "laurel.trailing").font(.system(size: size))
        }
        .foregroundStyle(Ledger.goldLight)
    }
}

/// The medium (4×2) widget face. Also shown live at the top of the app.
struct LedgerCard: View {
    var s: LedgerSummary

    private var dueText: String {
        s.dueDate.formatted(.dateTime.day().month(.abbreviated))
    }
    private var monthText: String {
        Date.now.formatted(.dateTime.month(.abbreviated)).uppercased()
    }

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            // Left: what the strategy saves you.
            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 5) {
                    Crest(monogram: s.monogram, size: 9)
                    Text("The Ledger").font(Ledger.label(8)).tracking(1.2)
                        .foregroundStyle(Ledger.goldLight)
                }
                Spacer(minLength: 2)
                Text("Effective savings · by \(dueText)")
                    .font(Ledger.label()).tracking(0.8)
                    .foregroundStyle(Ledger.ivory.opacity(0.65))
                Text(RM.string(s.savedByDue))
                    .font(Ledger.serif(28, .medium))
                    .foregroundStyle(Ledger.ivory)
                    .minimumScaleFactor(0.6).lineLimit(1)
                    .contentTransition(.numericText())
                HStack(spacing: 6) {
                    pill("Cashback", RM.bare(s.cashback))
                    pill("Interest", RM.bare(s.interestByDue))
                }
                Text("\(RM.string(s.savedToDate)) banked so far · \(String(format: "%.2f", s.effectiveRate * 100))% return")
                    .font(Ledger.serif(8.5)).italic()
                    .foregroundStyle(Ledger.ivory.opacity(0.55))
                    .lineLimit(1).minimumScaleFactor(0.7)
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            Rectangle().fill(Ledger.gold.opacity(0.55)).frame(width: 0.6)
                .padding(.vertical, 2)

            // Right: the budgeting side.
            VStack(alignment: .leading, spacing: 3) {
                Text("Parked in Money+").font(Ledger.label()).tracking(0.8)
                    .foregroundStyle(Ledger.ivory.opacity(0.65))
                Text(RM.string(s.parked)).font(Ledger.serif(15, .medium))
                    .foregroundStyle(Ledger.ivory).lineLimit(1).minimumScaleFactor(0.7)

                Spacer(minLength: 4)

                Text("Left to spend · \(monthText)").font(Ledger.label()).tracking(0.8)
                    .foregroundStyle(Ledger.ivory.opacity(0.65))
                Text(RM.short(s.monthRemaining)).font(Ledger.serif(15, .medium))
                    .foregroundStyle(s.monthRemaining < 0 ? Color(red: 0.85, green: 0.45, blue: 0.45) : Ledger.ivory)
                    .lineLimit(1).minimumScaleFactor(0.7)
                BudgetBar(used: s.budgetUsed)
                Text("\(RM.short(s.dailyAllowance)) a day · \(s.daysLeftInMonth)d left")
                    .font(Ledger.serif(8.5)).italic()
                    .foregroundStyle(Ledger.ivory.opacity(0.55))
                    .lineLimit(1).minimumScaleFactor(0.7)
            }
            .frame(width: 112, alignment: .leading)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 15)
    }

    private func pill(_ title: String, _ value: String) -> some View {
        HStack(spacing: 3) {
            Text(title).font(Ledger.label(7.5)).foregroundStyle(Ledger.goldLight)
            Text(value).font(Ledger.serif(9.5, .medium)).foregroundStyle(Ledger.ivory)
        }
        .padding(.horizontal, 5).padding(.vertical, 2)
        .overlay(Capsule().stroke(Ledger.gold.opacity(0.5), lineWidth: 0.5))
    }
}

/// Thin gold bar showing how much of the month's budget is used.
struct BudgetBar: View {
    var used: Double
    var body: some View {
        GeometryReader { g in
            ZStack(alignment: .leading) {
                Capsule().fill(Ledger.ivory.opacity(0.12))
                Capsule().fill(used >= 1 ? Ledger.claret : Ledger.gold)
                    .frame(width: max(g.size.width * used, 2))
            }
        }
        .frame(height: 3)
    }
}
