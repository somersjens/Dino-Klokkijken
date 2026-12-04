import Foundation
import CoreGraphics

struct DinoCapital: Equatable, Sendable {
    let id: String
    let dutchName: String
    let englishName: String
    let countryCode: String
    let timeZoneID: String
    let latitude: Double
    let longitude: Double

    var nameKey: String { "dino.timeZone.city.\(id)" }

    func name(language: String, localizing: ((String) -> String)? = nil) -> String {
        if let value = localizing?(nameKey), value != nameKey { return value }
        return AppLanguage.resolved(language).bundleCode == "nl" ? dutchName : englishName
    }
    var utcMinutes: Int { gmtMinutes(on: DinoTimeZoneJourney.referenceDate) }
    /// Offset baked into the simplified winter zone bands.
    var atlasUTCMinutes: Int { gmtMinutes(on: DinoTimeZoneJourney.atlasDate) }

    fileprivate func gmtMinutes(on date: Date) -> Int {
        TimeZone(identifier: timeZoneID)!.secondsFromGMT(for: date) / 60
    }
}

/// Shared reading pace for train, time-zone and flight explanations at every difficulty.
enum DinoTimeWalkTiming {
    static let openingPause: Duration = .milliseconds(1200)
    static let stepInterval: Duration = .milliseconds(1400)
    static let digitDuration = 0.55
    static let settlingPause: Duration = .milliseconds(550)
}

/// Move by one hour at a time, bridging to a whole hour first for shifts with minutes.
struct DinoTimeZoneStep: Equatable, Sendable {
    let addedMinutes: Int
    let time: ClockTime

    var caption: String {
        let amount = addedMinutes.isMultiple(of: 30)
            ? DinoTimeWords.zoneHours(addedMinutes) : DinoTimeWords.digitalDuration(abs(addedMinutes))
        return "\(addedMinutes >= 0 ? "+" : "−")\(amount)"
    }

    static func steps(from reference: ClockTime, offsetMinutes: Int) -> [Self] {
        guard offsetMinutes != 0 else { return [] }
        let magnitude = abs(offsetMinutes)
        let direction = offsetMinutes >= 0 ? 1 : -1
        let minutesToHour = direction > 0 ? (60 - reference.minute) % 60 : reference.minute
        var changes: [Int] = []
        var applied = 0
        if !magnitude.isMultiple(of: 60) && minutesToHour > 0 && minutesToHour < magnitude {
            applied = minutesToHour
            changes.append(direction * applied)
        }
        while magnitude - applied >= 60 {
            applied += 60
            changes.append(direction * applied)
        }
        if applied < magnitude { changes.append(offsetMinutes) }
        return changes.map { Self(addedMinutes: $0, time: reference.adding(minutes: $0)) }
    }
}

enum DinoTimeZoneDifficulty: CaseIterable {
    case nearby, regional, worldwide

    init(minuteStep: Int) {
        self = minuteStep >= 30 ? .nearby : minuteStep >= 10 ? .regional : .worldwide
    }
}

struct DinoTimeZoneJourney: Equatable, Sendable {
    let origin: DinoCapital
    let destination: DinoCapital
    let date: Date
    var offsetMinutes: Int { destination.gmtMinutes(on: date) - origin.gmtMinutes(on: date) }

    init(origin: DinoCapital, destination: DinoCapital, date: Date = Self.referenceDate) {
        self.origin = origin
        self.destination = destination
        self.date = date
    }

    /// Noon UTC on the player's current calendar day. The header and the city
    /// difference both use this instant, so the shown date matches the answer.
    static var referenceDate: Date {
        let parts = Calendar(identifier: .gregorian).dateComponents([.year, .month, .day], from: Date())
        var utc = Calendar(identifier: .gregorian)
        utc.timeZone = TimeZone(secondsFromGMT: 0)!
        return utc.date(from: DateComponents(year: parts.year, month: parts.month, day: parts.day, hour: 12))!
    }

