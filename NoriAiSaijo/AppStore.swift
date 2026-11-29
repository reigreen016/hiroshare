import Foundation
import Observation

enum AppTab: Hashable {
    case home, rides, trips, community
}

struct Celebration: Identifiable {
    let id = UUID()
    let tripID: UUID
    let isDriver: Bool
}

@MainActor
@Observable
final class AppStore {
    var trips: [Trip] = [] {
        didSet { save() }
    }
    var currentAccountID: String = "yuki" {
        didSet { UserDefaults.standard.set(currentAccountID, forKey: "account") }
    }
    var language: AppLanguage = .ja {
        didSet { UserDefaults.standard.set(language.rawValue, forKey: "language") }
    }
    var now = Date()
    var tab: AppTab = .home
    var toast: String?
    var celebration: Celebration?

    let accounts = Account.samples

    var t: L10n { L10n(lang: language) }
    var me: Account { accounts.first { $0.id == currentAccountID } ?? accounts[0] }

    func account(_ id: String) -> Account {
        (accounts + Account.community).first { $0.id == id } ?? accounts[0]
    }

    init() {
        let defaults = UserDefaults.standard
        if let raw = defaults.string(forKey: "language"), let lang = AppLanguage(rawValue: raw) {
            language = lang
        }
        if let id = defaults.string(forKey: "account"), Account.samples.contains(where: { $0.id == id }) {
            currentAccountID = id
        }
        if let data = defaults.data(forKey: "trips.v4"),
           let saved = try? JSONDecoder().decode([Trip].self, from: data) {
            trips = saved
        } else {
            trips = Self.seedTrips(now: Date())
        }
        Task { [weak self] in
            while true {
                try? await Task.sleep(for: .seconds(15))
                guard let self else { return }
                self.now = Date()
            }
        }
    }

    private func save() {
        if let data = try? JSONEncoder().encode(trips) {
            UserDefaults.standard.set(data, forKey: "trips.v4")
        }
    }

    func show(_ text: String) {
        toast = text
        Task {
            try? await Task.sleep(for: .seconds(2.2))
            if toast == text { toast = nil }
        }
    }

    // MARK: Queries

    var myTrips: [Trip] {
        trips.filter { $0.driverID == me.id || $0.booking(for: me.id) != nil }
    }

    var nextTrip: Trip? {
        myTrips.filter { $0.completedAt == nil }.sorted { $0.departure < $1.departure }.first
    }

    func monthlyKg(_ id: String) -> Double {
        let cal = Calendar.current
        let thisMonth = trips.filter { trip in
            guard let done = trip.completedAt else { return false }
            return cal.isDate(done, equalTo: now, toGranularity: .month)
        }
        let earned = thisMonth.reduce(0.0) { sum, trip in
            if trip.driverID == id { return sum + trip.savedKg }
            if let b = trip.booking(for: id) { return sum + trip.segmentKm(b) * co2KgPerKm }
            return sum
        }
        return account(id).sampleKg + earned
    }

    var leaderboard: [Account] {
        (accounts + Account.community).sorted { monthlyKg($0.id) > monthlyKg($1.id) }
    }

    static let stageThresholds: [Double] = [0, 2, 5, 10, 15, 20]

    static func plantStage(_ kg: Double) -> Int {
        stageThresholds.lastIndex { kg >= $0 } ?? 0
    }

    static func nextThreshold(_ kg: Double) -> Double? {
        stageThresholds.first { $0 > kg }
    }

    // MARK: Actions

    func switchTo(_ id: String) {
        guard id != currentAccountID else { return }
        currentAccountID = id
        tab = .home
        show(t.f("toast.switched", me.name(language)))
    }

    func checkCelebration() {
        for trip in trips where trip.completedAt != nil {
            if let b = trip.booking(for: me.id), !b.seenCompletion {
                celebration = Celebration(tripID: trip.id, isDriver: false)
                return
            }
        }
    }

