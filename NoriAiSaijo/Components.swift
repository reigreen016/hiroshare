import SwiftUI

// MARK: - Formatting helpers

func hm(_ date: Date) -> String {
    let f = DateFormatter()
    f.dateFormat = "HH:mm"
    return f.string(from: date)
}

func dayLabel(_ date: Date, _ t: L10n) -> String {
    let cal = Calendar.current
    if cal.isDateInToday(date) { return t("today") }
    if cal.isDateInTomorrow(date) { return t("tomorrow") }
    if cal.isDateInYesterday(date) { return t("yesterday") }
    let f = DateFormatter()
    f.dateFormat = "M/d"
    return f.string(from: date)
}

func monthName(_ date: Date, _ lang: AppLanguage) -> String {
    let f = DateFormatter()
    f.locale = lang.locale
    f.setLocalizedDateFormatFromTemplate("MMMM")
    return f.string(from: date)
}

func kgString(_ value: Double) -> String {
    String(format: "%.2f kg", value)
}

func deadlineText(_ trip: Trip, _ now: Date, _ t: L10n) -> String {
    if trip.completedAt != nil || now >= trip.departure { return dayLabel(trip.departure, t) }
    let minutes = Int(trip.deadline.timeIntervalSince(now) / 60)
    if minutes < 0 { return t.f("deadline.at", hm(trip.deadline)) }
    if minutes <= 60 { return t.f("deadline.in", minutes) }
    return dayLabel(trip.departure, t) + " · " + t.f("deadline.at", hm(trip.deadline))
}

// MARK: - Theme (hiroshare green)

enum Theme {
    static func dynamic(light: (Double, Double, Double), dark: (Double, Double, Double)) -> Color {
        Color(uiColor: UIColor { traits in
            let c = traits.userInterfaceStyle == .dark ? dark : light
            return UIColor(red: c.0, green: c.1, blue: c.2, alpha: 1)
        })
    }
    /// Screen background
    static let background = dynamic(light: (0.925, 0.953, 0.933), dark: (0.067, 0.098, 0.082))
    /// Grouped row / card background
    static let card = dynamic(light: (1.0, 1.0, 1.0), dark: (0.118, 0.161, 0.137))
    /// Deep green hero card
    static let hero = dynamic(light: (0.145, 0.392, 0.282), dark: (0.149, 0.373, 0.278))
    /// Lime highlight used on the hero card
    static let lime = Color(red: 0.80, green: 0.91, blue: 0.62)
}

extension View {
    /// Green-tinted grouped background for List and Form.
    func themedList() -> some View {
        self
            .scrollContentBackground(.hidden)
            .background(Theme.background.ignoresSafeArea())
    }
}

/// App Store–style screen header: date above a large title, with the account button on the title row.
struct ScreenHeader: View {
    @Environment(AppStore.self) private var store
    let title: String
    var brand = false

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(todayString(store.now, store.language))
                .font(.footnote.weight(.semibold))
                .foregroundStyle(.secondary)
                .textCase(.uppercase)
            HStack(alignment: .center, spacing: 12) {
                if brand {
                    (Text("hiro").fontWeight(.bold) + Text("share").fontWeight(.regular).foregroundStyle(Color.accentColor))
                        .font(.largeTitle)
                        .accessibilityLabel("hiroshare")
                } else {
                    Text(title).font(.largeTitle.weight(.bold))
                }
                Spacer(minLength: 0)
                AccountButton()
            }
        }
        .accessibilityAddTraits(.isHeader)
        .listRowInsets(EdgeInsets(top: 12, leading: 4, bottom: 0, trailing: 4))
        .listRowBackground(Color.clear)
    }
}

func todayString(_ date: Date, _ lang: AppLanguage) -> String {
    let f = DateFormatter()
    f.locale = lang.locale
    f.setLocalizedDateFormatFromTemplate("MMMMdEEEE")
    return f.string(from: date)
}