    /// The bundled zone shapes were simplified for this winter afternoon.
    static let atlasDate = Date(timeIntervalSince1970: 1_768_478_400) // 15 January 2026, 12:00 UTC

    static func displayedDate(language: String, date: Date = Self.referenceDate) -> String {
        let formatter = DateFormatter()
        let profile = AppLanguage.resolved(language)
        formatter.locale = Locale(identifier: profile.dateLocale)
        // The atlas exercises use the civil date both for the label and time-zone data.
        formatter.calendar = Calendar(identifier: .gregorian)
        formatter.timeZone = TimeZone(secondsFromGMT: 0)
        formatter.setLocalizedDateFormatFromTemplate("dMMMM")
        return formatter.string(from: date)
    }

    /// Apply one hour at a time; bridge to a whole hour first for shifts with minutes.
    func steps(from reference: ClockTime) -> [DinoTimeZoneStep] {
        DinoTimeZoneStep.steps(from: reference, offsetMinutes: offsetMinutes)
    }

    static func generate<R: RandomNumberGenerator>(language: String, difficulty: DinoTimeZoneDifficulty,
                                                   minuteStep: Int = 60, recentDestinations: [String] = [],
                                                   date: Date = Self.referenceDate, using rng: inout R) -> Self {
        let fallback = capitals.first { $0.id == AppLanguage.english.timeZoneOrigin }!
        let profile = AppLanguage.resolved(language)
        let preferred = (capitals + profile.regionalTimeZoneCapitals).first { $0.id == profile.timeZoneOrigin } ?? fallback
        let preferredDestinations = destinations(from: preferred, difficulty: difficulty, minuteStep: minuteStep,
                                                 date: date, regionalCapitals: profile.regionalTimeZoneCapitals,
                                                 regionalMinimum: profile.regionalTimeZoneMinimum)
        let origin = preferredDestinations.isEmpty ? fallback : preferred
        let candidates = preferredDestinations.isEmpty
            ? destinations(from: fallback, difficulty: difficulty, minuteStep: minuteStep, date: date)
            : preferredDestinations
        let destination = DinoQuestionTeaching.varied(candidates.map(\.id), recent: recentDestinations, using: &rng)
        return Self(origin: origin, destination: candidates.first { $0.id == destination }!, date: date)
    }

    static func destinations(from origin: DinoCapital, difficulty: DinoTimeZoneDifficulty,
                             minuteStep: Int, date: Date, regionalCapitals: [DinoCapital] = [],
                             regionalMinimum: Int = 60) -> [DinoCapital] {
        let originOffset = origin.gmtMinutes(on: date)
        return (capitals + regionalCapitals).filter { capital in
            let difference = abs(capital.gmtMinutes(on: date) - originOffset)
            let distance = hypot(capital.longitude - origin.longitude, capital.latitude - origin.latitude)
            guard capital.id != origin.id, difference != 0, difference.isMultiple(of: 30),
                  difference.isMultiple(of: minuteStep) else { return false }
            switch difficulty {
            case .nearby: return difference == 60 && distance < 40
            case .regional: return (regionalMinimum...180).contains(difference) && distance < 70
            case .worldwide: return difference >= 210
            }
        }
    }

