import Foundation
import CoreLocation
import SwiftUI

// MARK: - Languages

enum AppLanguage: String, CaseIterable, Identifiable, Codable {
    case ja, en, zh
    var id: String { rawValue }

    var label: String {
        switch self {
        case .ja: return "日本語"
        case .en: return "English"
        case .zh: return "中文"
        }
    }

    var index: Int {
        switch self {
        case .ja: return 0
        case .en: return 1
        case .zh: return 2
        }
    }

    var locale: Locale { Locale(identifier: self == .zh ? "zh-Hans" : rawValue) }
}

/// Estimated CO2 per car-km (kg). Shown to users as an estimate.
let co2KgPerKm = 0.13
/// Monthly CO2 goal used for the plant ring.
let monthlyGoalKg = 20.0

// MARK: - Fixed pick-up points (MVP: Hiroshima Univ. ⇄ Saijo Sta. corridor)

struct Stop: Identifiable, Hashable {
    let id: String
    let ja: String
    let en: String
    let zh: String
    let latitude: Double
    let longitude: Double

    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }

    func name(_ lang: AppLanguage) -> String {
        switch lang {
        case .ja: return ja
        case .en: return en
        case .zh: return zh
        }
    }
}

enum Corridor {
    /// Ordered from Saijo Station to the campus. Coordinates are approximate.
    static let stops: [Stop] = [
        Stop(id: "saijo", ja: "西条駅", en: "Saijo Sta.", zh: "西条站", latitude: 34.4314, longitude: 132.7433),
        Stop(id: "city", ja: "市役所前", en: "City Hall", zh: "市政府前", latitude: 34.4262, longitude: 132.7425),
        Stop(id: "chuo", ja: "西条中央", en: "Saijo Chuo", zh: "西条中央", latitude: 34.4195, longitude: 132.7350),
        Stop(id: "shitami", ja: "下見", en: "Shitami", zh: "下见", latitude: 34.4108, longitude: 132.7225),
        Stop(id: "hucentral", ja: "広大中央口", en: "HU Central Gate", zh: "广大中央口", latitude: 34.4048, longitude: 132.7172),
        Stop(id: "hu", ja: "広島大学", en: "Hiroshima Univ.", zh: "广岛大学", latitude: 34.4019, longitude: 132.7128),
    ]

    static func stop(_ id: String) -> Stop {
        stops.first { $0.id == id } ?? stops[0]
    }

    /// Road distance ≈ 1.3 × straight-line distance.
    static func km(_ a: Stop, _ b: Stop) -> Double {
        let la = CLLocation(latitude: a.latitude, longitude: a.longitude)
        let lb = CLLocation(latitude: b.latitude, longitude: b.longitude)
        return la.distance(from: lb) / 1000 * 1.3
    }
}

enum Direction: String, Codable, CaseIterable, Identifiable {
    case toCampus, toStation
    var id: String { rawValue }
    var stops: [Stop] {
        self == .toCampus ? Corridor.stops : Array(Corridor.stops.reversed())
    }
}

// MARK: - Accounts (mock accounts for the demo)

enum Role: String, Codable {
    case driver, passenger
}

struct Account: Identifiable, Hashable {
    let id: String
    let names: [String]        // ja, en, zh
    let affiliations: [String] // ja, en, zh
    let role: Role
    let car: String?
    let homeStop: String
    let colorIndex: Int
    /// CO2 saved earlier this month (sample history).
    let sampleKg: Double

    func name(_ lang: AppLanguage) -> String { names[lang.index] }
    func affiliation(_ lang: AppLanguage) -> String { affiliations[lang.index] }
    var color: Color { palette[colorIndex % palette.count] }
    var initials: String {
        String(names[1].split(separator: " ").compactMap { $0.first }.prefix(2))
    }

    /// Accounts you can switch between in the demo.
    static let samples: [Account] = [
        Account(id: "kenta", names: ["佐藤 健太", "Kenta Sato", "佐藤健太"],
                affiliations: ["先進理工系科学研究科 M1", "Grad. School of Adv. Sci. & Eng., M1", "先进理工系科学研究科 硕士一年级"],
                role: .driver, car: "Toyota Aqua", homeStop: "saijo", colorIndex: 0, sampleKg: 14.2),
        Account(id: "mika", names: ["伊藤 美香", "Mika Ito", "伊藤美香"],
                affiliations: ["工学部 職員", "Staff, School of Engineering", "工学部 职员"],
                role: .driver, car: "Honda Fit", homeStop: "saijo", colorIndex: 2, sampleKg: 9.6),
        Account(id: "yuki", names: ["田中 由紀", "Yuki Tanaka", "田中由纪"],
                affiliations: ["教育学部 2年", "School of Education, 2nd year", "教育学部 二年级"],
                role: .passenger, car: nil, homeStop: "shitami", colorIndex: 1, sampleKg: 6.8),
        Account(id: "wang", names: ["王 磊", "Wang Lei", "王磊"],
                affiliations: ["人間社会科学研究科 留学生", "Int'l student, Humanities & Social Sci.", "人间社会科学研究科 留学生"],
                role: .passenger, car: nil, homeStop: "city", colorIndex: 4, sampleKg: 3.4),
    ]

