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

extension LedgerColor {
    /// Main shade: icons in the app, and the top-left of the widget background.
    var color: Color {
        switch self {
        case .navy: Ledger.navy
        case .green: Ledger.green
        case .claret: Ledger.claret
        case .charcoal: Color(red: 0.165, green: 0.165, blue: 0.180)   // #2A2A2E
        case .tobacco: Color(red: 0.322, green: 0.212, blue: 0.125)    // #523620
        case .sapphire: Color(red: 0.122, green: 0.227, blue: 0.510)   // #1F3A82
        case .slate: Color(red: 0.231, green: 0.290, blue: 0.353)      // #3B4A5A
        case .teal: Color(red: 0.118, green: 0.302, blue: 0.310)       // #1E4D4F
        case .emerald: Color(red: 0.114, green: 0.361, blue: 0.275)    // #1D5C46
        case .olive: Color(red: 0.294, green: 0.325, blue: 0.125)      // #4B5320
        case .ochre: Color(red: 0.478, green: 0.353, blue: 0.071)      // #7A5A12
        case .terracotta: Color(red: 0.541, green: 0.231, blue: 0.118) // #8A3B1E
        case .plum: Color(red: 0.290, green: 0.145, blue: 0.271)       // #4A2545
        }
    }

    /// Lighter shade that stays visible on the dark widget, used for pocket bars.
    var light: Color {
        switch self {
        case .navy: Color(red: 0.50, green: 0.62, blue: 0.85)
        case .green: Color(red: 0.45, green: 0.72, blue: 0.55)
        case .claret: Color(red: 0.88, green: 0.47, blue: 0.53)
        case .charcoal: Color(red: 0.78, green: 0.78, blue: 0.80)
        case .tobacco: Color(red: 0.84, green: 0.64, blue: 0.42)
        case .sapphire: Color(red: 0.55, green: 0.68, blue: 0.98)
        case .slate: Color(red: 0.70, green: 0.78, blue: 0.86)
        case .teal: Color(red: 0.45, green: 0.78, blue: 0.78)
        case .emerald: Color(red: 0.45, green: 0.85, blue: 0.66)
        case .olive: Color(red: 0.78, green: 0.82, blue: 0.50)
        case .ochre: Color(red: 0.92, green: 0.78, blue: 0.42)
        case .terracotta: Color(red: 0.95, green: 0.62, blue: 0.48)
        case .plum: Color(red: 0.80, green: 0.60, blue: 0.78)
        }
    }