    // Familiar countries, whole-hour and occasional half-hour zones and actual capitals; Istanbul is
    // deliberately excluded because Ankara is Turkey's capital.
    static let capitals: [DinoCapital] = [
        .init(id: "amsterdam", dutchName: "Amsterdam", englishName: "Amsterdam", countryCode: "NLD", timeZoneID: "Europe/Amsterdam", latitude: 52.37, longitude: 4.90),
        .init(id: "london", dutchName: "Londen", englishName: "London", countryCode: "GBR", timeZoneID: "Europe/London", latitude: 51.51, longitude: -0.13),
        .init(id: "paris", dutchName: "Parijs", englishName: "Paris", countryCode: "FRA", timeZoneID: "Europe/Paris", latitude: 48.86, longitude: 2.35),
        .init(id: "berlin", dutchName: "Berlijn", englishName: "Berlin", countryCode: "DEU", timeZoneID: "Europe/Berlin", latitude: 52.52, longitude: 13.41),
        .init(id: "brussels", dutchName: "Brussel", englishName: "Brussels", countryCode: "BEL", timeZoneID: "Europe/Brussels", latitude: 50.85, longitude: 4.35),
        .init(id: "madrid", dutchName: "Madrid", englishName: "Madrid", countryCode: "ESP", timeZoneID: "Europe/Madrid", latitude: 40.42, longitude: -3.70),
        .init(id: "rome", dutchName: "Rome", englishName: "Rome", countryCode: "ITA", timeZoneID: "Europe/Rome", latitude: 41.90, longitude: 12.50),
        .init(id: "dublin", dutchName: "Dublin", englishName: "Dublin", countryCode: "IRL", timeZoneID: "Europe/Dublin", latitude: 53.35, longitude: -6.26),
        .init(id: "lisbon", dutchName: "Lissabon", englishName: "Lisbon", countryCode: "PRT", timeZoneID: "Europe/Lisbon", latitude: 38.72, longitude: -9.14),
        .init(id: "athens", dutchName: "Athene", englishName: "Athens", countryCode: "GRC", timeZoneID: "Europe/Athens", latitude: 37.98, longitude: 23.73),
        .init(id: "helsinki", dutchName: "Helsinki", englishName: "Helsinki", countryCode: "FIN", timeZoneID: "Europe/Helsinki", latitude: 60.17, longitude: 24.94),
        .init(id: "ankara", dutchName: "Ankara", englishName: "Ankara", countryCode: "TUR", timeZoneID: "Europe/Istanbul", latitude: 39.93, longitude: 32.86),
        .init(id: "cairo", dutchName: "Caïro", englishName: "Cairo", countryCode: "EGY", timeZoneID: "Africa/Cairo", latitude: 30.04, longitude: 31.24),
        .init(id: "moscow", dutchName: "Moskou", englishName: "Moscow", countryCode: "RUS", timeZoneID: "Europe/Moscow", latitude: 55.76, longitude: 37.62),
        .init(id: "washington", dutchName: "Washington", englishName: "Washington", countryCode: "USA", timeZoneID: "America/New_York", latitude: 38.91, longitude: -77.04),
        .init(id: "ottawa", dutchName: "Ottawa", englishName: "Ottawa", countryCode: "CAN", timeZoneID: "America/Toronto", latitude: 45.42, longitude: -75.70),
        .init(id: "brasilia", dutchName: "Brasília", englishName: "Brasília", countryCode: "BRA", timeZoneID: "America/Sao_Paulo", latitude: -15.79, longitude: -47.88),
        .init(id: "beijing", dutchName: "Peking", englishName: "Beijing", countryCode: "CHN", timeZoneID: "Asia/Shanghai", latitude: 39.90, longitude: 116.41),
        .init(id: "newDelhi", dutchName: "New Delhi", englishName: "New Delhi", countryCode: "IND", timeZoneID: "Asia/Kolkata", latitude: 28.61, longitude: 77.21),
        .init(id: "tokyo", dutchName: "Tokio", englishName: "Tokyo", countryCode: "JPN", timeZoneID: "Asia/Tokyo", latitude: 35.68, longitude: 139.69),
        .init(id: "seoul", dutchName: "Seoul", englishName: "Seoul", countryCode: "KOR", timeZoneID: "Asia/Seoul", latitude: 37.57, longitude: 126.98),
        .init(id: "canberra", dutchName: "Canberra", englishName: "Canberra", countryCode: "AUS", timeZoneID: "Australia/Sydney", latitude: -35.28, longitude: 149.13)
    ]