struct BrandMark: View {
    var body: some View {
        HStack(spacing: 8) {
            Text("h")
                .font(.system(size: 18, weight: .bold, design: .serif))
                .italic()
                .foregroundStyle(.white)
                .frame(width: 28, height: 28)
                .background(Theme.hero, in: RoundedRectangle(cornerRadius: 7, style: .continuous))
            (Text("hiro").fontWeight(.bold) + Text("share").fontWeight(.regular))
                .font(.title3)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("hiroshare")
    }
}

// MARK: - Views

struct ToastView: View {
    let text: String
    var body: some View {
        Label(text, systemImage: "checkmark.circle.fill")
            .font(.subheadline.weight(.semibold))
            .symbolRenderingMode(.multicolor)
            .padding(.horizontal, 18)
            .padding(.vertical, 11)
            .background(.regularMaterial, in: Capsule())
            .shadow(color: .black.opacity(0.15), radius: 16, y: 6)
    }
}

struct Avatar: View {
    let account: Account
    var size: CGFloat = 40
    var body: some View {
        Text(account.initials)
            .font(.system(size: size * 0.38, weight: .semibold, design: .rounded))
            .foregroundStyle(.white)
            .frame(width: size, height: size)
            .background(account.color.gradient, in: Circle())
            .accessibilityHidden(true)
    }
}

struct StateBadge: View {
    @Environment(AppStore.self) private var store
    let state: TripState

    private var key: String {
        switch state {
        case .open: return "state.open"
        case .full: return "state.full"
        case .closed: return "state.closed"
        case .enRoute: return "state.enRoute"
        case .completed: return "state.completed"
        }
    }

    private var color: Color {
        switch state {
        case .open: return .green
        case .full: return .orange
        case .closed: return .gray
        case .enRoute: return .blue
        case .completed: return .teal
        }
    }

    var body: some View {
        Text(store.t(key))
            .font(.caption.weight(.semibold))
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .foregroundStyle(color)
            .background(color.opacity(0.15), in: Capsule())
    }
}

struct GiftRow: View {
    @Environment(AppStore.self) private var store
    let gift: Gift
    var body: some View {
        Label {
            VStack(alignment: .leading, spacing: 2) {
                Text(gift.item).font(.headline)
                Text(store.t("gift.\(gift.kind.rawValue)")).font(.footnote).foregroundStyle(.secondary)
            }
        } icon: {
            Image(systemName: gift.kind.symbol)
                .foregroundStyle(.white)
                .frame(width: 32, height: 32)
                .background(Color.pink, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
        }
    }
}

struct TripCard: View {
    @Environment(AppStore.self) private var store
    let trip: Trip

    var body: some View {
        let t = store.t
        let lang = store.language
        let driver = store.account(trip.driverID)
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                Text(hm(trip.departure)).font(.title2.weight(.bold)).monospacedDigit()
                Text("→ " + hm(trip.arrival)).font(.subheadline).foregroundStyle(.secondary).monospacedDigit()
                Spacer()
                StateBadge(state: trip.state(at: store.now))
            }
            Text(trip.stops.map { $0.name(lang) }.joined(separator: " › "))
                .font(.subheadline)
                .lineLimit(2)
            HStack(spacing: 8) {
                Avatar(account: driver, size: 24)
                Text(driver.name(lang)).font(.footnote)
                Spacer()
                Label(trip.gift.item, systemImage: trip.gift.kind.symbol)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
            HStack {
                Text(t.f("seats.left", trip.seatsLeft))
                Spacer()
                Text(deadlineText(trip, store.now, t))
            }
            .font(.caption)
            .foregroundStyle(.secondary)
        }
        .padding(.vertical, 4)
    }
}

/// Toolbar button for switching the demo account and the language.
struct AccountButton: View {
    @Environment(AppStore.self) private var store
    @State private var confirmReset = false