    /// Darker shade for the bottom-right of the widget background.
    var deep: Color {
        switch self {
        case .navy: Ledger.navyDeep
        case .green: Color(red: 0.067, green: 0.141, blue: 0.106)      // #11241B
        case .claret: Color(red: 0.255, green: 0.063, blue: 0.098)     // #411019
        case .charcoal: Color(red: 0.086, green: 0.086, blue: 0.098)   // #161619
        case .tobacco: Color(red: 0.192, green: 0.122, blue: 0.067)    // #311F11
        case .sapphire: Color(red: 0.063, green: 0.125, blue: 0.310)   // #10204F
        case .slate: Color(red: 0.122, green: 0.157, blue: 0.200)      // #1F2833
        case .teal: Color(red: 0.063, green: 0.169, blue: 0.173)       // #102B2C
        case .emerald: Color(red: 0.055, green: 0.196, blue: 0.149)    // #0E3226
        case .olive: Color(red: 0.165, green: 0.184, blue: 0.063)      // #2A2F10
        case .ochre: Color(red: 0.275, green: 0.200, blue: 0.027)      // #463307
        case .terracotta: Color(red: 0.302, green: 0.122, blue: 0.059) // #4D1F0F
        case .plum: Color(red: 0.165, green: 0.078, blue: 0.153)       // #2A1427
        }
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

/// Pinstriped ground used by the widget and the app header. Navy unless a single
/// card/account with its own theme colour is shown.
struct LedgerBackground: View {
    var tint: LedgerColor? = nil
    var body: some View {
        let c = tint ?? .navy
        ZStack {
            LinearGradient(colors: [c.color, c.deep], startPoint: .topLeading, endPoint: .bottomTrailing)
            Pinstripes().stroke(Ledger.ivory.opacity(0.045), lineWidth: 0.5)
        }
    }
}

struct DoubleRule: View {
    var inset: CGFloat = 7
    var body: some View {
        // ContainerRelativeShape follows the corner of whatever contains it (the widget's own
        // corner, or the card's `.containerShape` in the app), so each inset rule stays
        // concentric with the outer edge instead of using its own fixed radius.
        ZStack {
            ContainerRelativeShape().inset(by: inset)
                .stroke(Ledger.gold.opacity(0.75), lineWidth: 0.8)
            ContainerRelativeShape().inset(by: inset + 3)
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
                    // A single card or account shows its own SF Symbol; the combined view shows the crest.
                    if let symbol = s.symbol {
                        AnimatedSymbol(name: symbol, trigger: s.savedByDue)
                            .font(.system(size: 9, weight: .semibold))
                            .foregroundStyle(Ledger.goldLight)
                    } else {
                        Crest(monogram: s.monogram, size: 9)
                    }
                    Text(s.title).font(Ledger.label(8)).tracking(1.2)
                        .foregroundStyle(Ledger.goldLight).lineLimit(1)
                }
                Spacer(minLength: 2)
                caption("Effective savings · by \(dueText)", symbol: "calendar", trigger: s.dueDate)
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
                caption(s.parkedLabel, symbol: "banknote", trigger: s.parked)
                Text(RM.string(s.parked)).font(Ledger.serif(15, .medium))
                    .foregroundStyle(Ledger.ivory).lineLimit(1).minimumScaleFactor(0.7)

                Spacer(minLength: 4)

                caption("Left to spend · \(monthText)", symbol: "cart", trigger: s.monthSpent)
                Text(RM.short(s.monthRemaining)).font(Ledger.serif(15, .medium))
                    .foregroundStyle(s.monthRemaining < 0 ? Color(red: 0.85, green: 0.45, blue: 0.45) : Ledger.ivory)
                    .lineLimit(1).minimumScaleFactor(0.7)
                BudgetBar(used: s.budgetUsed)
                if s.pockets.count > 1 {
                    PocketBars(pockets: Array(s.pockets.prefix(4)))
                }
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

    /// Small-caps caption with a gold SF Symbol that animates when `trigger` changes (app only).
    private func caption(_ text: String, symbol: String, trigger: some Equatable) -> some View {
        HStack(spacing: 3) {
            Image(systemName: symbol)
                .font(.system(size: 7.5, weight: .semibold)).foregroundStyle(Ledger.goldLight)
                .funSymbol(symbol, trigger: trigger)
            Text(text)
        }
        .font(Ledger.label()).tracking(0.8)
        .foregroundStyle(Ledger.ivory.opacity(0.65))
        .lineLimit(1).minimumScaleFactor(0.7)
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

// MARK: - Symbol motion

extension EnvironmentValues {
    /// Whether SF Symbols animate. Off by default, so the widget always stays still;
    /// the app turns it on from Settings (and keeps it off under Reduce Motion).
    @Entry var symbolMotion: Bool = false
}

/// Each symbol's "personality" for the quick one-shot effects on plain Images
/// (toolbar buttons, captions). Icons shown with `AnimatedSymbol` act out a full `Choreo` instead.
enum SymbolMood {
    case bounce, wiggle, rotate, breathe

    init(_ name: String) {
        let spins = ["soccerball", "basketball", "tennisball", "football", "globe", "atom", "gearshape",
                     "arrow.triangle.2.circlepath", "sun.max", "hourglass", "clock"]
        let wiggles = ["creditcard", "wallet", "giftcard", "cart", "basket", "bag", "gift", "airplane", "car",
                       "bus", "tram", "bicycle", "fuelpump", "gamecontroller", "trophy", "crown", "party.popper",
                       "tshirt", "pawprint", "bell", "phone", "takeoutbag", "popcorn", "music.note", "plus"]
        let breathes = ["heart", "leaf", "flame", "sparkle", "star", "moon", "drop", "lock", "shield",
                        "diamond", "seal", "lightbulb", "bolt"]
        if spins.contains(where: name.hasPrefix) { self = .rotate }
        else if wiggles.contains(where: name.hasPrefix) { self = .wiggle }
        else if breathes.contains(where: name.hasPrefix) { self = .breathe }
        else { self = .bounce }
    }
}

/// The two tones an icon is painted in: the theme colour fills the shapes, and a lighter
/// second tone draws the rims and the details (a coin's $, confetti, wind).
struct SymbolColors {
    var fill: Color
    var accent: Color
}

extension LedgerColor {
    /// The second tone: a lighter shade of the theme colour (same hue, lifted in lightness), so each icon
    /// reads as one colour family. Navy keeps antique gold, the app's signature pairing.
    var accent: Color {
        switch self {
        case .navy: Ledger.gold        // the house pairing: navy & antique gold
        case .sapphire: Color(red: 0.39, green: 0.50, blue: 0.82)
        case .slate: Color(red: 0.50, green: 0.59, blue: 0.68)
        case .teal: Color(red: 0.34, green: 0.73, blue: 0.75)
        case .green: Color(red: 0.37, green: 0.67, blue: 0.52)
        case .emerald: Color(red: 0.33, green: 0.79, blue: 0.63)
        case .olive: Color(red: 0.69, green: 0.75, blue: 0.35)
        case .ochre: Color(red: 0.81, green: 0.67, blue: 0.35)
        case .tobacco: Color(red: 0.75, green: 0.53, blue: 0.35)
        case .terracotta: Color(red: 0.82, green: 0.51, blue: 0.40)
        case .claret: Color(red: 0.81, green: 0.34, blue: 0.42)
        case .plum: Color(red: 0.70, green: 0.39, blue: 0.66)
        case .charcoal: Color(red: 0.50, green: 0.50, blue: 0.54)
        }
    }

    /// The theme colour as the fill, with its lighter shade as the second tone.
    var palette: SymbolColors { SymbolColors(fill: color, accent: accent) }
}

/// Plays the symbol's personality animation each time `trigger` changes.
struct FunSymbolEffect<Trigger: Equatable>: ViewModifier {
    let symbol: String
    let trigger: Trigger
    @Environment(\.symbolMotion) private var motion

    func body(content: Content) -> some View {
        if !motion {
            content
        } else if #available(iOS 18.0, *) {
            switch SymbolMood(symbol) {
            case .wiggle: content.symbolEffect(.wiggle, value: trigger)
            case .rotate: content.symbolEffect(.rotate, value: trigger)
            case .breathe: content.symbolEffect(.breathe, value: trigger)
            case .bounce: content.symbolEffect(.bounce, value: trigger)
            }
        } else {
            content.symbolEffect(.bounce, value: trigger)
        }
    }
}

extension View {
    /// Animates this SF Symbol in its own style whenever `trigger` changes.
    func funSymbol(_ symbol: String, trigger: some Equatable) -> some View {
        modifier(FunSymbolEffect(symbol: symbol, trigger: trigger))
    }
}

/// An SF Symbol that acts out its little story (see `Choreo`) shortly after it appears
/// (staggered by `delay`), and again whenever `trigger` changes.
struct AnimatedSymbol<Trigger: Equatable>: View {
    let name: String
    var trigger: Trigger
    var delay: Double = 0.25
    /// Fill and accent (see `LedgerColor.palette`); nil keeps the surrounding foreground style.
    var palette: SymbolColors? = nil
    /// Whether to play once on appearing.
    var greets = true
    @State private var greeted = 0
    @Environment(\.symbolMotion) private var motion

    var body: some View {
        ChoreographedSymbol(name: name, palette: palette, play: Pair(greeted, trigger))
            .task(id: motion) {
                guard motion, greets else { return }
                try? await Task.sleep(for: .seconds(delay))
                greeted += 1
            }
    }

    private struct Pair: Equatable {
        let a: Int, b: Trigger
        init(_ a: Int, _ b: Trigger) { self.a = a; self.b = b }
    }
}

// MARK: - Choreography

/// Which of the symbol's colours a part is painted in.
enum Tone: Sendable {
    /// The theme colour: the body of the icon.
    case fill
    /// The lighter second tone: rims and details (coins' $, confetti, wind).
    case accent
}

/// How a part enters (or, for flourishes, passes through) the icon.
enum Move: Sendable {
    /// Traced on like a pen stroke (iOS 26 draw data; earlier iOS wipes it on from the left).
    case draw
    /// Fades in, e.g. a fill flooding in behind its outline.
    case fade
    /// Falls from above and lands with a bounce.
    case drop
    /// Comes up from below.
    case rise
    /// Slides in from the leading or trailing side.
    case slide(Edge)
    /// Arrives from an offset (in icon sizes), slowing as it comes in.
    case arrive(CGSize)
    /// Bursts out from a point.
    case pop(UnitPoint)
    /// Stretches out from an edge: bars growing, a book opening.
    case grow(UnitPoint)
    /// A ribbon pulled tight: stretches out, wobbles, settles.
    case tie
    /// Rolls in from a side, spinning.
    case roll(Edge)
    /// Spins into place.
    case spin
    /// A coin flip.
    case flip
    /// Pressed down like a seal.
    case stamp
    /// Tossed up spinning and caught.
    case toss
    /// Shows up small, a door-shutting thunk, then drives at you.
    case drive
    /// Shows up briefly then makes way: frames of a slideshow.
    case cameo
    /// A flourish that flies from one offset to another (in icon sizes) with a spin, then fades.
    case fly(from: CGSize, to: CGSize, spin: Double)
    // Finales: played on the finished icon as a whole.
    case beat, swing, shake, flicker
}

/// A little animated story for one icon: parts that come on one after another, plus flourishes.
struct Choreo {
    enum Source {
        /// The whole icon.
        case icon
        /// The outline (non-.fill) version of the icon.
        case outline
        /// One palette layer of the icon (0 primary, 1 secondary, 2 tertiary).
        case layer(Int)
        /// A rectangular slice of the icon, in unit coordinates.
        case region(CGRect)
        /// Some other symbol: confetti, wind, notes, slideshow frames.
        case symbol(String)
    }

    struct Part {
        var source: Source
        var move: Move
        var at: Double
        var duration: Double
        /// The colour role; nil means `.fill` for the icon itself and `.accent` for other symbols.
        var tone: Tone?
        /// Size relative to the icon (for flourishes).
        var size: CGFloat
        /// When set, the part fades away from this time on, and is gone at rest
        /// (an outline used only as scaffolding while the icon draws itself).
        var leaves: Double? = nil
    }

    var parts: [Part]
    var finale: Part?

    /// When the last part settles.
    var length: Double {
        (parts + [finale].compactMap { $0 }).map { max($0.at + $0.duration, ($0.leaves ?? 0) + PartView.leaveTime) }.max() ?? 0
    }

    init(_ parts: [Part], finale: (Move, at: Double, duration: Double)? = nil) {
        self.parts = parts
        self.finale = finale.map { Part(source: .icon, move: $0.0, at: $0.at, duration: $0.duration, tone: nil, size: 1) }
    }
}

/// Short-hand for building a part.
private func part(_ source: Choreo.Source, _ move: Move, at: Double, for duration: Double = 0.6,
                  tone: Tone? = nil, size: CGFloat = 1) -> Choreo.Part {
    Choreo.Part(source: source, move: move, at: at, duration: duration, tone: tone, size: size)
}

private func rect(_ x: Double, _ y: Double, _ w: Double, _ h: Double) -> Choreo.Source {
    .region(CGRect(x: x, y: y, width: w, height: h))
}

extension Choreo {
    /// The story for a symbol: hand-made for the app's own icons, generic for anything else.
    static func of(_ name: String) -> Choreo {
        var choreo = library[name] ?? (name.hasSuffix(".fill") ? outlineThenFill() : Choreo([part(.icon, .draw, at: 0.05, for: 1)]))
        if solid.contains(name) {
            // Same story, but the icon finishes as the plain filled symbol in the theme colour, cut-outs
            // and all. Its outline is only scaffolding: it fades away once everything else has landed.
            // Flourishes (wind, sparkles, steam) keep the second tone.
            let settled = choreo.parts.filter {
                if case .outline = $0.source { return false }
                if case .symbol = $0.source { return false }
                return true
            }.map { $0.at + $0.duration }.max() ?? 0
            for i in choreo.parts.indices {
                switch choreo.parts[i].source {
                case .symbol: continue
                case .outline: choreo.parts[i].leaves = settled
                default: break
                }
                choreo.parts[i].tone = .fill
            }
        }
        return choreo
    }

    /// Icons that look best in one colour. They have lots of inner detail (windows, seams, dials,
    /// panels), and a second-tone outline on top of that detail just looks busy. Two tones are kept
    /// for clean silhouettes (heart, leaf, shield) and for icons with a clear body and detail
    /// (a coin and its $, a house and its bolt, a popper and its confetti).
    private static let solid: Set<String> = [
        "car.fill", "bus.fill", "tram.fill", "fuelpump.fill", "house.fill", "graduationcap.fill",
        "banknote.fill", "creditcard.fill", "wallet.pass.fill", "wallet.bifold.fill", "giftcard.fill",
        "gift.fill", "cart.fill", "basket.fill", "tray.fill", "tent.fill", "film.fill", "gamecontroller.fill",
        "clock.fill", "gearshape.fill", "globe.asia.australia.fill", "sun.max.fill", "tshirt.fill",
        "phone.fill", "chart.pie.fill", "trophy.fill", "basketball.fill", "tennisball.fill", "football.fill",
    ]

    /// Default for filled icons: the outline enters in the second tone (drawn by default), then the theme colour
    /// floods in over it. The outline sits *under* the fill, so at rest it shows only as a thin rim around the
    /// edge and never covers the icon's own cut-outs (windows, buttons, ribbons).
    static func outlineThenFill(_ move: Move = .draw, for duration: Double = 0.9,
                                extras: [Part] = [], finale: (Move, at: Double, duration: Double)? = nil) -> Choreo {
        let fillAt = 0.05 + duration * 0.85
        return Choreo([part(.outline, move, at: 0.05, for: duration, tone: .accent),
                       part(.icon, .fade, at: fillAt, for: 0.55, tone: .fill)] + extras,
                      finale: finale)
    }

    /// Wind streaks blowing past, for things on the move.
    private static func wind(at t: Double) -> [Part] {
        [part(.symbol("wind"), .fly(from: CGSize(width: 0.3, height: -0.25), to: CGSize(width: -1.1, height: -0.35), spin: 0), at: t, for: 0.7, size: 0.45),
         part(.symbol("wind"), .fly(from: CGSize(width: 0.4, height: 0.2), to: CGSize(width: -1.0, height: 0.3), spin: 0), at: t + 0.15, for: 0.7, size: 0.4)]
    }

    /// Gold sparkles springing off the top.
    private static func sparkles(at t: Double) -> [Part] {
        [part(.symbol("sparkle"), .fly(from: CGSize(width: -0.1, height: -0.2), to: CGSize(width: -0.75, height: -0.75), spin: 90), at: t, for: 0.8, size: 0.35),
         part(.symbol("sparkle"), .fly(from: CGSize(width: 0.1, height: -0.2), to: CGSize(width: 0.75, height: -0.8), spin: -90), at: t + 0.12, for: 0.8, size: 0.3)]
    }

    private static let library: [String: Choreo] = {
        // Vehicles: shut the door, drive at you with the wind rushing past, then the paint goes on.
        let drive = outlineThenFill(.drive, for: 1.5, extras: wind(at: 0.75))
        // Balls roll in, then fill in.
        let roll = outlineThenFill(.roll(.leading), for: 0.9)

        return [
            // MARK: Cards and money
            "creditcard.fill": outlineThenFill(.slide(.trailing), for: 0.7),
            "creditcard.circle.fill": Choreo([part(.layer(2), .pop(.center), at: 0.05, tone: .fill),
                                              part(.layer(0), .slide(.trailing), at: 0.8, for: 0.6, tone: .accent)]),
            "creditcard.and.123": Choreo([part(.layer(1), .slide(.leading), at: 0.05, tone: .fill),
                                          part(.layer(0), .fade, at: 0.8, for: 0.6, tone: .accent)]),     // numbers typed on
            "wallet.pass.fill": outlineThenFill(.rise, for: 0.7),
            "wallet.bifold.fill": outlineThenFill(.grow(.leading), for: 0.7),
            "giftcard.fill": outlineThenFill(.slide(.leading), for: 0.7, finale: (.shake, at: 1.4, duration: 0.4)),
            "banknote.fill": Choreo([part(.layer(0), .slide(.leading), at: 0.05, tone: .fill),
                                     part(.layer(1), .fade, at: 0.8, for: 0.5, tone: .accent)]),
            "dollarsign.circle.fill": Choreo([part(.layer(2), .flip, at: 0.05, for: 0.9, tone: .fill),     // the coin spins over
                                              part(.layer(0), .fade, at: 1.0, for: 0.5, tone: .accent)]),          // then the $ shows
            "star.circle.fill": Choreo([part(.layer(2), .flip, at: 0.05, for: 0.9, tone: .fill),
                                        part(.layer(0), .spin, at: 1.0, for: 0.6, tone: .accent)]),
            "percent": Choreo([part(.icon, .draw, at: 0.05, for: 1)]),
            "building.columns.fill": Choreo([part(rect(0, 0.82, 1, 0.18), .slide(.leading), at: 0.05, for: 0.5),  // steps
                                             part(rect(0, 0.3, 1, 0.52), .grow(.bottom), at: 0.5, for: 0.6),     // columns
                                             part(rect(0, 0, 1, 0.3), .drop, at: 1.05, for: 0.6)]), // roof
            "building.2.fill": Choreo([part(.layer(1), .grow(.bottom), at: 0.05, tone: .accent),    // the building behind
                                       part(.layer(0), .grow(.bottom), at: 0.65, tone: .fill)]),
            "chart.line.uptrend.xyaxis": Choreo([part(.layer(1), .draw, at: 0.05, for: 0.7, tone: .fill),     // the axes
                                                 part(.layer(0), .draw, at: 0.8, for: 0.9, tone: .accent)]),      // then the trend
            "chart.bar.fill": Choreo([part(rect(0, 0, 0.34, 1), .grow(.bottom), at: 0.05, for: 0.5),
                                      part(rect(0.34, 0, 0.33, 1), .grow(.bottom), at: 0.35, for: 0.5),
                                      part(rect(0.67, 0, 0.33, 1), .grow(.bottom), at: 0.65, for: 0.5)]),
            "chart.pie.fill": outlineThenFill(.draw, for: 0.9),

            // MARK: Safety and treasure
            "lock.fill": Choreo([part(rect(0, 0.43, 1, 0.57), .rise, at: 0.05),                       // the body
                                 part(rect(0, 0, 1, 0.43), .drop, at: 0.65)],           // the shackle snaps down
                                finale: (.shake, at: 1.25, duration: 0.3)),                            // click
            "lock.shield.fill": Choreo([part(.layer(2), .pop(.center), at: 0.05, tone: .fill),
                                        part(.layer(0), .drop, at: 0.8, tone: .accent)]),
            "shield.fill": outlineThenFill(.draw, for: 0.9),
            "crown.fill": outlineThenFill(.drop, for: 0.7, extras: sparkles(at: 1.1)),
            "trophy.fill": outlineThenFill(.rise, for: 0.7, extras: sparkles(at: 1.1)),
            "diamond.fill": outlineThenFill(.spin, for: 0.8, extras: sparkles(at: 1.1)),
            "seal.fill": outlineThenFill(.stamp, for: 0.6),
            "hourglass": Choreo([part(.layer(0), .draw, at: 0.05, for: 0.8, tone: .fill),           // the glass
                                 part(.layer(2), .fade, at: 0.9, for: 0.7, tone: .accent)]),                          // the sand runs in

            // MARK: Food and shopping
            "cup.and.saucer.fill": Choreo([part(rect(0, 0.74, 1, 0.26), .slide(.leading), at: 0.05), // the saucer
                                           part(rect(0, 0, 1, 0.74), .drop, at: 0.8),                   // then the cup on it
                                           part(.symbol("heat.waves"), .fly(from: CGSize(width: -0.1, height: -0.45), to: CGSize(width: -0.1, height: -0.95), spin: 0),
                                                at: 1.35, for: 1.0, size: 0.4)]),                       // a wisp of steam
            "fork.knife": Choreo([part(rect(0, 0, 0.5, 1), .slide(.leading), at: 0.05),
                                  part(rect(0.5, 0, 0.5, 1), .slide(.trailing), at: 0.55)]),
            "takeoutbag.and.cup.and.straw.fill": Choreo([part(.layer(1), .drop, at: 0.05, tone: .fill),
                                                         part(.layer(0), .slide(.trailing), at: 0.85, tone: .accent)]),
            "cart.fill": outlineThenFill(.arrive(CGSize(width: -1.2, height: 0)), for: 0.7, extras: [
                part(.symbol("bag.fill"), .fly(from: CGSize(width: 0.1, height: -1.1), to: CGSize(width: 0.1, height: -0.1), spin: 0), at: 0.75, for: 0.6, size: 0.4)]),
            "basket.fill": outlineThenFill(.arrive(CGSize(width: -1.2, height: 0)), for: 0.7, extras: [
                part(.symbol("carrot.fill"), .fly(from: CGSize(width: 0, height: -1.1), to: CGSize(width: 0, height: -0.1), spin: 40), at: 0.75, for: 0.6, size: 0.4)]),
            "bag.fill": outlineThenFill(.drop, for: 0.7, finale: (.swing, at: 1.3, duration: 0.8)),
            "birthday.cake.fill": Choreo([part(rect(0, 0.36, 1, 0.64), .rise, at: 0.05),             // the cake
                                          part(rect(0, 0, 1, 0.36), .grow(.bottom), at: 0.7, for: 0.4), // candles
                                          part(.symbol("flame.fill"), .fly(from: CGSize(width: 0, height: -0.6), to: CGSize(width: 0, height: -0.95), spin: 0),
                                               at: 1.1, for: 0.8, size: 0.3)]),                         // lit
            "popcorn.fill": Choreo([part(rect(0, 0.42, 1, 0.58), .rise, at: 0.05),                    // the box
                                    part(rect(0, 0, 1, 0.42), .pop(.bottom), at: 0.7, for: 0.5), // popping over the top
                                    part(.symbol("circle.fill"), .fly(from: CGSize(width: 0, height: -0.3), to: CGSize(width: -0.55, height: -0.95), spin: 0), at: 0.85, for: 0.7, size: 0.18),
                                    part(.symbol("circle.fill"), .fly(from: CGSize(width: 0, height: -0.3), to: CGSize(width: 0.5, height: -1.0), spin: 0), at: 0.95, for: 0.7, size: 0.2),
                                    part(.symbol("circle.fill"), .fly(from: CGSize(width: 0, height: -0.3), to: CGSize(width: 0.05, height: -1.15), spin: 0), at: 1.1, for: 0.7, size: 0.16)]),

            // MARK: Home and bills
            "house.fill": outlineThenFill(.draw, for: 0.9),
            "bolt.house.fill": Choreo([part(.layer(2), .rise, at: 0.05, tone: .fill),
                                       part(.layer(0), .pop(.center), at: 0.75, for: 0.4, tone: .accent)],
                                      finale: (.flicker, at: 1.2, duration: 0.5)),
            "lightbulb.fill": Choreo([part(.layer(1), .rise, at: 0.05, tone: .fill),                 // screw in the base
                                      part(.layer(0), .fade, at: 0.7, for: 0.5, tone: .accent)] + sparkles(at: 1.15)), // then it lights up
            "wifi": Choreo([part(.icon, .draw, at: 0.05, for: 1)]),
            "phone.fill": outlineThenFill(.draw, for: 0.8, finale: (.shake, at: 1.3, duration: 0.6)),     // ring ring
            "fuelpump.fill": outlineThenFill(.draw, for: 0.8, extras: [
                part(.symbol("drop.fill"), .fly(from: CGSize(width: 0.4, height: -0.1), to: CGSize(width: 0.4, height: 0.6), spin: 0), at: 1.2, for: 0.6, size: 0.3)]),
            "tray.fill": outlineThenFill(.drop, for: 0.7),

            // MARK: Getting around
            "car.fill": drive,
            "bus.fill": drive,
            "tram.fill": drive,
            "bicycle": Choreo([part(.icon, .arrive(CGSize(width: -1.3, height: 0)), at: 0.05, for: 0.8)] + wind(at: 0.2)),
            "airplane": Choreo([part(.icon, .arrive(CGSize(width: -1.2, height: 0.9)), at: 0.05, for: 0.9)] + wind(at: 0.25)),
            "figure.run": Choreo([part(.icon, .arrive(CGSize(width: -1.3, height: 0)), at: 0.05, for: 0.8)] + wind(at: 0.2)),

            // MARK: Leisure
            "beach.umbrella.fill": Choreo([part(rect(0, 0.45, 1, 0.55), .rise, at: 0.05), // plant the pole
                                           part(rect(0, 0, 1, 0.45), .tie, at: 0.65, for: 0.7)]),     // pop it open
            "tent.fill": outlineThenFill(.draw, for: 0.9),
            "mountain.2.fill": Choreo([part(.layer(1), .rise, at: 0.05, tone: .accent),             // the far peak
                                       part(.layer(0), .rise, at: 0.6, tone: .fill)]),
            "gift.fill": Choreo([part(rect(0, 0.4, 1, 0.6), .fade, at: 0.8, for: 0.5, tone: .fill),    // the box fills in
                                 part(.outline, .draw, at: 0.05, for: 0.9, tone: .accent),            // after the outline is drawn
                                 part(rect(0, 0, 1, 0.4), .tie, at: 1.3, for: 0.7)]),   // then the bow is tied on top
            "party.popper.fill": Choreo([part(.layer(1), .drop, at: 0.05, tone: .fill),              // the popper
                                         part(.layer(0), .pop(UnitPoint(x: 0.3, y: 0.75)), at: 0.75, for: 0.5, tone: .accent), // bang
                                         part(.symbol("circle.fill"), .fly(from: CGSize(width: 0, height: 0), to: CGSize(width: 0.65, height: -0.75), spin: 0), at: 0.8, for: 0.8, size: 0.16),
                                         part(.symbol("star.fill"), .fly(from: CGSize(width: 0, height: 0), to: CGSize(width: 0.95, height: -0.2), spin: 270), at: 0.85, for: 0.8, size: 0.22),
                                         part(.symbol("sparkle"), .fly(from: CGSize(width: 0, height: 0), to: CGSize(width: 0.2, height: -1.0), spin: -200), at: 0.9, for: 0.8, tone: .fill, size: 0.25),
                                         part(.symbol("triangle.fill"), .fly(from: CGSize(width: 0, height: 0), to: CGSize(width: 0.8, height: -0.6), spin: 360), at: 0.95, for: 0.8, tone: .fill, size: 0.16)]),
            "gamecontroller.fill": outlineThenFill(.draw, for: 0.8, finale: (.shake, at: 1.3, duration: 0.5)), // rumble
            "music.note": Choreo([part(.symbol("music.quarternote.3"), .cameo, at: 0.05, for: 0.65, tone: .fill),  // a little slideshow
                                  part(.symbol("music.note.list"), .cameo, at: 0.6, for: 0.65, tone: .fill),
                                  part(.icon, .pop(.center), at: 1.15, for: 0.5),                                   // ending on the note
                                  part(.symbol("music.note"), .fly(from: CGSize(width: -0.1, height: -0.2), to: CGSize(width: -0.7, height: -0.85), spin: -25), at: 1.25, for: 0.9, size: 0.45),
                                  part(.symbol("music.quarternote.3"), .fly(from: CGSize(width: 0.1, height: -0.2), to: CGSize(width: 0.7, height: -0.8), spin: 20), at: 1.4, for: 0.9, size: 0.4)]),
            "film.fill": outlineThenFill(.slide(.leading), for: 0.8),
            "book.fill": Choreo([part(rect(0, 0, 0.5, 1), .fade, at: 0.05, for: 0.4),                 // the left page
                                 part(rect(0.5, 0, 0.5, 1), .grow(.leading), at: 0.45, for: 0.6)]),    // the right page opens
            "graduationcap.fill": outlineThenFill(.toss, for: 1.0),
            "pawprint.fill": Choreo([part(rect(0, 0, 0.5, 1), .pop(.center), at: 0.05, for: 0.45),   // pad pad
                                     part(rect(0.5, 0, 0.5, 1), .pop(.center), at: 0.5, for: 0.45)]),
            "tshirt.fill": outlineThenFill(.drop, for: 0.7, finale: (.swing, at: 1.2, duration: 0.8)),

            // MARK: Health
            "heart.fill": outlineThenFill(.draw, for: 0.9, finale: (.beat, at: 1.4, duration: 0.8)),
            "cross.case.fill": Choreo([part(.layer(2), .drop, at: 0.05, tone: .fill),
                                       part(.layer(0), .pop(.center), at: 0.85, for: 0.45, tone: .accent)]),
            "pills.fill": Choreo([part(.layer(0), .drop, at: 0.05, tone: .fill),
                                  part(.layer(1), .roll(.trailing), at: 0.8, for: 0.7, tone: .accent)]),
            "dumbbell.fill": Choreo([part(rect(0.32, 0, 0.36, 1), .grow(.center), at: 0.05, for: 0.45), // the bar
                                     part(rect(0, 0, 0.32, 1), .slide(.leading), at: 0.5, for: 0.5),     // then the plates
                                     part(rect(0.68, 0, 0.32, 1), .slide(.trailing), at: 0.5, for: 0.5)]),

            // MARK: Nature and sky
            "leaf.fill": outlineThenFill(.draw, for: 0.9, finale: (.swing, at: 1.4, duration: 0.8)),
            "flame.fill": outlineThenFill(.draw, for: 0.8, finale: (.flicker, at: 1.3, duration: 0.7)),
            "bolt.fill": outlineThenFill(.draw, for: 0.6, finale: (.flicker, at: 1.1, duration: 0.5)),
            "drop.fill": outlineThenFill(.drop, for: 0.7, extras: [
                part(.symbol("circle.fill"), .fly(from: CGSize(width: -0.1, height: 0.35), to: CGSize(width: -0.6, height: 0.05), spin: 0), at: 0.6, for: 0.5, size: 0.14),
                part(.symbol("circle.fill"), .fly(from: CGSize(width: 0.1, height: 0.35), to: CGSize(width: 0.6, height: 0.05), spin: 0), at: 0.6, for: 0.5, size: 0.14)]),
            "moon.fill": outlineThenFill(.draw, for: 0.9),
            "moon.stars.fill": Choreo([part(.layer(0), .rise, at: 0.05, tone: .fill),
                                       part(.layer(1), .pop(.center), at: 0.75, for: 0.45, tone: .accent)]),
            "sun.max.fill": outlineThenFill(.spin, for: 0.9),
            "globe.asia.australia.fill": outlineThenFill(.spin, for: 0.9),
            "sparkles": Choreo([part(.icon, .draw, at: 0.05, for: 0.9)] + sparkles(at: 0.8)),

            // MARK: Sport
            "soccerball": Choreo([part(.icon, .roll(.leading), at: 0.05, for: 0.9)]),
            "basketball.fill": roll,
            "tennisball.fill": roll,
            "football.fill": Choreo([part(.icon, .toss, at: 0.05, for: 1)]),

            // MARK: Mechanics
            "atom": Choreo([part(.icon, .spin, at: 0.05, for: 0.9)]),
            "gearshape.fill": outlineThenFill(.spin, for: 0.9),
            "arrow.triangle.2.circlepath": Choreo([part(.icon, .spin, at: 0.05, for: 0.9)]),
            "clock.fill": outlineThenFill(.draw, for: 0.9),
        ]
    }()
}

/// Draws a symbol as its `Choreo` parts. At rest it shows the finished picture; each time `play`
/// changes it acts the story out once, driven by a timeline, then settles back to rest.
private struct ChoreographedSymbol<Play: Equatable>: View {
    let name: String
    let palette: SymbolColors?
    let play: Play
    @State private var started: Date?
    @Environment(\.symbolMotion) private var motion

    var body: some View {
        let choreo = Choreo.of(name)
        Group {
            if let started {
                TimelineView(.animation) { context in
                    stage(choreo, at: context.date.timeIntervalSince(started))
                }
            } else {
                stage(choreo, at: .infinity)
            }
        }
        .onChange(of: play) { if motion { started = .now } }
        .onChange(of: motion) { if !motion { started = nil } }
        .task(id: started) {
            // Back to the still picture once the story is over.
            guard started != nil else { return }
            try? await Task.sleep(for: .seconds(choreo.length + 0.1))
            if !Task.isCancelled { started = nil }
        }
    }

    private func stage(_ choreo: Choreo, at t: Double) -> some View {
        ZStack {
            // Invisible full icon that keeps the size steady while parts come and go.
            Image(systemName: name).hidden()
            ForEach(choreo.parts.indices, id: \.self) { i in
                PartView(name: name, part: choreo.parts[i], palette: palette, t: t)
            }
        }
        .modifier(PoseEffect(pose: choreo.finale.map { Pose.of($0.move, progress: ($0.at, $0.duration, t)) } ?? Pose()))
        .accessibilityElement(children: .ignore)
    }
}

/// Where a part is at one moment: offsets in icon sizes, plus scale, spin, fade and blur.
struct Pose: Sendable {
    var dx: CGFloat = 0, dy: CGFloat = 0
    var scaleX: CGFloat = 1, scaleY: CGFloat = 1
    var anchor: UnitPoint = .center
    var rotation: Double = 0
    var opacity: Double = 1
    var blur: CGFloat = 0
    /// How much of a drawn part is revealed from the left (iOS 25 and earlier).
    var reveal: CGFloat = 1
    /// Whether a drawn part is present yet (iOS 26 draws it on when it appears).
    var present = true

    // Easing curves.
    private static func out(_ x: Double) -> Double { 1 - pow(1 - x, 3) }
    private static func smooth(_ x: Double) -> Double { x * x * (3 - 2 * x) }
    /// Overshoots a little, then settles.
    private static func back(_ x: Double) -> Double {
        let c1 = 1.70158, c3 = c1 + 1
        return 1 + c3 * pow(x - 1, 3) + c1 * pow(x - 1, 2)
    }
    private static func bounce(_ x: Double) -> Double {
        let n = 7.5625, d = 2.75
        if x < 1 / d { return n * x * x }
        if x < 2 / d { let y = x - 1.5 / d; return n * y * y + 0.75 }
        if x < 2.5 / d { let y = x - 2.25 / d; return n * y * y + 0.9375 }
        let y = x - 2.625 / d; return n * y * y + 0.984375
    }

    /// The pose for `move`, `t` seconds into a story where the part starts at `at` and lasts `duration`.
    static func of(_ move: Move, progress: (at: Double, duration: Double, t: Double)) -> Pose {
        let raw = (progress.t - progress.at) / max(progress.duration, 0.01)
        let c = min(max(raw, 0), 1)
        let started = raw >= 0
        var p = Pose()
        let appear = started ? min(1, c * 4) : 0

        switch move {
        case .draw:
            p.present = started
            p.reveal = smooth(c)
            p.opacity = started ? 1 : 0
        case .fade:
            p.opacity = smooth(c)
            p.scaleX = 0.9 + 0.1 * out(c); p.scaleY = p.scaleX
        case .drop:
            p.dy = -(1 - bounce(c)) * 1.1
            p.opacity = appear
        case .rise:
            p.dy = (1 - back(c)) * 0.8
            p.opacity = appear
        case .slide(let edge):
            p.dx = (edge == .leading ? -1 : 1) * (1 - back(c)) * 1.2
            p.opacity = appear
        case .arrive(let from):
            let e = out(c)
            p.dx = from.width * (1 - e); p.dy = from.height * (1 - e)
            p.opacity = appear
        case .pop(let anchor):
            p.scaleX = back(c); p.scaleY = p.scaleX
            p.anchor = anchor
            p.opacity = appear
        case .grow(let anchor):
            if anchor == .bottom || anchor == .top { p.scaleY = max(back(c), 0.001) }
            else { p.scaleX = max(back(c), 0.001) }
            p.anchor = anchor
            p.opacity = started ? 1 : 0
        case .tie:
            p.scaleX = max(back(c), 0.001)
            p.scaleY = 0.7 + 0.3 * out(c)
            p.rotation = sin(c * .pi * 3) * (1 - c) * 14
            p.opacity = appear
        case .roll(let edge):
            let sign: Double = edge == .leading ? -1 : 1
            let e = out(c)
            p.dx = sign * (1 - e) * 1.4
            p.rotation = sign * (1 - e) * 360
            p.opacity = appear
        case .spin:
            p.rotation = (1 - out(c)) * -270
            p.scaleX = 0.3 + 0.7 * back(c); p.scaleY = p.scaleX
            p.opacity = appear
        case .flip:
            p.scaleX = cos((1 - out(c)) * .pi * 4)
            p.opacity = appear
        case .stamp:
            p.scaleX = 1 + (1 - bounce(c)) * 0.8; p.scaleY = p.scaleX
            p.opacity = appear
        case .toss:
            p.dy = -sin(c * .pi) * 0.9
            p.rotation = (1 - out(c)) * -360
            p.opacity = appear
        case .drive:
            // 0–20%: appears small, far away. 20–40%: the door shuts (a squash and a shudder).
            // 40–100%: drives at you, a little blurred with speed, and settles on its springs.
            p.opacity = started ? min(1, c / 0.2) : 0
            if c < 0.4 {
                p.scaleX = 0.5; p.scaleY = 0.5
                if c > 0.2 {
                    let q = (c - 0.2) / 0.2
                    p.scaleX = 0.5 * (1 - 0.12 * sin(q * .pi))
                    p.dx = sin(q * .pi * 4) * (1 - q) * 0.05
                    p.rotation = sin(q * .pi * 3) * (1 - q) * 4
                }
            } else {
                let q = (c - 0.4) / 0.6
                p.scaleX = 0.5 + 0.5 * back(q); p.scaleY = p.scaleX
                p.blur = (1 - out(q)) * 1.5
                p.dy = (1 - out(q)) * -0.15
            }
        case .cameo:
            guard started, raw < 1 else { p.opacity = 0; break }
            if c < 0.3 { p.scaleX = back(c / 0.3); p.scaleY = p.scaleX; p.opacity = min(1, c / 0.1) }
            else if c > 0.7 { let q = (c - 0.7) / 0.3; p.opacity = 1 - q; p.dy = -0.3 * q; p.scaleX = 1 - 0.3 * q; p.scaleY = p.scaleX }
        case .fly(let from, let to, let spin):
            guard started, raw < 1 else { p.opacity = 0; break }
            let e = out(c)
            p.dx = from.width + (to.width - from.width) * e
            p.dy = from.height + (to.height - from.height) * e
            p.rotation = spin * c
            p.scaleX = 0.4 + 0.6 * out(min(c * 2, 1)); p.scaleY = p.scaleX
            p.opacity = c < 0.65 ? min(1, c * 6) : 1 - (c - 0.65) / 0.35
        case .beat:
            guard started, raw < 1 else { break }
            p.scaleX = 1 + 0.16 * abs(sin(c * .pi * 2)) * (1 - c * 0.4); p.scaleY = p.scaleX
        case .swing:
            guard started, raw < 1 else { break }
            p.anchor = .top
            p.rotation = sin(c * .pi * 4) * (1 - c) * 14
        case .shake:
            guard started, raw < 1 else { break }
            p.dx = sin(c * .pi * 10) * (1 - c) * 0.06
            p.rotation = sin(c * .pi * 8) * (1 - c) * 7
        case .flicker:
            guard started, raw < 1 else { break }
            p.anchor = .bottom
            p.scaleY = 1 + 0.12 * sin(c * .pi * 6) * (1 - c)
            p.opacity = 0.8 + 0.2 * cos(c * .pi * 8)
        }
        return p
    }
}

/// Applies a pose. Offsets are measured in the view's own size, so they scale with the icon.
private struct PoseEffect: ViewModifier {
    var pose: Pose
    func body(content: Content) -> some View {
        let dx = pose.dx, dy = pose.dy
        content
            .scaleEffect(x: pose.scaleX, y: pose.scaleY, anchor: pose.anchor)
            .rotationEffect(.degrees(pose.rotation), anchor: pose.anchor)
            .blur(radius: pose.blur)
            .opacity(pose.opacity)
            .visualEffect { view, proxy in
                view.offset(x: dx * proxy.size.width, y: dy * proxy.size.height)
            }
    }
}

/// One part of a choreographed symbol at time `t`.
private struct PartView: View {
    let name: String
    let part: Choreo.Part
    let palette: SymbolColors?
    let t: Double

    /// How long a leaving part takes to fade away.
    static let leaveTime = 0.35

    var body: some View {
        let gone = part.leaves.map { min(max((t - $0) / Self.leaveTime, 0), 1) } ?? 0
        staged.opacity(1 - gone)
    }

    @ViewBuilder
    private var staged: some View {
        let pose = Pose.of(part.move, progress: (part.at, part.duration, t))
        if case .draw = part.move, #available(iOS 26.0, *) {
            // SF Symbols' own draw data traces the strokes in the order they'd be drawn by hand.
            // The part is inserted when its turn comes, and the insertion animates the draw-on.
            ZStack {
                if pose.present {
                    image.transition(.symbolEffect(.drawOn))
                }
            }
            .animation(.linear(duration: part.duration), value: pose.present)
        } else if case .draw = part.move {
            image.mask(alignment: .leading) {
                Rectangle().scaleEffect(x: max(pose.reveal, 0.001), anchor: .leading)
            }
            .opacity(pose.opacity)
        } else {
            image.modifier(PoseEffect(pose: pose))
        }
    }

    private func color(_ tone: Tone) -> AnyShapeStyle {
        guard let palette else { return AnyShapeStyle(.foreground) }
        return AnyShapeStyle(tone == .fill ? palette.fill : palette.accent)
    }

    @ViewBuilder
    private var image: some View {
        switch part.source {
        case .icon:
            Image(systemName: name).foregroundStyle(color(part.tone ?? .fill))
        case .outline:
            Image(systemName: name.hasSuffix(".fill") ? String(name.dropLast(5)) : name)
                .foregroundStyle(color(part.tone ?? .accent))
        case .layer(let layer):
            // Just one palette layer, in its role's colour; the other layers are painted clear.
            let paint = color(part.tone ?? .fill)
            let style: (Int) -> AnyShapeStyle = { slot in slot == layer ? paint : AnyShapeStyle(Color.clear) }
            Image(systemName: name).symbolRenderingMode(.palette)
                .foregroundStyle(style(0), style(1), style(2))
        case .region(let r):
            Image(systemName: name)
                .foregroundStyle(color(part.tone ?? .fill))
                .mask {
                GeometryReader { g in
                    Rectangle()
                        .frame(width: g.size.width * r.width, height: g.size.height * r.height)
                        .offset(x: g.size.width * r.minX, y: g.size.height * r.minY)
                }
            }
        case .symbol(let other):
            Image(systemName: other)
                .foregroundStyle(color(part.tone ?? .accent))
                .scaleEffect(part.size)
        }
    }
}

/// Grows a bar out from its leading edge when it first appears (app only; the widget stays still).
struct GrowIn: ViewModifier {
    var delay: Double = 0.2
    @Environment(\.symbolMotion) private var motion
    @State private var grown = false

    func body(content: Content) -> some View {
        content
            .scaleEffect(x: motion && !grown ? 0.001 : 1, anchor: .leading)
            .task(id: motion) {
                guard motion, !grown else { return }
                try? await Task.sleep(for: .seconds(delay))
                withAnimation(.spring(duration: 1.0, bounce: 0.15)) { grown = true }
            }
    }
}

/// A burst of gold money symbols flying out from the centre, for little wins
/// (adding a set-aside, paying a statement). Replays whenever `trigger` changes.
struct SymbolBurst: View {
    let trigger: Int
    @Environment(\.symbolMotion) private var motion

    var body: some View {
        ZStack {
            if motion && trigger > 0 {
                ForEach(0..<14, id: \.self) { i in
                    BurstParticle(index: i)
                }
                .id(trigger)   // new particles for each burst
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

private struct BurstParticle: View {
    let index: Int
    @State private var launched = false
    private static let symbols = ["banknote.fill", "sparkle", "star.fill", "dollarsign.circle.fill", "seal.fill", "sparkles"]

    var body: some View {
        // A fixed spread per particle: even angles with a little jitter, varied distance and spin.
        let angle = Double(index) / 14 * 2 * .pi + Double((index * 37) % 10) / 20
        let distance = 70.0 + Double((index * 53) % 60)
        let symbol = Self.symbols[index % Self.symbols.count]
        Image(systemName: symbol)
            .font(.system(size: CGFloat(10 + (index * 7) % 9), weight: .semibold))
            .foregroundStyle(index.isMultiple(of: 3) ? Ledger.ivory : Ledger.goldLight)
            .scaleEffect(launched ? 1 : 0.2)
            .rotationEffect(.degrees(launched ? Double((index * 47) % 180) - 90 : 0))
            .offset(x: launched ? cos(angle) * distance : 0,
                    y: launched ? sin(angle) * distance * 0.6 - 18 : 0)
            .opacity(launched ? 0 : 1)
            .onAppear {
                withAnimation(.spring(duration: 1.1, bounce: 0.25).delay(Double(index % 4) * 0.03)) { launched = true }
            }
    }
}

/// One thin bar per pocket, each in the pocket's colour, filled by how much of it is spent.
/// An overspent pocket turns claret.
struct PocketBars: View {
    var pockets: [PocketLine]
    var body: some View {
        HStack(spacing: 4) {
            ForEach(pockets) { p in
                HStack(spacing: 2) {
                    Image(systemName: p.symbol).font(.system(size: 5.5, weight: .bold))
                        .foregroundStyle((p.color ?? .navy).light)
                    GeometryReader { g in
                        ZStack(alignment: .leading) {
                            Capsule().fill(Ledger.ivory.opacity(0.12))
                            Capsule().fill(p.left < 0 ? Color(red: 0.85, green: 0.45, blue: 0.45) : (p.color ?? .navy).light)
                                .frame(width: max(g.size.width * p.used, 1.5))
                                .modifier(GrowIn(delay: 0.35))
                        }
                    }
                    .frame(height: 2.5)
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("\(p.name): \(RM.short(p.left)) left")
            }
        }
        .frame(height: 7)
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
                    .modifier(GrowIn(delay: 0.2))
            }
        }
        .frame(height: 3)
    }
}