    static let catalanCities: [DinoCapital] = [
        .init(id: "barcelona", dutchName: "Barcelona", englishName: "Barcelona", countryCode: "ESP",
              timeZoneID: "Europe/Madrid", latitude: 41.39, longitude: 2.17)
    ]

    static let czechCapitals: [DinoCapital] = [
        .init(id: "prague", dutchName: "Praag", englishName: "Prague", countryCode: "CZE",
              timeZoneID: "Europe/Prague", latitude: 50.08, longitude: 14.44)
    ]

    static let slovakCapitals: [DinoCapital] = [
        .init(id: "bratislava", dutchName: "Bratislava", englishName: "Bratislava", countryCode: "SVK",
              timeZoneID: "Europe/Bratislava", latitude: 48.15, longitude: 17.11)
    ]

    static let danishCapitals: [DinoCapital] = [
        .init(id: "copenhagen", dutchName: "Kopenhagen", englishName: "Copenhagen", countryCode: "DNK",
              timeZoneID: "Europe/Copenhagen", latitude: 55.68, longitude: 12.57)
    ]

    static let slovenianCapitals: [DinoCapital] = [
        .init(id: "ljubljana", dutchName: "Ljubljana", englishName: "Ljubljana", countryCode: "SVN",
              timeZoneID: "Europe/Ljubljana", latitude: 46.05, longitude: 14.51)
    ]

    static let hungarianCapitals: [DinoCapital] = [
        .init(id: "budapest", dutchName: "Boedapest", englishName: "Budapest", countryCode: "HUN",
              timeZoneID: "Europe/Budapest", latitude: 47.50, longitude: 19.04)
    ]

    static let romanianCapitals: [DinoCapital] = [
        .init(id: "bucharest", dutchName: "Boekarest", englishName: "Bucharest", countryCode: "ROU",
              timeZoneID: "Europe/Bucharest", latitude: 44.43, longitude: 26.10)
    ]

    static let ukrainianCapitals: [DinoCapital] = [
        .init(id: "kyiv", dutchName: "Kyiv", englishName: "Kyiv", countryCode: "UKR",
              timeZoneID: "Europe/Kyiv", latitude: 50.45, longitude: 30.52)
    ]

    static let norwegianCapitals: [DinoCapital] = [
        .init(id: "oslo", dutchName: "Oslo", englishName: "Oslo", countryCode: "NOR",
              timeZoneID: "Europe/Oslo", latitude: 59.91, longitude: 10.75)
    ]

    static let swedishCapitals: [DinoCapital] = [
        .init(id: "stockholm", dutchName: "Stockholm", englishName: "Stockholm", countryCode: "SWE",
              timeZoneID: "Europe/Stockholm", latitude: 59.33, longitude: 18.07)
    ]

    static let croatianCapitals: [DinoCapital] = [
        .init(id: "zagreb", dutchName: "Zagreb", englishName: "Zagreb", countryCode: "HRV",
              timeZoneID: "Europe/Zagreb", latitude: 45.81, longitude: 15.98)
    ]

    static let polishCapitals: [DinoCapital] = [
        .init(id: "warsaw", dutchName: "Warschau", englishName: "Warsaw", countryCode: "POL",
              timeZoneID: "Europe/Warsaw", latitude: 52.23, longitude: 21.01)
    ]

    static let belgrade = DinoCapital(id: "belgrade", dutchName: "Belgrado", englishName: "Belgrade",
                                      countryCode: "SRB", timeZoneID: "Europe/Belgrade",
                                      latitude: 44.82, longitude: 20.46)

    // Familiar cities in the Central, Mountain and Pacific time zones.
    static let americanCities: [DinoCapital] = [
        .init(id: "chicago", dutchName: "Chicago", englishName: "Chicago", countryCode: "USA",
              timeZoneID: "America/Chicago", latitude: 41.88, longitude: -87.63),
        .init(id: "denver", dutchName: "Denver", englishName: "Denver", countryCode: "USA",
              timeZoneID: "America/Denver", latitude: 39.74, longitude: -104.99),
        .init(id: "losAngeles", dutchName: "Los Angeles", englishName: "Los Angeles", countryCode: "USA",
              timeZoneID: "America/Los_Angeles", latitude: 34.05, longitude: -118.24)
    ]