    var body: some View {
        @Bindable var store = store
        let t = store.t
        Menu {
            Section(t("account.switch")) {
                ForEach(store.accounts) { a in
                    Button {
                        store.switchTo(a.id)
                    } label: {
                        Label("\(a.name(store.language)) · \(t(a.role == .driver ? "role.driver" : "role.passenger"))",
                              systemImage: a.id == store.me.id ? "checkmark" : (a.role == .driver ? "steeringwheel" : "figure.wave"))
                    }
                }
            }
            Section(t("language")) {
                Picker(t("language"), selection: $store.language) {
                    ForEach(AppLanguage.allCases) { Text($0.label).tag($0) }
                }
            }
            Section {
                Button(t("settings.reset"), systemImage: "arrow.counterclockwise", role: .destructive) {
                    store.resetDemo()
                }
            }
        } label: {
            Avatar(account: store.me, size: 36)
                .overlay(Circle().stroke(Color.primary.opacity(0.08), lineWidth: 1))
                .contentShape(Circle())
        }
        .accessibilityLabel(t("account.switch"))
    }
}

// MARK: - Plant

/// A plant that grows with the CO2 you have saved this month (stages 0–5).
struct PlantView: View {
    let stage: Int

    var body: some View {
        Canvas { ctx, size in
            let w = size.width, h = size.height
            let potTop = h * 0.74
            // Pot
            var pot = Path()
            pot.move(to: CGPoint(x: w * 0.30, y: potTop))
            pot.addLine(to: CGPoint(x: w * 0.70, y: potTop))
            pot.addLine(to: CGPoint(x: w * 0.63, y: h * 0.98))
            pot.addLine(to: CGPoint(x: w * 0.37, y: h * 0.98))
            pot.closeSubpath()
            ctx.fill(pot, with: .color(Color(red: 0.80, green: 0.50, blue: 0.34)))
            ctx.fill(Path(roundedRect: CGRect(x: w * 0.27, y: potTop - h * 0.04, width: w * 0.46, height: h * 0.07), cornerRadius: 3),
                     with: .color(Color(red: 0.72, green: 0.43, blue: 0.29)))
            let leafColor = Color(red: 0.36, green: 0.68, blue: 0.36)
            let darkLeaf = Color(red: 0.22, green: 0.52, blue: 0.27)
            let base = potTop - h * 0.04

            if stage == 0 {
                ctx.fill(Path(ellipseIn: CGRect(x: w * 0.46, y: base - h * 0.05, width: w * 0.08, height: h * 0.06)),
                         with: .color(Color(red: 0.50, green: 0.35, blue: 0.20)))
                return
            }
            let heights: [CGFloat] = [0, 0.12, 0.22, 0.34, 0.46, 0.56]
            let stemH = heights[min(stage, 5)] * h
            var stem = Path()
            stem.move(to: CGPoint(x: w / 2, y: base))
            stem.addLine(to: CGPoint(x: w / 2, y: base - stemH))
            ctx.stroke(stem, with: .color(stage >= 4 ? Color(red: 0.45, green: 0.32, blue: 0.20) : darkLeaf),
                       style: StrokeStyle(lineWidth: CGFloat(2 + stage), lineCap: .round))

            if stage >= 4 {
                let r = w * (stage == 5 ? 0.30 : 0.22)
                let cy = base - stemH - r * 0.35
                for (dx, dy, s) in [(-0.5, 0.2, 0.8), (0.5, 0.2, 0.8), (0.0, -0.3, 1.0), (0.0, 0.25, 0.9)] as [(CGFloat, CGFloat, CGFloat)] {
                    let rr = r * s
                    ctx.fill(Path(ellipseIn: CGRect(x: w / 2 + dx * r - rr, y: cy + dy * r - rr, width: rr * 2, height: rr * 2)),
                             with: .color(dx == 0 && dy < 0 ? leafColor : darkLeaf))
                }
                if stage == 5 {
                    for (dx, dy) in [(-0.4, -0.1), (0.35, 0.05), (0.05, -0.55), (-0.1, 0.35)] as [(CGFloat, CGFloat)] {
                        ctx.fill(Path(ellipseIn: CGRect(x: w / 2 + dx * r - 3, y: cy + dy * r - 3, width: 6, height: 6)),
                                 with: .color(.pink))
                    }
                }
            } else {
                let count = stage * 2
                for i in 0..<count {
                    let right = i % 2 == 0
                    let frac = CGFloat(i / 2 + 1) / CGFloat(count / 2 + 1)
                    let y = base - stemH * (0.25 + 0.75 * frac)
                    let lw = w * (0.12 + 0.03 * CGFloat(stage))
                    let leaf = Path(ellipseIn: CGRect(x: 0, y: -lw * 0.22, width: lw, height: lw * 0.44))
                    let transform = CGAffineTransform(translationX: w / 2, y: y)
                        .rotated(by: right ? -0.5 : .pi + 0.5)
                    ctx.fill(leaf.applying(transform), with: .color(leafColor))
                }
            }
        }
        .accessibilityHidden(true)
    }
}

struct PlantCard: View {
    @Environment(AppStore.self) private var store
    let kg: Double