    /// Other campus members shown on the leaderboard (sample data).
    static let community: [Account] = [
        Account(id: "aoi", names: ["森 葵", "Aoi Mori", "森葵"],
                affiliations: ["総合科学部 3年", "Integrated Arts & Sciences, 3rd year", "综合科学部 三年级"],
                role: .driver, car: nil, homeStop: "saijo", colorIndex: 3, sampleKg: 22.8),
        Account(id: "riku", names: ["小林 陸", "Riku Kobayashi", "小林陆"],
                affiliations: ["経済学部 4年", "Economics, 4th year", "经济学部 四年级"],
                role: .passenger, car: nil, homeStop: "chuo", colorIndex: 5, sampleKg: 17.5),
        Account(id: "an", names: ["グエン・アン", "Nguyen An", "阮安"],
                affiliations: ["工学部 留学生", "Int'l student, Engineering", "工学部 留学生"],
                role: .passenger, car: nil, homeStop: "city", colorIndex: 6, sampleKg: 5.2),
        Account(id: "daichi", names: ["石井 大地", "Daichi Ishii", "石井大地"],
                affiliations: ["理学部 1年", "Science, 1st year", "理学部 一年级"],
                role: .passenger, car: nil, homeStop: "shitami", colorIndex: 7, sampleKg: 2.1),
    ]
}

let palette: [Color] = [.orange, .green, .indigo, .pink, .teal, .purple, .blue, .brown]

// MARK: - Thank-you gifts (no money changes hands)

enum GiftKind: String, Codable, CaseIterable, Identifiable {
    case snack, premium, food, daily, wishlist
    var id: String { rawValue }

    var symbol: String {
        switch self {
        case .snack: return "birthday.cake"
        case .premium: return "gift"
        case .food: return "fork.knife"
        case .daily: return "basket"
        case .wishlist: return "list.star"
        }
    }

    var presets: [String] {
        switch self {
        case .snack: return ["Pocky", "Jagarico", "Black Thunder"]
        case .premium: return ["Pocky Premium", "Bâton d'or", "Godiva"]
        case .food: return ["Karaage-kun", "Onigiri", "Melon pan"]
        case .daily: return ["Tissues", "Wet wipes", "Hand cream"]
        case .wishlist: return ["Amazon wishlist item"]
        }
    }
}

struct Gift: Codable, Hashable {
    var kind: GiftKind
    var item: String
}

// MARK: - Trips and bookings

struct Booking: Identifiable, Codable, Hashable {
    var id = UUID()
    var passengerID: String
    var pickup: String
    var dropoff: String
    var seenCompletion = false
}

enum TripState {
    case open, full, closed, enRoute, completed
}

struct Trip: Identifiable, Codable, Hashable {
    var id = UUID()
    var driverID: String
    var direction: Direction
    var stopIDs: [String]
    var departure: Date
    var arrival: Date
    var seats: Int
    var gift: Gift
    var bookings: [Booking] = []
    var completedAt: Date? = nil

    var stops: [Stop] { stopIDs.map { Corridor.stop($0) } }

    /// Bookings close 10 minutes before departure.
    var deadline: Date { departure.addingTimeInterval(-600) }

    var seatsLeft: Int { max(0, seats - bookings.count) }

    var cumulativeKm: [Double] {
        let s = stops
        var result: [Double] = [0]
        if s.count > 1 {
            for i in 1..<s.count {
                result.append(result[i - 1] + Corridor.km(s[i - 1], s[i]))
            }
        }
        return result
    }

    var totalKm: Double { cumulativeKm.last ?? 0 }

    func km(at stopID: String) -> Double {
        guard let i = stopIDs.firstIndex(of: stopID) else { return 0 }
        return cumulativeKm[i]
    }

    /// Estimated passing time at a stop, interpolated by distance between departure and arrival.
    func time(at stopID: String) -> Date {
        let total = totalKm
        guard total > 0 else { return departure }
        let fraction = km(at: stopID) / total
        return departure.addingTimeInterval(arrival.timeIntervalSince(departure) * fraction)
    }

    func segmentKm(_ b: Booking) -> Double {
        max(0, km(at: b.dropoff) - km(at: b.pickup))
    }

    func booking(for passengerID: String) -> Booking? {
        bookings.first { $0.passengerID == passengerID }
    }

    /// CO2 if everyone had driven alone (driver's trip + each passenger's segment).
    var soloKg: Double {
        (totalKm + bookings.reduce(0) { $0 + segmentKm($1) }) * co2KgPerKm
    }

    /// CO2 when everyone shares the driver's car.
    var sharedKg: Double { totalKm * co2KgPerKm }

    var savedKg: Double { soloKg - sharedKg }

    func state(at now: Date) -> TripState {
        if completedAt != nil { return .completed }
        if now >= departure { return .enRoute }
        if now >= deadline { return .closed }
        if seatsLeft <= 0 { return .full }
        return .open
    }
}