    // Provincial capitals offer nearby examples and Newfoundland's half-hour offset from Ottawa.
    static let canadianCapitals: [DinoCapital] = [
        .init(id: "halifax", dutchName: "Halifax", englishName: "Halifax", countryCode: "CAN", timeZoneID: "America/Halifax", latitude: 44.65, longitude: -63.58),
        .init(id: "regina", dutchName: "Regina", englishName: "Regina", countryCode: "CAN", timeZoneID: "America/Regina", latitude: 50.45, longitude: -104.62),
        .init(id: "stJohns", dutchName: "St. John’s", englishName: "St. John’s", countryCode: "CAN", timeZoneID: "America/St_Johns", latitude: 47.56, longitude: -52.71)
    ]

    static let mexicanCities: [DinoCapital] = [
        .init(id: "mexicoCity", dutchName: "Mexico-Stad", englishName: "Mexico City", countryCode: "MEX", timeZoneID: "America/Mexico_City", latitude: 19.43, longitude: -99.13),
        .init(id: "cancun", dutchName: "Cancún", englishName: "Cancún", countryCode: "MEX", timeZoneID: "America/Cancun", latitude: 21.16, longitude: -86.85),
        .init(id: "hermosillo", dutchName: "Hermosillo", englishName: "Hermosillo", countryCode: "MEX", timeZoneID: "America/Hermosillo", latitude: 29.07, longitude: -110.96),
        .init(id: "tijuana", dutchName: "Tijuana", englishName: "Tijuana", countryCode: "MEX", timeZoneID: "America/Tijuana", latitude: 32.51, longitude: -117.04),
        .init(id: "panamaCity", dutchName: "Panama-Stad", englishName: "Panama City", countryCode: "PAN", timeZoneID: "America/Panama", latitude: 8.98, longitude: -79.52)
    ]

    static let brazilianCities: [DinoCapital] = [
        .init(id: "manaus", dutchName: "Manaus", englishName: "Manaus", countryCode: "BRA", timeZoneID: "America/Manaus", latitude: -3.12, longitude: -60.02),
        .init(id: "cuiaba", dutchName: "Cuiabá", englishName: "Cuiabá", countryCode: "BRA", timeZoneID: "America/Cuiaba", latitude: -15.60, longitude: -56.10),
        .init(id: "portoVelho", dutchName: "Porto Velho", englishName: "Porto Velho", countryCode: "BRA", timeZoneID: "America/Porto_Velho", latitude: -8.76, longitude: -63.90),
        .init(id: "rioBranco", dutchName: "Rio Branco", englishName: "Rio Branco", countryCode: "BRA", timeZoneID: "America/Rio_Branco", latitude: -9.97, longitude: -67.81)
    ]

    static let thiruvananthapuram = DinoCapital(id: "thiruvananthapuram", dutchName: "Thiruvananthapuram",
        englishName: "Thiruvananthapuram", countryCode: "IND", timeZoneID: "Asia/Kolkata", latitude: 8.52, longitude: 76.94)

    static let bhubaneswar = DinoCapital(id: "bhubaneswar", dutchName: "Bhubaneswar", englishName: "Bhubaneswar",
        countryCode: "IND", timeZoneID: "Asia/Kolkata", latitude: 20.30, longitude: 85.82)
    static let chennai = DinoCapital(id: "chennai", dutchName: "Chennai", englishName: "Chennai",
        countryCode: "IND", timeZoneID: "Asia/Kolkata", latitude: 13.08, longitude: 80.27)
    static let hyderabad = DinoCapital(id: "hyderabad", dutchName: "Hyderabad", englishName: "Hyderabad",
        countryCode: "IND", timeZoneID: "Asia/Kolkata", latitude: 17.39, longitude: 78.49)