    func markSeen(_ tripID: UUID) {
        guard let i = trips.firstIndex(where: { $0.id == tripID }),
              let j = trips[i].bookings.firstIndex(where: { $0.passengerID == me.id }) else { return }
        trips[i].bookings[j].seenCompletion = true
    }

    func createTrip(_ trip: Trip) {
        trips.append(trip)
        show(t("toast.created"))
        tab = .trips
    }

    @discardableResult
    func book(_ tripID: UUID, pickup: String, dropoff: String) -> Bool {
        guard let i = trips.firstIndex(where: { $0.id == tripID }) else { return false }
        let trip = trips[i]
        guard trip.state(at: Date()) == .open,
              trip.driverID != me.id,
              trip.booking(for: me.id) == nil,
              trip.km(at: dropoff) > trip.km(at: pickup) else { return false }
        trips[i].bookings.append(Booking(passengerID: me.id, pickup: pickup, dropoff: dropoff))
        show(t("toast.booked"))
        return true
    }

    func cancelBooking(_ tripID: UUID) {
        guard let i = trips.firstIndex(where: { $0.id == tripID }), Date() < trips[i].deadline else { return }
        trips[i].bookings.removeAll { $0.passengerID == me.id }
        show(t("toast.cancelled"))
    }

    func cancelTrip(_ tripID: UUID) {
        trips.removeAll { $0.id == tripID }
        show(t("toast.cancelled"))
    }

    func complete(_ tripID: UUID) {
        guard let i = trips.firstIndex(where: { $0.id == tripID }) else { return }
        trips[i].completedAt = Date()
        now = Date()
        celebration = Celebration(tripID: tripID, isDriver: true)
    }

    func resetDemo() {
        trips = Self.seedTrips(now: Date())
        now = Date()
        show(t("toast.reset"))
    }

    // MARK: Sample trips (times relative to now so the demo always works)

    static func seedTrips(now: Date) -> [Trip] {
        let base = Date(timeIntervalSinceReferenceDate: (now.timeIntervalSinceReferenceDate / 300).rounded(.up) * 300)
        func at(_ minutes: Double) -> Date { base.addingTimeInterval(minutes * 60) }
        let all = Corridor.stops.map(\.id)
        let reversed = Array(all.reversed())

        var past = Trip(driverID: "kenta", direction: .toCampus, stopIDs: all,
                        departure: at(-24 * 60), arrival: at(-24 * 60 + 20), seats: 3,
                        gift: Gift(kind: .snack, item: "Pocky"),
                        bookings: [
                            Booking(passengerID: "yuki", pickup: "shitami", dropoff: "hu", seenCompletion: true),
                            Booking(passengerID: "wang", pickup: "city", dropoff: "hu", seenCompletion: true),
                        ])
        past.completedAt = at(-24 * 60 + 20)

        return [
            // Booking already closed (departs within 10 minutes): route and members are fixed.
            Trip(driverID: "mika", direction: .toCampus, stopIDs: ["saijo", "city", "chuo", "hu"],
                 departure: at(5), arrival: at(20), seats: 2,
                 gift: Gift(kind: .food, item: "Karaage-kun"),
                 bookings: [Booking(passengerID: "wang", pickup: "city", dropoff: "hu")]),
            // Open trips to campus
            Trip(driverID: "kenta", direction: .toCampus, stopIDs: all,
                 departure: at(35), arrival: at(55), seats: 3,
                 gift: Gift(kind: .snack, item: "Pocky"),
                 bookings: [Booking(passengerID: "wang", pickup: "city", dropoff: "hu")]),
            Trip(driverID: "mika", direction: .toCampus, stopIDs: ["saijo", "chuo", "shitami", "hucentral"],
                 departure: at(60), arrival: at(76), seats: 2,
                 gift: Gift(kind: .premium, item: "Pocky Premium")),
            // Evening trip back to the station
            Trip(driverID: "kenta", direction: .toStation, stopIDs: reversed,
                 departure: at(6 * 60), arrival: at(6 * 60 + 20), seats: 3,
                 gift: Gift(kind: .wishlist, item: "Amazon wishlist: coffee beans")),
            past,
        ]
    }
}