    var body: some View {
        let t = store.t
        let stage = AppStore.plantStage(kg)
        let progress = min(1, kg / monthlyGoalKg)
        let soft = Color.white.opacity(0.75)
        HStack(spacing: 16) {
            VStack(alignment: .leading, spacing: 6) {
                Text(t("plant.monthKg")).font(.subheadline.weight(.semibold)).foregroundStyle(soft)
                HStack(alignment: .firstTextBaseline, spacing: 4) {
                    Text(kg, format: .number.precision(.fractionLength(1)))
                        .font(.system(size: 44, weight: .bold, design: .rounded))
                        .contentTransition(.numericText())
                    Text("kg").font(.title3.weight(.semibold))
                }
                .foregroundStyle(.white)
                Text(t.f("plant.goal", Int(progress * 100))).font(.footnote).foregroundStyle(soft)
                Label(t("plant.stage\(stage)"), systemImage: "leaf.fill")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(Theme.lime)
            }
            Spacer(minLength: 0)
            ZStack {
                Circle().stroke(Color.white.opacity(0.15), lineWidth: 10)
                Circle()
                    .trim(from: 0, to: progress)
                    .stroke(Theme.lime, style: StrokeStyle(lineWidth: 10, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                PlantView(stage: stage).padding(22)
            }
            .frame(width: 124, height: 124)
            .animation(.spring(duration: 0.6), value: progress)
        }
        .padding(.vertical, 10)
        .accessibilityElement(children: .combine)
    }
}

// MARK: - CO2 breakdown (solo scenario − shared scenario)

struct CO2Breakdown: View {
    @Environment(AppStore.self) private var store
    let trip: Trip
    let booking: Booking?

    var body: some View {
        let t = store.t
        let mine = booking.map { trip.segmentKm($0) * co2KgPerKm } ?? trip.savedKg
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .firstTextBaseline, spacing: 4) {
                Text(mine, format: .number.precision(.fractionLength(2)))
                    .font(.system(size: 40, weight: .bold, design: .rounded))
                    .foregroundStyle(.green)
                Text("kg-CO₂").foregroundStyle(.secondary)
            }
            Text(t(booking == nil ? "complete.savedTrip" : "complete.savedYou"))
                .font(.footnote).foregroundStyle(.secondary)
            Divider()
            LabeledContent(t("complete.solo"), value: kgString(trip.soloKg))
            LabeledContent(t("complete.shared"), value: kgString(trip.sharedKg))
            LabeledContent(t("complete.diff"), value: kgString(trip.savedKg))
            Text(t("estimate")).font(.caption2).foregroundStyle(.secondary)
        }
        .padding(.vertical, 4)
    }
}