    // State and territory capitals demonstrate the half-hour zones and differences in daylight saving.
    static let australianCapitals: [DinoCapital] = [
        .init(id: "brisbane", dutchName: "Brisbane", englishName: "Brisbane", countryCode: "AUS", timeZoneID: "Australia/Brisbane", latitude: -27.47, longitude: 153.03),
        .init(id: "adelaide", dutchName: "Adelaide", englishName: "Adelaide", countryCode: "AUS", timeZoneID: "Australia/Adelaide", latitude: -34.93, longitude: 138.60),
        .init(id: "darwin", dutchName: "Darwin", englishName: "Darwin", countryCode: "AUS", timeZoneID: "Australia/Darwin", latitude: -12.46, longitude: 130.84),
        .init(id: "perth", dutchName: "Perth", englishName: "Perth", countryCode: "AUS", timeZoneID: "Australia/Perth", latitude: -31.95, longitude: 115.86),
        .init(id: "noumea", dutchName: "Nouméa", englishName: "Nouméa", countryCode: "NCL", timeZoneID: "Pacific/Noumea", latitude: -22.27, longitude: 166.46)
    ]

    static let saudiCapitals: [DinoCapital] = [
        .init(id: "riyadh", dutchName: "Riyad", englishName: "Riyadh", countryCode: "SAU", timeZoneID: "Asia/Riyadh", latitude: 24.71, longitude: 46.68),
        .init(id: "abuDhabi", dutchName: "Abu Dhabi", englishName: "Abu Dhabi", countryCode: "ARE", timeZoneID: "Asia/Dubai", latitude: 24.45, longitude: 54.38),
        .init(id: "muscat", dutchName: "Masqat", englishName: "Muscat", countryCode: "OMN", timeZoneID: "Asia/Muscat", latitude: 23.59, longitude: 58.41),
        .init(id: "tehran", dutchName: "Teheran", englishName: "Tehran", countryCode: "IRN", timeZoneID: "Asia/Tehran", latitude: 35.69, longitude: 51.39),
        .init(id: "islamabad", dutchName: "Islamabad", englishName: "Islamabad", countryCode: "PAK", timeZoneID: "Asia/Karachi", latitude: 33.69, longitude: 73.06)
    ]

    static let indonesianCities: [DinoCapital] = [
        .init(id: "jakarta", dutchName: "Jakarta", englishName: "Jakarta", countryCode: "IDN",
              timeZoneID: "Asia/Jakarta", latitude: -6.21, longitude: 106.85),
        .init(id: "makassar", dutchName: "Makassar", englishName: "Makassar", countryCode: "IDN",
              timeZoneID: "Asia/Makassar", latitude: -5.15, longitude: 119.43),
        .init(id: "jayapura", dutchName: "Jayapura", englishName: "Jayapura", countryCode: "IDN",
              timeZoneID: "Asia/Jayapura", latitude: -2.53, longitude: 140.72)
    ]

    static let kualaLumpur = DinoCapital(id: "kualaLumpur", dutchName: "Kuala Lumpur", englishName: "Kuala Lumpur",
        countryCode: "MYS", timeZoneID: "Asia/Kuala_Lumpur", latitude: 3.14, longitude: 101.69)

    static let asiaPacificCapitals: [DinoCapital] = [
        .init(id: "manila", dutchName: "Manilla", englishName: "Manila", countryCode: "PHL", timeZoneID: "Asia/Manila", latitude: 14.60, longitude: 120.98),
        .init(id: "hanoi", dutchName: "Hanoi", englishName: "Hanoi", countryCode: "VNM", timeZoneID: "Asia/Ho_Chi_Minh", latitude: 21.03, longitude: 105.83),
        .init(id: "bangkok", dutchName: "Bangkok", englishName: "Bangkok", countryCode: "THA", timeZoneID: "Asia/Bangkok", latitude: 13.76, longitude: 100.50),
        .init(id: "wellington", dutchName: "Wellington", englishName: "Wellington", countryCode: "NZL", timeZoneID: "Pacific/Auckland", latitude: -41.29, longitude: 174.78)
    ]

    static let taiwanCapitals: [DinoCapital] = asiaPacificCapitals + [
        .init(id: "taipei", dutchName: "Taipei", englishName: "Taipei", countryCode: "TWN", timeZoneID: "Asia/Taipei", latitude: 25.03, longitude: 121.57)
    ]

    static let hebrewCapitals: [DinoCapital] = saudiCapitals + [
        .init(id: "jerusalem", dutchName: "Jeruzalem", englishName: "Jerusalem", countryCode: "ISR", timeZoneID: "Asia/Jerusalem", latitude: 31.78, longitude: 35.22)
    ]

    static let pakistaniCapitals: [DinoCapital] = saudiCapitals + [
        .init(id: "dhaka", dutchName: "Dhaka", englishName: "Dhaka", countryCode: "BGD", timeZoneID: "Asia/Dhaka", latitude: 23.81, longitude: 90.41),
        .init(id: "kabul", dutchName: "Kaboel", englishName: "Kabul", countryCode: "AFG", timeZoneID: "Asia/Kabul", latitude: 34.53, longitude: 69.17)
    ]
}

/// Highest simplified coastline in each 10° longitude bin of the bundled atlas.
enum DinoTimeZoneLand {
    static let northernLatitude: [Double] = [
        71.5, 68.9, 71.4, 70.9, 70.2, 71.9, 77.6, 79.3, 80.9,
        82.7, 83.1, 83.2, 82.9, 82.6, 83.6, 83.5, 82.7, 81.7,
        62.0, 80.0, 80.7, 80.4, 80.6, 80.9, 76.3, 76.9, 73.6,
        81.0, 81.2, 78.7, 73.8, 73.6, 76.1, 75.6, 71.0, 70.1
    ]

    /// Northern land across the middle of a crop, ignoring a corner spike.
    static func northernEdge(longitude: Double, span: Double) -> Double {
        var best = -90.0
        for step in 0...40 {
            let t = (Double(step) / 40 - 0.5) * 0.9
            var lon = longitude + span * t
            while lon > 180 { lon -= 360 }
            while lon < -180 { lon += 360 }
            let bin = Int((lon / 10).rounded())
            let index = (bin == 18 ? -18 : bin) + 18
            if northernLatitude.indices.contains(index) { best = max(best, northernLatitude[index]) }
        }
        return best
    }
}

/// A flat, locally scaled projection with enough room for the two city labels.
/// It expands naturally from Europe to an intercontinental view.
struct DinoTimeZoneViewport {
    let longitude: Double
    let latitude: Double
    let longitudeSpan: Double
    let latitudeSpan: Double

    init(journey: DinoTimeZoneJourney, size: CGSize) {
        let a = journey.origin, b = journey.destination
        let centerLongitude = (a.longitude + b.longitude) / 2
        var centerLatitude = (a.latitude + b.latitude) / 2
        let aspect = Double(max(1, size.width) / max(1, size.height))
        let latitudeScale = max(0.55, cos(centerLatitude * .pi / 180))
        let width = max(25, abs(a.longitude - b.longitude) * 1.55 + 12)
        let height = max(18, abs(a.latitude - b.latitude) * 1.65 + 10)
        longitudeSpan = max(width, height * aspect / latitudeScale)
        latitudeSpan = longitudeSpan * latitudeScale / aspect
        // Keep the same scale and frame shape, but drop a crop that would
        // otherwise run past the land and leave an empty band at the top.
        let north = centerLatitude + latitudeSpan / 2
        let land = DinoTimeZoneLand.northernEdge(longitude: centerLongitude, span: longitudeSpan)
        let margin = latitudeSpan * (8 / Double(max(size.height, 1)))
        if north > land + margin { centerLatitude -= north - (land + margin) }
        longitude = centerLongitude
        latitude = centerLatitude
    }

    func point(latitude lat: Double, longitude lon: Double, size: CGSize) -> CGPoint {
        CGPoint(x: (0.5 + (lon - longitude) / longitudeSpan) * size.width,
                y: (0.5 - (lat - latitude) / latitudeSpan) * size.height)
    }

    func point(_ capital: DinoCapital, size: CGSize) -> CGPoint {
        point(latitude: capital.latitude, longitude: capital.longitude, size: size)
    }
}

struct DinoTimeZoneLabelLayout {
    static let cardHeight: CGFloat = 80
    let origin: CGPoint
    let destination: CGPoint
    let width: CGFloat

    init(origin: CGPoint, destination: CGPoint, size: CGSize, offsetMinutes: Int,
         cardSize: CGSize = CGSize(width: 132, height: 80)) {
        let height = cardSize.height
        let width = min(cardSize.width, (size.width - 20) / 2)
        self.width = width
        func clamp(_ point: CGPoint) -> CGPoint {
            CGPoint(x: min(size.width - width / 2 - 7, max(width / 2 + 7, point.x)),
                    y: min(size.height - height / 2 - 7, max(height / 2 + 7, point.y)))
        }
        func rect(_ point: CGPoint) -> CGRect {
            CGRect(x: point.x - width / 2, y: point.y - height / 2, width: width, height: height)
        }
        func candidates(_ point: CGPoint, below: Bool) -> [CGPoint] {
            let direction: CGFloat = below ? 1 : -1
            let markerClearance = height / 2 + 17
            var points = [CGPoint(x: point.x, y: point.y + markerClearance * direction),
                          CGPoint(x: point.x - width / 2 - 20, y: point.y),
                          CGPoint(x: point.x + width / 2 + 20, y: point.y),
                          CGPoint(x: point.x, y: point.y - markerClearance * direction)]
            for x in [width / 2 + 7, size.width / 2, size.width - width / 2 - 7] {
                for y in [height / 2 + 7, size.height / 2, size.height - height / 2 - 7] {
                    points.append(CGPoint(x: x, y: y))
                }
            }
            return points.map(clamp)
        }
        func markerPenalty(_ label: CGPoint) -> CGFloat {
            let bounds = rect(label).insetBy(dx: -12, dy: -12)
            return [origin, destination].reduce(0) { $0 + (bounds.contains($1) ? 10_000 : 0) }
        }
        /// A later city sits to the right of the reference card; an earlier city sits to the left.
        func orderPenalty(_ reference: CGPoint, _ other: CGPoint) -> CGFloat {
            guard offsetMinutes != 0 else { return 0 }
            let later = offsetMinutes > 0
            let ordered = later ? other.x - reference.x : reference.x - other.x
            if ordered <= 1 { return 50_000 }
            let leading = later ? rect(reference) : rect(other)
            let trailing = later ? rect(other) : rect(reference)
            let overlap = leading.maxX - trailing.minX
            return overlap > 0 ? 8_000 + overlap : 0
        }
        let originChoices = candidates(origin, below: true)
        let destinationChoices = candidates(destination, below: false)
        var best = (originChoices[0], destinationChoices[0])
        var bestScore = CGFloat.infinity
        for (i, a) in originChoices.enumerated() {
            for (j, b) in destinationChoices.enumerated() {
                let overlap = rect(a).insetBy(dx: -4, dy: -4).intersects(rect(b)) ? CGFloat(10_000) : 0
                let distance = hypot(a.x - origin.x, a.y - origin.y) + hypot(b.x - destination.x, b.y - destination.y)
                let score = markerPenalty(a) + markerPenalty(b) + overlap + orderPenalty(a, b) + distance + CGFloat(i + j) * 2
                if score < bestScore { bestScore = score; best = (a, b) }
            }
        }
        self.origin = best.0
        self.destination = best.1
    }
}
