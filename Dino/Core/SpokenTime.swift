import Foundation
import CoreGraphics

/// The minute count and reference point used when saying a time, rather than elapsed minutes.
struct SpokenClockReadingHint: Equatable, Sendable {
    let minute: Int
    let language: String

    private var lesson: SpokenTimeLanguage { SpokenTimeCatalog.language(code: language) }
    private var rule: SpokenTimeRule { lesson.rule(minute) }
    var referenceMinute: Int { rule.referenceMinute }

    func spokenHour(for hour: Int) -> Int {
        let named = hour + rule.namedHourOffset
        return ((named - 1) % 12 + 12) % 12 + 1
    }

    var count: Int { abs(minute - referenceMinute) }
    var startMinute: Int { min(minute, referenceMinute) }
    var endMinute: Int { max(minute, referenceMinute) }
    /// Keep the actual minute on the scale, including an exact-minute question.
    var scaleMinutes: [Int] {
        var minutes = Array(stride(from: 0, to: 60, by: 5))
        minutes[DinoTimeReading.labelPosition(minute: minute) / 5] = minute
        return minutes
    }
    var relation: String { rule.relation }
    var scaleLabel: String { rule.scaleLabel ?? DinoTimeWords.number(count, language: language) }
}

/// SwiftUI can probe a view with zero width before its final placement.
/// Insets must never turn that temporary proposal into a negative clock frame.
struct DinoTimeReadingClockLayout {
    let width: CGFloat
    let diameter: CGFloat
    let height: CGFloat
    let center: CGPoint

    init(width proposedWidth: CGFloat, faceSize: CGFloat, minute: Int, language: String,
         shape: AnalogClockShape, showsGuide: Bool, showsSpokenHint: Bool) {
        let width = proposedWidth.isFinite ? max(1, proposedWidth) : 1
        let face = faceSize.isFinite ? max(1, faceSize) : 1
        let extent = SpokenClockGuideLayout.extent(shape: shape) * 2
        let diameter: CGFloat
        let height: CGFloat
        if showsGuide {
            diameter = max(1, width * 0.34)
            height = width * 1.14
        } else if showsSpokenHint {
            diameter = min(max(1, width - 16), face * extent)
            let drawingFace = diameter / extent
            let bounds = SpokenClockGuideLayout.verticalBounds(minute: minute, language: language,
                                                               shape: shape, faceSize: drawingFace)
            height = drawingFace * (bounds.upperBound - bounds.lowerBound) + 24
        } else {
            diameter = min(face, max(1, width - 52))
            height = diameter + 24
        }
        self.width = width
        self.diameter = diameter
        self.height = height
        center = CGPoint(x: width / 2, y: showsGuide ? width * 0.59 : height / 2)
    }
}

enum SpokenClockGuideLayout {
    static func extent(shape: AnalogClockShape, compact: Bool = false) -> Double {
        compact ? 0.84 : 0.86
    }

    static func scaleFontSize(faceSize: Double) -> Double { max(7, faceSize * 0.064) }

    static let arrowRadius = 0.275
    static func ringDiameter(faceSize: Double) -> Double {
        max(scaleFontSize(faceSize: faceSize) * 1.3, faceSize * 0.10) + 2 * max(2, faceSize * 0.014)
    }

    /// Only the rim scale needs outside space; the guide sits entirely inside the face.
    static func verticalBounds(minute: Int, language: String, shape: AnalogClockShape, faceSize: Double,
                               compact: Bool = false) -> ClosedRange<Double> {
        let face = max(1, faceSize)
        let hint = SpokenClockReadingHint(minute: minute, language: language)
        let font = scaleFontSize(faceSize: face)
        var lower = -0.5, upper = 0.5
        for scaleMinute in hint.scaleMinutes {
            let label = SpokenClockReadingHint(minute: scaleMinute, language: language).scaleLabel
            let numeric = label.allSatisfy(\.isNumber)
            let selected = scaleMinute == minute
            let diameter = ringDiameter(faceSize: face)
            // Conservative font metrics; the Canvas uses the exact measured text rectangle.
            let width = selected && numeric ? max(diameter, Double(label.count) * font * 0.72 + 2 * max(2, face * 0.014))
                : Double(label.count) * font * 0.72
            let height = selected && numeric ? width : font * 1.3
            let mark = ClockHandHintGeometry.minuteMark(minute: scaleMinute, shape: shape,
                labelSize: CGSize(width: width / face, height: height / face), gap: max(2 / face, 0.018))
            lower = min(lower, mark.label.y - height / (2 * face))
            upper = max(upper, mark.label.y + height / (2 * face) + (selected && !numeric ? 3 / face : 0))
        }
        let margin = compact ? max(3 / face, 0.025) : max(5 / face, 0.035)
        return (lower - margin)...(upper + margin)
    }
}

/// The teaching clock groups minutes by the construction used in that language.
enum DinoTimeReading {
    enum Region: String, CaseIterable, Sendable {
        case whole, past, beforeHalf, half, afterHalf, to
    }

    static func labelPosition(minute: Int) -> Int { ((minute + 2) / 5 * 5) % 60 }

    /// Keep twelve readable bubbles. Exact-minute answers replace the nearest
    /// five-minute description, so every chosen answer can be reviewed on the face.
    static func explanationTimes(target: ClockTime, rejected: [ClockTime]) -> [ClockTime] {
        var times = stride(from: 0, to: 60, by: 5).map { ClockTime(hour: target.hour, minute: $0) }
        for time in rejected + [target] where time.hour == target.hour {
            times[labelPosition(minute: time.minute) / 5] = time
        }
        return times
    }

    static func region(minute: Int, language: String) -> Region {
        SpokenTimeCatalog.language(code: language).rule(minute).region
    }

    /// Alternatives stay between this hour and the next. Early lessons also
    /// include quarters so four whole-hour answers never require other hours.
    static func distractors<R: RandomNumberGenerator>(target: ClockTime, minuteStep: Int,
                                                       using rng: inout R) -> [ClockTime] {
        let minutes = stride(from: 0, to: 60, by: min(15, max(1, minuteStep)))
        var chosen: [Int] = []
        for minute in minutes.shuffled(using: &rng) {
            let clear = ([target.minute] + chosen).allSatisfy {
                let difference = abs($0 - minute)
                return min(difference, 60 - difference) >= 5
            }
            if clear { chosen.append(minute) }
        }
        return chosen.map { ClockTime(hour: target.hour, minute: $0) }
    }
}

/// One tappable word. "-" means the player leaves that part of the sentence empty.
struct SpokenTimeChoice: Equatable, Hashable, Sendable {
    static let emptyID = "-"
    let id: String
    /// Spoken word, without a capital. The empty choice shows a dash.
    let word: String
    let accessibility: String
}

struct SpokenTimeSlot: Equatable, Sendable, Identifiable {
    let id: String
    let title: String
    let choices: [SpokenTimeChoice]
}

/// The player's picks, in the same order as the language's slots.
struct SpokenTimeAnswer: Equatable, Hashable, Sendable {
    let choiceIDs: [String]
}

/// The choices and scoring policy for one clock in a locale's lesson.
struct SpokenTimePrompt: Equatable, Sendable {
    let slots: [SpokenTimeSlot]
    let correct: SpokenTimeAnswer
    let style: SpokenPhraseStyle
    let acceptsEquivalentPhrase: Bool

    var phrase: String { phrase(for: correct) }

    func phrase(for answer: SpokenTimeAnswer) -> String {
        let words = zip(slots, answer.choiceIDs).compactMap { slot, id in
            slot.choices.first { $0.id == id }?.word
        }
        return style.phrase(words)
    }

    func accepts(_ answer: SpokenTimeAnswer) -> Bool {
        if answer == correct { return true }
        guard acceptsEquivalentPhrase, answer.choiceIDs.count == slots.count,
              zip(slots, answer.choiceIDs).allSatisfy({ slot, id in
                  id == SpokenTimeChoice.emptyID || slot.choices.contains { $0.id == id }
              }) else { return false }
        let said = phrase(for: answer)
        return !said.isEmpty && said == phrase
    }
}

struct SpokenPhraseStyle: Equatable, Sendable {
    var separator = " "
    var capitalizesFirstWord = false
    var lowercasesFollowingWords = false
    var collapsesAdjacentRepeats = false
    var wrapsCompactWords = false

    static let legacy = Self(capitalizesFirstWord: true, lowercasesFollowingWords: true,
                             collapsesAdjacentRepeats: true)

    func displayedWord(_ word: String) -> String {
        capitalizesFirstWord ? word.prefix(1).uppercased() + word.dropFirst() : word
    }

    func phrase(_ words: [String]) -> String {
        let parts = words.reduce(into: [String]()) { result, word in
            if !collapsesAdjacentRepeats || result.last?.lowercased() != word.lowercased() {
                result.append(word)
            }
        }
        guard let first = parts.first else { return "" }
        let head = displayedWord(first)
        return ([head] + parts.dropFirst().map { lowercasesFollowingWords ? $0.lowercased() : $0 })
            .joined(separator: separator)
    }
}

/// A single minute's construction supplies its words, answer keys and visual explanation.
struct SpokenTimeRule: Sendable {
    let tokens: [String]
    let referenceMinute: Int
    let region: DinoTimeReading.Region
    var relation = ""
    var scaleLabel: String?
    var describesMinuteAsDigits = false
    var acceptsEquivalentPhrase = false

    // The tokens "@" and "+" name the current and next hour respectively.
    var namedHourOffset: Int { tokens.contains("+") ? 1 : 0 }
}

/// Clock speech for one language. Register it with AppLanguage, or inherit an existing lesson.
struct SpokenTimeLanguage: Sendable {
    let code: String
    /// Twelve at index 0 for a 12-hour lesson, then the remaining hours.
    let hours: [String]
    let slots: [SpokenSlotSpec]
    let minuteWord: @Sendable (Int) -> String
    let rule: @Sendable (Int) -> SpokenTimeRule
    var tileStyle = SpokenPhraseStyle()
    var descriptionStyle = SpokenPhraseStyle()
    var inflectHour: @Sendable (String, SpokenTimeRule) -> String = { word, _ in word }
    var omitsUnusedSlots = false
    var instructionKey: @Sendable (SpokenTimeRule) -> String? = { _ in nil }
    var promptNotation: DigitalHourNotation?
    var promptHours: [String]?

    func supports(minute: Int) -> Bool { (0..<60).contains(minute) }

    func description(for time: ClockTime, number: (Int) -> String) -> String {
        let reading = rule(time.minute)
        let tokens = resolvedTokens(reading, for: time, hourCount: hours.count)
        let words = zip(slots, tokens).compactMap { slot, id -> String? in
            guard id != SpokenTimeChoice.emptyID else { return nil }
            switch slot {
            case .hour:
                guard let hour = Self.hourValue(id) else { return nil }
                return inflectHour(hours[hour], reading)
            case .words(let spec):
                if reading.describesMinuteAsDigits, spec.id == "minutes", let count = spec.minuteValue(id) {
                    return number(count)
                }
                return spec.words[id] ?? Self.generatedMinuteValue(id).map(minuteWord)
            }
        }
        return descriptionStyle.phrase(words)
    }

    private func resolvedTokens(_ reading: SpokenTimeRule, for time: ClockTime, hourCount: Int) -> [String] {
        precondition(reading.tokens.count == slots.count, "\(code) phrase does not match its slots")
        return reading.tokens.map { token in
            switch token {
            case "@": return "h\(time.hour % hourCount)"
            case "+": return "h\((time.hour + 1) % hourCount)"
            default: return token
            }
        }
    }

    func prompt<R: RandomNumberGenerator>(for time: ClockTime, using rng: inout R) -> SpokenTimePrompt {
        precondition(supports(minute: time.minute))
        let reading = rule(time.minute)
        let tileHours = promptHours ?? hours
        let correctIDs = resolvedTokens(reading, for: time, hourCount: tileHours.count)
        // Three hours in a row, always including the hour the sentence names.
        // The window slides so that hour can sit first, in the middle, or last.
        let namedHour = correctIDs.compactMap(Self.hourValue).first ?? time.hour % tileHours.count
        let shift = Int.random(in: 0...2, using: &rng)
        let windowStart = (namedHour - shift + tileHours.count) % tileHours.count
        let presentedHours = (0..<3).map { (windowStart + $0) % tileHours.count }

        let used = zip(slots, correctIDs).filter { !omitsUnusedSlots || $0.1 != SpokenTimeChoice.emptyID }
        let built = used.map { spec, correct -> SpokenTimeSlot in
            switch spec {
            case .words(let slot):
                var vocabulary = slot.choiceIDs.filter { $0 != SpokenTimeChoice.emptyID }
                if Self.generatedMinuteValue(correct) != nil && !vocabulary.contains(correct) { vocabulary.append(correct) }
                var kept: [String] = correct == SpokenTimeChoice.emptyID ? [] : [correct]
                var distractors = vocabulary.filter { $0 != correct }
                if slot.ordersByMinute {
                    let target = slot.minuteValue(correct) ?? 0
                    distractors.sort { lhs, rhs in
                        let left = abs((slot.minuteValue(lhs) ?? 99) - target)
                        let right = abs((slot.minuteValue(rhs) ?? 99) - target)
                        return left == right ? lhs < rhs : left < right
                    }
                } else {
                    distractors.shuffle(using: &rng)
                }
                while kept.count < 3, !distractors.isEmpty { kept.append(distractors.removeFirst()) }
                var shown = vocabulary.filter { kept.contains($0) }.compactMap { id -> SpokenTimeChoice? in
                    guard let word = slot.words[id] ?? Self.generatedMinuteValue(id).map(minuteWord) else { return nil }
                    return SpokenTimeChoice(id: id, word: word, accessibility: word)
                }
                if slot.ordersByMinute {
                    shown.sort { (slot.minuteValue($0.id) ?? 0) < (slot.minuteValue($1.id) ?? 0) }
                }
                return SpokenTimeSlot(id: slot.id, title: slot.title, choices: shown)
            case .hour(let title):
                let hourChoices = presentedHours.map { hour in
                    let word = inflectHour(tileHours[hour], reading)
                    return SpokenTimeChoice(id: "h\(hour)", word: word, accessibility: word)
                }
                return SpokenTimeSlot(id: "hour", title: title, choices: hourChoices)
            }
        }
        return SpokenTimePrompt(slots: built, correct: SpokenTimeAnswer(choiceIDs: used.map { $0.1 }),
                                style: tileStyle, acceptsEquivalentPhrase: reading.acceptsEquivalentPhrase)
    }

    private static func hourValue(_ id: String) -> Int? {
        id.hasPrefix("h") ? Int(id.dropFirst()) : nil
    }

    fileprivate static func generatedMinuteValue(_ id: String) -> Int? {
        id.hasPrefix("m") ? Int(id.dropFirst()) : nil
    }
}

enum SpokenTimeCatalog {
    static func language(code: String) -> SpokenTimeLanguage { AppLanguage.resolved(code).spokenTime }
}

enum SpokenSlotSpec: Sendable {
    case words(SpokenWordSlot)
    case hour(title: String)
}

struct SpokenWordSlot: Sendable {
    let id: String
    let title: String
    let choiceIDs: [String]
    let words: [String: String]
    var minuteValues: [String: Int] = [:]
    var ordersByMinute: Bool { !minuteValues.isEmpty }

    func minuteValue(_ id: String) -> Int? { minuteValues[id] ?? SpokenTimeLanguage.generatedMinuteValue(id) }
}

extension SpokenTimeLanguage {
    static let filipino = Self(
        code: "fil", hours: ["alas-dose", "ala-una", "alas-dos", "alas-tres", "alas-kuwatro", "alas-singko",
                             "alas-seis", "alas-siyete", "alas-otso", "alas-nuwebe", "alas-diyes", "alas-onse"],
        slots: [
            .hour(title: "Oras"),
            .words(.init(id: "minutes", title: "Minuto", choiceIDs: (1..<60).map { "m\($0)" },
                         words: ["m15": "y kinse", "m30": "y medya"], minuteValues: ["m1": 1]))
        ],
        minuteWord: { "at \(filipinoCount($0, unit: "minuto"))" },
        rule: { minute in
            switch minute {
            case 0:
                .init(tokens: ["@", "-"], referenceMinute: 0, region: .whole)
            case 15:
                .init(tokens: ["@", "m15"], referenceMinute: 0, region: .past, relation: "y kinse", scaleLabel: "¼")
            case 30:
                .init(tokens: ["@", "m30"], referenceMinute: 0, region: .half, relation: "y medya", scaleLabel: "½")
            default:
                .init(tokens: ["@", "m\(minute)"], referenceMinute: 0, region: .past, relation: "pagkalipas")
            }
        },
        tileStyle: .init(wrapsCompactWords: true),
        omitsUnusedSlots: true
    )

    private static let filipinoNumbers = [
        "sero", "isa", "dalawa", "tatlo", "apat", "lima", "anim", "pito", "walo", "siyam", "sampu",
        "labing-isa", "labindalawa", "labintatlo", "labing-apat", "labinlima", "labing-anim",
        "labimpito", "labingwalo", "labinsiyam"
    ]
    private static let filipinoTens = ["dalawampu", "tatlumpu", "apatnapu", "limampu", "animnapu",
                                       "pitumpu", "walumpu", "siyamnapu"]

    static func filipinoCount(_ number: Int, unit: String) -> String {
        let word: String
        switch number {
        case 0..<20:
            word = filipinoNumbers[number]
        case 20..<100:
            let tens = filipinoTens[number / 10 - 2]
            word = number.isMultiple(of: 10) ? tens : "\(tens)’t \(filipinoNumbers[number % 10])"
        default:
            return "\(number) \(unit)"
        }
        let linker = word.hasSuffix("m") || word.hasSuffix("t") ? " na " : "ng "
        return word + linker + unit
    }

    static let malay = Self(
        code: "ms", hours: ([12] + Array(1...11)).map { "pukul \(malayNumber($0))" },
        slots: [
            .hour(title: "Pukul"),
            .words(.init(id: "minutes", title: "Minit", choiceIDs: (1..<60).map { "m\($0)" },
                         words: ["m15": "suku", "m30": "setengah"], minuteValues: ["m1": 1]))
        ],
        minuteWord: { "\(malayNumber($0)) minit" },
        rule: { minute in
            switch minute {
            case 0:
                .init(tokens: ["@", "-"], referenceMinute: 0, region: .whole)
            case 15:
                .init(tokens: ["@", "m15"], referenceMinute: 0, region: .past, relation: "suku", scaleLabel: "¼")
            case 30:
                .init(tokens: ["@", "m30"], referenceMinute: 0, region: .half, relation: "setengah", scaleLabel: "½")
            default:
                .init(tokens: ["@", "m\(minute)"], referenceMinute: 0, region: .past, relation: "selepas")
            }
        },
        tileStyle: .init(wrapsCompactWords: true),
        omitsUnusedSlots: true
    )

    private static let malayDigits = ["sifar", "satu", "dua", "tiga", "empat", "lima", "enam", "tujuh", "lapan", "sembilan"]

    private static func malayNumber(_ number: Int) -> String {
        switch number {
        case 0...9: return malayDigits[number]
        case 10: return "sepuluh"
        case 11: return "sebelas"
        case 12...19: return "\(malayDigits[number - 10]) belas"
        default:
            let tens = "\(malayDigits[number / 10]) puluh"
            return number.isMultiple(of: 10) ? tens : "\(tens) \(malayDigits[number % 10])"
        }
    }

    static func malayDigitalTime(_ time: ClockTime) -> String {
        let hour = time.hour == 0 ? 12 : time.hour
        let minutes = time.minute == 0 ? "" : " \(malayNumber(time.minute)) minit"
        let midnight = time.hour == 0 ? " tengah malam" : ""
        return "pukul \(malayNumber(hour))\(minutes)\(midnight)"
    }

    static let thai = Self(
        code: "th", hours: [thaiHour(12)] + (1...11).map(thaiHour),
        slots: [
            .hour(title: "ชั่วโมง"),
            .words(.init(id: "minutes", title: "นาที", choiceIDs: (1..<60).map { "m\($0)" }, words: [:]))
        ],
        minuteWord: { "\(thaiNumber($0))นาที" },
        rule: { minute in
            .init(tokens: ["@", minute == 0 ? "-" : "m\(minute)"], referenceMinute: 0,
                  region: minute == 0 ? .whole : minute == 30 ? .half : .past)
        },
        tileStyle: .init(wrapsCompactWords: true),
        omitsUnusedSlots: true,
        promptNotation: .twentyFour,
        promptHours: (0..<24).map(thaiHour)
    )

    static func thaiDigitalTime(_ time: ClockTime) -> String {
        let hour = thaiHour(time.hour)
        return time.minute == 0 ? hour : "\(hour) \(thaiNumber(time.minute))นาที"
    }

    private static func thaiHour(_ hour: Int) -> String {
        "\(thaiNumber(hour))นาฬิกา"
    }

    /// Clock readings use values from 0 to 59, with เอ็ด at the end of compound numbers.
    private static func thaiNumber(_ value: Int) -> String {
        let digits = ["ศูนย์", "หนึ่ง", "สอง", "สาม", "สี่", "ห้า", "หก", "เจ็ด", "แปด", "เก้า"]
        if value < 10 { return digits[value] }
        let tens = ["", "สิบ", "ยี่สิบ", "สามสิบ", "สี่สิบ", "ห้าสิบ"]
        let ones = value % 10
        let ending = ones == 0 ? "" : (ones == 1 ? "เอ็ด" : digits[ones])
        return tens[value / 10] + ending
    }

    static let indonesian = Self(
        code: "id", hours: (0..<12).map { indonesianNumber($0 == 0 ? 12 : $0) },
        slots: [
            .hour(title: "Jam"),
            .words(.init(id: "direction", title: "Kata penghubung", choiceIDs: ["past", "to", "exact"],
                         words: ["past": "lewat", "to": "kurang", "exact": "tepat"])),
            .words(.init(id: "minutes", title: "Menit", choiceIDs: (1..<30).map { "m\($0)" },
                         words: ["m15": "seperempat"], minuteValues: ["m15": 15]))
        ],
        minuteWord: { "\(indonesianNumber($0)) menit" },
        rule: { minute in
            switch minute {
            case 0:
                .init(tokens: ["@", "exact", "-"], referenceMinute: 0, region: .whole)
            case 30:
                .init(tokens: ["+", "-", "-"], referenceMinute: 60, region: .half,
                      relation: "setengah", scaleLabel: "½")
            case 31...59:
                .init(tokens: ["+", "to", "m\(60 - minute)"], referenceMinute: 60, region: .to,
                      relation: "kurang", scaleLabel: minute == 45 ? "¼" : nil)
            default:
                .init(tokens: ["@", "past", "m\(minute)"], referenceMinute: 0, region: .past,
                      relation: "lewat", scaleLabel: minute == 15 ? "¼" : nil)
            }
        },
        tileStyle: .init(wrapsCompactWords: true),
        inflectHour: { hour, rule in rule.region == .half ? "pukul setengah \(hour)" : "pukul \(hour)" },
        omitsUnusedSlots: true
    )

    private static func indonesianNumber(_ value: Int) -> String {
        let small = ["nol", "satu", "dua", "tiga", "empat", "lima", "enam", "tujuh", "delapan", "sembilan",
                     "sepuluh", "sebelas"]
        if value < 12 { return small[value] }
        if value < 20 { return "\(small[value - 10]) belas" }
        let tens = "\(small[value / 10]) puluh"
        let ones = value % 10
        return ones == 0 ? tens : "\(tens) \(small[ones])"
    }

    static func indonesianDigitalTime(_ time: ClockTime) -> String {
        let hour = "pukul \(indonesianNumber(time.hour))"
        return time.minute == 0 ? hour : "\(hour) lewat \(indonesianNumber(time.minute)) menit"
    }

    static let telugu = Self(
        code: "te", hours: [teluguNumbers[12]] + Array(teluguNumbers[1...11]),
        slots: [
            .hour(title: "గంట"),
            .words(.init(id: "minutes", title: "నిమిషాలు", choiceIDs: (1..<45).map { "m\($0)" },
                         words: [:], minuteValues: ["m1": 1])),
            .words(.init(id: "remaining", title: "ఇంకా ఎంత?", choiceIDs: (1...15).map { "r\($0)" },
                         words: Dictionary(uniqueKeysWithValues: (1...15).map { minute in
                             let duration = minute == 15 ? "పావుగంట" : teluguMinutes(minute)
                             return ("r\(minute)", "\(duration) \(minute == 1 || minute == 15 ? "ఉంది" : "ఉన్నాయి")")
                         }), minuteValues: Dictionary(uniqueKeysWithValues: (1...15).map { ("r\($0)", $0) })))
        ],
        minuteWord: { teluguMinutes($0) },
        rule: { minute in
            switch minute {
            case 0:
                .init(tokens: ["@", "-", "-"], referenceMinute: 0, region: .whole)
            case 15:
                .init(tokens: ["@", "-", "-"], referenceMinute: 0, region: .past, relation: "పావుగంట", scaleLabel: "¼")
            case 30:
                .init(tokens: ["@", "-", "-"], referenceMinute: 0, region: .half, relation: "అరగంట", scaleLabel: "½")
            case 45...59:
                .init(tokens: ["+", "-", "r\(60 - minute)"], referenceMinute: 60, region: .to, relation: "మిగిలింది",
                      scaleLabel: minute == 45 ? "¼" : nil)
            default:
                .init(tokens: ["@", "m\(minute)", "-"], referenceMinute: 0, region: .past, relation: "దాటి")
            }
        },
        tileStyle: .init(wrapsCompactWords: true),
        inflectHour: { hour, rule in
            let clockHour = hour == "ఒకటి" ? "ఒంటి గంట" : "\(hour) గంటలు"
            switch rule.region {
            case .whole: return clockHour
            case .half: return teluguHalfHours[hour]!
            case .to: return "\(hour == "ఒకటి" ? "ఒంటి గంటకు" : "\(hour) గంటలకు") ఇంకా"
            case .past where rule.scaleLabel == "¼": return "\(clockHour) దాటి పావుగంట"
            default: return hour == "ఒకటి" ? clockHour : "\(hour) గంటల"
            }
        },
        omitsUnusedSlots: true
    )

    private static let teluguNumbers = [
        "సున్నా", "ఒకటి", "రెండు", "మూడు", "నాలుగు", "ఐదు", "ఆరు", "ఏడు", "ఎనిమిది", "తొమ్మిది",
        "పది", "పదకొండు", "పన్నెండు", "పదమూడు", "పద్నాలుగు", "పదిహేను", "పదహారు", "పదిహేడు", "పద్దెనిమిది", "పంతొమ్మిది",
        "ఇరవై", "ఇరవై ఒకటి", "ఇరవై రెండు", "ఇరవై మూడు", "ఇరవై నాలుగు", "ఇరవై ఐదు", "ఇరవై ఆరు", "ఇరవై ఏడు", "ఇరవై ఎనిమిది", "ఇరవై తొమ్మిది",
        "ముప్పై", "ముప్పై ఒకటి", "ముప్పై రెండు", "ముప్పై మూడు", "ముప్పై నాలుగు", "ముప్పై ఐదు", "ముప్పై ఆరు", "ముప్పై ఏడు", "ముప్పై ఎనిమిది", "ముప్పై తొమ్మిది",
        "నలభై", "నలభై ఒకటి", "నలభై రెండు", "నలభై మూడు", "నలభై నాలుగు", "నలభై ఐదు", "నలభై ఆరు", "నలభై ఏడు", "నలభై ఎనిమిది", "నలభై తొమ్మిది",
        "యాభై", "యాభై ఒకటి", "యాభై రెండు", "యాభై మూడు", "యాభై నాలుగు", "యాభై ఐదు", "యాభై ఆరు", "యాభై ఏడు", "యాభై ఎనిమిది", "యాభై తొమ్మిది"
    ]

    private static let teluguHalfHours = Dictionary(uniqueKeysWithValues: zip(teluguNumbers[1...12], [
        "ఒంటిన్నర", "రెండున్నర", "మూడున్నర", "నాలుగున్నర", "ఐదున్నర", "ఆరున్నర",
        "ఏడున్నర", "ఎనిమిదిన్నర", "తొమ్మిదిన్నర", "పదిన్నర", "పదకొండున్నర", "పన్నెండున్నర"
    ]))

    private static func teluguMinutes(_ minute: Int) -> String {
        if minute == 1 { return "ఒక నిమిషం" }
        if minute > 20 && minute % 10 == 1 {
            return "\(teluguNumbers[minute - 1]) ఒక్క నిమిషం"
        }
        return "\(teluguNumbers[minute]) నిమిషాలు"
    }

    static func teluguDigitalTime(_ time: ClockTime) -> String {
        if time.hour == 0 {
            return time.minute == 0 ? "అర్ధరాత్రి" : "అర్ధరాత్రి దాటి \(teluguMinutes(time.minute))"
        }
        if time.hour == 12 && time.minute == 0 { return "మధ్యాహ్నం పన్నెండు గంటలు" }
        let hour = teluguNumbers[time.hour]
        if time.hour == 1 {
            return time.minute == 0 ? "ఒంటి గంట" : "ఒంటి గంట \(teluguMinutes(time.minute))"
        }
        return time.minute == 0 ? "\(hour) గంటలు" : "\(hour) గంటల \(teluguMinutes(time.minute))"
    }

    static let tamil = Self(
        code: "ta", hours: [tamilNumbers[12]] + Array(tamilNumbers[1...11]),
        slots: [
            .hour(title: "மணி"),
            .words(.init(id: "minutes", title: "நிமிடம்", choiceIDs: (1..<45).map { "m\($0)" },
                         words: [:], minuteValues: ["m1": 1])),
            .words(.init(id: "remaining", title: "மீதமுள்ள நேரம்", choiceIDs: (1...14).map { "r\($0)" },
                         words: Dictionary(uniqueKeysWithValues: (1...14).map {
                             ("r\($0)", "\(tamilMinutes($0)) உள்ளது")
                         }), minuteValues: Dictionary(uniqueKeysWithValues: (1...14).map { ("r\($0)", $0) })))
        ],
        minuteWord: { tamilMinutes($0) },
        rule: { minute in
            switch minute {
            case 0:
                .init(tokens: ["@", "-", "-"], referenceMinute: 0, region: .whole)
            case 15:
                .init(tokens: ["@", "-", "-"], referenceMinute: 0, region: .past, relation: "கால்", scaleLabel: "¼")
            case 30:
                .init(tokens: ["@", "-", "-"], referenceMinute: 0, region: .half, relation: "அரை", scaleLabel: "½")
            case 45:
                .init(tokens: ["@", "-", "-"], referenceMinute: 0, region: .past, relation: "முக்கால்", scaleLabel: "¾")
            case 46...59:
                .init(tokens: ["+", "-", "r\(60 - minute)"], referenceMinute: 60, region: .to, relation: "மீதி")
            default:
                .init(tokens: ["@", "m\(minute)", "-"], referenceMinute: 0, region: .past, relation: "கடந்தது")
            }
        },
        tileStyle: .init(wrapsCompactWords: true),
        inflectHour: { hour, rule in
            switch rule.scaleLabel {
            case "¼": return "\(tamilFractionStems[hour]!)கால் மணி"
            case "½": return "\(tamilHalfHours[hour]!) மணி"
            case "¾": return "\(tamilFractionStems[hour]!) முக்கால் மணி"
            default:
                let clockHour = tamilClockHour(hour)
                return rule.region == .to ? "\(clockHour)யாக இன்னும்" : clockHour
            }
        },
        omitsUnusedSlots: true
    )

    private static let tamilNumbers = [
        "பூஜ்ஜியம்", "ஒன்று", "இரண்டு", "மூன்று", "நான்கு", "ஐந்து", "ஆறு", "ஏழு", "எட்டு", "ஒன்பது",
        "பத்து", "பதினொன்று", "பன்னிரண்டு", "பதின்மூன்று", "பதினான்கு", "பதினைந்து", "பதினாறு", "பதினேழு", "பதினெட்டு", "பத்தொன்பது",
        "இருபது", "இருபத்தொன்று", "இருபத்திரண்டு", "இருபத்து மூன்று", "இருபத்து நான்கு", "இருபத்தைந்து", "இருபத்தாறு", "இருபத்தேழு", "இருபத்தெட்டு", "இருபத்தொன்பது",
        "முப்பது", "முப்பத்தொன்று", "முப்பத்திரண்டு", "முப்பத்து மூன்று", "முப்பத்து நான்கு", "முப்பத்தைந்து", "முப்பத்தாறு", "முப்பத்தேழு", "முப்பத்தெட்டு", "முப்பத்தொன்பது",
        "நாற்பது", "நாற்பத்தொன்று", "நாற்பத்திரண்டு", "நாற்பத்து மூன்று", "நாற்பத்து நான்கு", "நாற்பத்தைந்து", "நாற்பத்தாறு", "நாற்பத்தேழு", "நாற்பத்தெட்டு", "நாற்பத்தொன்பது",
        "ஐம்பது", "ஐம்பத்தொன்று", "ஐம்பத்திரண்டு", "ஐம்பத்து மூன்று", "ஐம்பத்து நான்கு", "ஐம்பத்தைந்து", "ஐம்பத்தாறு", "ஐம்பத்தேழு", "ஐம்பத்தெட்டு", "ஐம்பத்தொன்பது"
    ]

    private static let tamilFractionStems = Dictionary(uniqueKeysWithValues: zip(tamilNumbers[1...12], [
        "ஒன்றே", "இரண்டே", "மூன்றே", "நாலே", "ஐந்தே", "ஆறே",
        "ஏழே", "எட்டே", "ஒன்பதே", "பத்தே", "பதினொன்றே", "பன்னிரண்டே"
    ]))

    private static let tamilHalfHours = Dictionary(uniqueKeysWithValues: zip(tamilNumbers[1...12], [
        "ஒன்றரை", "இரண்டரை", "மூன்றரை", "நான்கரை", "ஐந்தரை", "ஆறரை",
        "ஏழரை", "எட்டரை", "ஒன்பதரை", "பத்தரை", "பதினொன்றரை", "பன்னிரண்டரை"
    ]))

    private static func tamilClockHour(_ number: String) -> String {
        "\(number == "ஒன்று" ? "ஒரு" : number) மணி"
    }

    private static func tamilMinutes(_ minute: Int) -> String {
        "\(minute == 1 ? "ஒரு" : tamilNumbers[minute]) நிமிடம்"
    }

    static func tamilDigitalTime(_ time: ClockTime) -> String {
        let hour = tamilClockHour(tamilNumbers[time.hour])
        if time.hour == 0 {
            return time.minute == 0 ? "நள்ளிரவு" : "நள்ளிரவு கடந்து \(tamilMinutes(time.minute))"
        }
        if time.hour == 12 && time.minute == 0 { return "நண்பகல் \(hour)" }
        return time.minute == 0 ? hour : "\(hour) \(tamilMinutes(time.minute))"
    }

    static let odia = Self(
        code: "or", hours: [odiaClockHour(12)] + (1...11).map(odiaClockHour),
        slots: [
            .hour(title: "ଘଣ୍ଟା"),
            .words(.init(id: "minutes", title: "କେତେ ମିନିଟ୍", choiceIDs: (1..<45).map { "m\($0)" },
                         words: [:], minuteValues: ["m1": 1])),
            .words(.init(id: "remaining", title: "ବାକି ସମୟ", choiceIDs: (1...15).map { "r\($0)" },
                         words: Dictionary(uniqueKeysWithValues: (1...15).map { ("r\($0)", "\(odiaMinute($0)) ବାକି") }),
                         minuteValues: Dictionary(uniqueKeysWithValues: (1...15).map { ("r\($0)", $0) })))
        ],
        minuteWord: { odiaMinute($0) },
        rule: { minute in
            switch minute {
            case 0:
                .init(tokens: ["@", "-", "-"], referenceMinute: 0, region: .whole)
            case 30:
                .init(tokens: ["@", "-", "-"], referenceMinute: 0, region: .half, relation: "ସାଢ଼େ", scaleLabel: "½")
            case 45...59:
                .init(tokens: ["+", "-", "r\(60 - minute)"], referenceMinute: 60, region: .to, relation: "ବାକି")
            default:
                .init(tokens: ["@", "m\(minute)", "-"], referenceMinute: 0, region: .past, relation: "ପରେ")
            }
        },
        tileStyle: .init(wrapsCompactWords: true),
        inflectHour: { hour, rule in
            switch rule.region {
            case .half:
                switch hour {
                case "ଗୋଟାଏ": return "ଦେଢ଼ଟା"
                case "ଦୁଇଟା": return "ଅଢ଼େଇଟା"
                default: return "ସାଢ଼େ \(hour)"
                }
            case .to: return "\(hour) ବାଜିବାକୁ"
            default: return hour
            }
        },
        omitsUnusedSlots: true
    )

    private static let odiaNumbers = [
        "ଶୂନ୍ୟ", "ଏକ", "ଦୁଇ", "ତିନି", "ଚାରି", "ପାଞ୍ଚ", "ଛଅ", "ସାତ", "ଆଠ", "ନଅ",
        "ଦଶ", "ଏଗାର", "ବାର", "ତେର", "ଚଉଦ", "ପନ୍ଦର", "ଷୋହଳ", "ସତର", "ଅଠର", "ଉଣେଇଶ",
        "କୋଡ଼ିଏ", "ଏକୋଇଶ", "ବାଇଶି", "ତେଇଶି", "ଚବିଶି", "ପଚିଶି", "ଛବିଶି", "ସତେଇଶି", "ଅଠାଇଶି", "ଅଣତିରିଶି",
        "ତିରିଶି", "ଏକତିରିଶି", "ବତିଶି", "ତେତିଶି", "ଚଉତିରିଶି", "ପଇଁତିରିଶି", "ଛତିଶି", "ସଇଁତିରିଶି", "ଅଠତିରିଶି", "ଅଣଚାଳିଶି",
        "ଚାଳିଶି", "ଏକଚାଳିଶି", "ବୟାଳିଶି", "ତେୟାଳିଶି", "ଚଉରାଳିଶି", "ପଇଁଚାଳିଶି", "ଛୟାଳିଶି", "ସତଚାଳିଶି", "ଅଠଚାଳିଶି", "ଅଣଚାଶ",
        "ପଚାଶ", "ଏକାବନ", "ବାଉନ", "ତେପନ", "ଚଉବନ", "ପଞ୍ଚାବନ", "ଛପନ", "ସତାବନ", "ଅଠାବନ", "ଅଣଷଠି"
    ]

    private static func odiaClockHour(_ hour: Int) -> String {
        hour == 1 ? "ଗୋଟାଏ" : "\(odiaNumbers[hour])ଟା"
    }

    private static func odiaMinute(_ minute: Int) -> String {
        "\(minute == 1 ? "ଗୋଟିଏ" : odiaNumbers[minute]) ମିନିଟ୍"
    }

    static func odiaDigitalTime(_ time: ClockTime) -> String {
        if time.hour == 0 && time.minute == 0 { return "ମଧ୍ୟରାତି" }
        let hour = time.hour == 0 ? "\(odiaNumbers[0]) ଘଣ୍ଟା" : odiaClockHour(time.hour)
        return time.minute == 0 ? hour : "\(hour) \(odiaMinute(time.minute))"
    }

    static let malayalam = Self(
        code: "ml", hours: [malayalamNumbers[12]] + Array(malayalamNumbers[1...11]),
        slots: [
            .hour(title: "മണി"),
            .words(.init(id: "minutes", title: "മിനിറ്റ്", choiceIDs: (1..<45).map { "m\($0)" },
                         words: [:], minuteValues: ["m1": 1])),
            .words(.init(id: "remaining", title: "ബാക്കിയുള്ള സമയം", choiceIDs: (1...15).map { "r\($0)" },
                         words: Dictionary(uniqueKeysWithValues: (1...15).map { minute in
                             ("r\(minute)", minute == 15 ? "കാൽ മണിക്കൂർ ബാക്കി" : "\(malayalamMinute(minute)) ബാക്കി")
                         }), minuteValues: Dictionary(uniqueKeysWithValues: (1...15).map { ("r\($0)", $0) })))
        ],
        minuteWord: { malayalamMinute($0) },
        rule: { minute in
            switch minute {
            case 0:
                .init(tokens: ["@", "-", "-"], referenceMinute: 0, region: .whole)
            case 15:
                .init(tokens: ["@", "-", "-"], referenceMinute: 0, region: .past, relation: "കാൽ", scaleLabel: "¼")
            case 30:
                .init(tokens: ["@", "-", "-"], referenceMinute: 0, region: .half, relation: "അര", scaleLabel: "½")
            case 45:
                .init(tokens: ["+", "-", "r15"], referenceMinute: 60, region: .to, relation: "ബാക്കി", scaleLabel: "¼")
            case 46...59:
                .init(tokens: ["+", "-", "r\(60 - minute)"], referenceMinute: 60, region: .to, relation: "ബാക്കി")
            default:
                .init(tokens: ["@", "m\(minute)", "-"], referenceMinute: 0, region: .past, relation: "കഴിഞ്ഞ്")
            }
        },
        tileStyle: .init(wrapsCompactWords: true),
        inflectHour: { hour, rule in
            if rule.scaleLabel == "¼", rule.region == .past { return malayalamQuarterPast[hour]! }
            if rule.region == .half { return malayalamHalfPast[hour]! }
            let clockHour = hour == "ഒന്ന്" ? "ഒരു" : hour
            if rule.region == .to { return "\(clockHour) മണിയാകാൻ" }
            if rule.region == .past { return "\(clockHour) മണി കഴിഞ്ഞ്" }
            return "\(clockHour) മണി"
        },
        omitsUnusedSlots: true
    )

    private static let malayalamNumbers = [
        "പൂജ്യം", "ഒന്ന്", "രണ്ട്", "മൂന്ന്", "നാല്", "അഞ്ച്", "ആറ്", "ഏഴ്", "എട്ട്", "ഒമ്പത്",
        "പത്ത്", "പതിനൊന്ന്", "പന്ത്രണ്ട്", "പതിമൂന്ന്", "പതിനാല്", "പതിനഞ്ച്", "പതിനാറ്", "പതിനേഴ്", "പതിനെട്ട്", "പത്തൊമ്പത്",
        "ഇരുപത്", "ഇരുപത്തൊന്ന്", "ഇരുപത്തിരണ്ട്", "ഇരുപത്തിമൂന്ന്", "ഇരുപത്തിനാല്", "ഇരുപത്തഞ്ച്", "ഇരുപത്തിയാറ്", "ഇരുപത്തിയേഴ്", "ഇരുപത്തിയെട്ട്", "ഇരുപത്തൊമ്പത്",
        "മുപ്പത്", "മുപ്പത്തൊന്ന്", "മുപ്പത്തിരണ്ട്", "മുപ്പത്തിമൂന്ന്", "മുപ്പത്തിനാല്", "മുപ്പത്തഞ്ച്", "മുപ്പത്തിയാറ്", "മുപ്പത്തിയേഴ്", "മുപ്പത്തിയെട്ട്", "മുപ്പത്തൊമ്പത്",
        "നാൽപ്പത്", "നാൽപ്പത്തൊന്ന്", "നാൽപ്പത്തിരണ്ട്", "നാൽപ്പത്തിമൂന്ന്", "നാൽപ്പത്തിനാല്", "നാൽപ്പത്തഞ്ച്", "നാൽപ്പത്തിയാറ്", "നാൽപ്പത്തിയേഴ്", "നാൽപ്പത്തിയെട്ട്", "നാൽപ്പത്തൊമ്പത്",
        "അമ്പത്", "അമ്പത്തൊന്ന്", "അമ്പത്തിരണ്ട്", "അമ്പത്തിമൂന്ന്", "അമ്പത്തിനാല്", "അമ്പത്തഞ്ച്", "അമ്പത്തിയാറ്", "അമ്പത്തിയേഴ്", "അമ്പത്തിയെട്ട്", "അമ്പത്തൊമ്പത്"
    ]

    private static let malayalamQuarterPast = Dictionary(uniqueKeysWithValues: zip(malayalamNumbers[1...12], [
        "ഒന്നേകാൽ", "രണ്ടേകാൽ", "മൂന്നേകാൽ", "നാലേകാൽ", "അഞ്ചേകാൽ", "ആറേകാൽ",
        "ഏഴേകാൽ", "എട്ടേകാൽ", "ഒമ്പതേകാൽ", "പത്തേകാൽ", "പതിനൊന്നേകാൽ", "പന്ത്രണ്ടേകാൽ"
    ]))

    private static let malayalamHalfPast = Dictionary(uniqueKeysWithValues: zip(malayalamNumbers[1...12], [
        "ഒന്നര", "രണ്ടര", "മൂന്നര", "നാലര", "അഞ്ചര", "ആറര",
        "ഏഴര", "എട്ടര", "ഒമ്പതര", "പത്തര", "പതിനൊന്നര", "പന്ത്രണ്ടര"
    ]))

    private static func malayalamMinute(_ minute: Int) -> String {
        "\(minute == 1 ? "ഒരു" : malayalamNumbers[minute]) മിനിറ്റ്"
    }

    static func malayalamDigitalTime(_ time: ClockTime) -> String {
        let hour: String
        switch time.hour {
        case 0: hour = "അർധരാത്രി"
        case 1: hour = "ഒരു മണി"
        case 12: hour = "ഉച്ചയ്ക്ക് പന്ത്രണ്ട് മണി"
        default: hour = "\(malayalamNumbers[time.hour]) മണി"
        }
        return time.minute == 0 ? hour : "\(hour) കഴിഞ്ഞ് \(malayalamMinute(time.minute))"
    }

    static let gujarati = Self(
        code: "gu", hours: [gujaratiNumbers[12]] + Array(gujaratiNumbers[1...11]),
        slots: [
            .words(.init(id: "quarter", title: "પા કલાક", choiceIDs: ["past", "to"],
                         words: ["past": "સવા", "to": "પોણા"])),
            .hour(title: "કલાક"),
            .words(.init(id: "minutes", title: "મિનિટ", choiceIDs: (1..<60).map { "m\($0)" },
                         words: [:], minuteValues: ["m1": 1]))
        ],
        minuteWord: { "\(gujaratiNumbers[$0]) મિનિટ" },
        rule: { minute in
            switch minute {
            case 0:
                .init(tokens: ["-", "@", "-"], referenceMinute: 0, region: .whole)
            case 15:
                .init(tokens: ["past", "@", "-"], referenceMinute: 0, region: .past, relation: "સવા", scaleLabel: "¼")
            case 30:
                .init(tokens: ["-", "@", "-"], referenceMinute: 0, region: .half, scaleLabel: "½")
            case 45:
                .init(tokens: ["to", "+", "-"], referenceMinute: 60, region: .to, relation: "પોણા", scaleLabel: "¼")
            default:
                .init(tokens: ["-", "@", "m\(minute)"], referenceMinute: 0, region: .past, relation: "વાગીને")
            }
        },
        tileStyle: .init(wrapsCompactWords: true),
        inflectHour: { hour, rule in
            switch rule.region {
            case .half:
                switch hour {
                case "એક": return "દોઢ વાગ્યો"
                case "બે": return "અઢી વાગ્યા"
                default: return "સાડા \(hour) વાગ્યા"
                }
            case .to where hour == "એક":
                return "વાગ્યો"
            default:
                if rule.tokens[2] != "-" { return "\(hour) વાગીને" }
                return hour == "એક" ? "એક વાગ્યો" : "\(hour) વાગ્યા"
            }
        },
        omitsUnusedSlots: true
    )

    private static let gujaratiNumbers = [
        "શૂન્ય", "એક", "બે", "ત્રણ", "ચાર", "પાંચ", "છ", "સાત", "આઠ", "નવ",
        "દસ", "અગિયાર", "બાર", "તેર", "ચૌદ", "પંદર", "સોળ", "સત્તર", "અઢાર", "ઓગણીસ",
        "વીસ", "એકવીસ", "બાવીસ", "તેવીસ", "ચોવીસ", "પચ્ચીસ", "છવ્વીસ", "સત્તાવીસ", "અઠ્ઠાવીસ", "ઓગણત્રીસ",
        "ત્રીસ", "એકત્રીસ", "બત્રીસ", "તેત્રીસ", "ચોત્રીસ", "પાંત્રીસ", "છત્રીસ", "સાડત્રીસ", "અડત્રીસ", "ઓગણચાલીસ",
        "ચાલીસ", "એકતાલીસ", "બેતાલીસ", "ત્રેતાલીસ", "ચુંમાલીસ", "પિસ્તાલીસ", "છેતાલીસ", "સુડતાલીસ", "અડતાલીસ", "ઓગણપચાસ",
        "પચાસ", "એકાવન", "બાવન", "ત્રેપન", "ચોપન", "પંચાવન", "છપ્પન", "સત્તાવન", "અઠ્ઠાવન", "ઓગણસાઠ"
    ]

    static func gujaratiDigitalTime(_ time: ClockTime) -> String {
        let hour = gujaratiNumbers[time.hour]
        if time.minute == 0 {
            if time.hour == 0 { return "મધરાત" }
            return time.hour == 1 ? "એક વાગ્યો" : "\(hour) વાગ્યા"
        }
        return "\(hour) વાગીને \(gujaratiNumbers[time.minute]) મિનિટ"
    }

    static let kannada = Self(
        code: "kn", hours: [kannadaNumbers[12]] + Array(kannadaNumbers[1...11]),
        slots: [
            .hour(title: "ಗಂಟೆ"),
            .words(.init(id: "minutes", title: "ಕಳೆದ ನಿಮಿಷಗಳು",
                         choiceIDs: ["quarter"] + (1...44).filter { $0 != 15 && $0 != 30 }.map { "m\($0)" },
                         words: ["quarter": "ಕಾಲು"], minuteValues: ["quarter": 15])),
            .words(.init(id: "remaining", title: "ಉಳಿದ ನಿಮಿಷಗಳು",
                         choiceIDs: ["quarterTo"] + (1...14).map { "r\($0)" },
                         words: Dictionary(uniqueKeysWithValues: [("quarterTo", "ಕಾಲು ಕಡಿಮೆ")] +
                            (1...14).map { ("r\($0)", "\(kannadaNumbers[$0]) ನಿಮಿಷ ಬಾಕಿ") }),
                         minuteValues: Dictionary(uniqueKeysWithValues: [("quarterTo", 15)] +
                            (1...14).map { ("r\($0)", $0) })))
        ],
        minuteWord: { "\(kannadaNumbers[$0]) ನಿಮಿಷ" },
        rule: { minute in
            switch minute {
            case 0:
                .init(tokens: ["@", "-", "-"], referenceMinute: 0, region: .whole)
            case 15:
                .init(tokens: ["@", "quarter", "-"], referenceMinute: 0, region: .past, relation: "ಕಾಲು", scaleLabel: "¼")
            case 30:
                .init(tokens: ["@", "-", "-"], referenceMinute: 0, region: .half, scaleLabel: "½")
            case 45:
                .init(tokens: ["+", "-", "quarterTo"], referenceMinute: 60, region: .to, relation: "ಕಡಿಮೆ", scaleLabel: "¼")
            case 46...59:
                .init(tokens: ["+", "-", "r\(60 - minute)"], referenceMinute: 60, region: .to, relation: "ಬಾಕಿ")
            default:
                .init(tokens: ["@", "m\(minute)", "-"], referenceMinute: 0, region: .past, relation: "ಕಳೆದಿದೆ")
            }
        },
        tileStyle: .init(wrapsCompactWords: true),
        inflectHour: { hour, rule in
            switch rule.region {
            case .half: return kannadaHalfHours[hour] ?? hour
            case .to: return "\(hour) ಗಂಟೆಗೆ"
            default: return "\(hour) ಗಂಟೆ"
            }
        },
        omitsUnusedSlots: true
    )

    private static let kannadaHalfHours = [
        "ಒಂದು": "ಒಂದೂವರೆ", "ಎರಡು": "ಎರಡೂವರೆ", "ಮೂರು": "ಮೂರೂವರೆ", "ನಾಲ್ಕು": "ನಾಲ್ಕೂವರೆ",
        "ಐದು": "ಐದೂವರೆ", "ಆರು": "ಆರೂವರೆ", "ಏಳು": "ಏಳೂವರೆ", "ಎಂಟು": "ಎಂಟೂವರೆ",
        "ಒಂಬತ್ತು": "ಒಂಬತ್ತೂವರೆ", "ಹತ್ತು": "ಹತ್ತೂವರೆ", "ಹನ್ನೊಂದು": "ಹನ್ನೊಂದೂವರೆ", "ಹನ್ನೆರಡು": "ಹನ್ನೆರಡೂವರೆ"
    ]

    private static let kannadaNumbers = [
        "ಶೂನ್ಯ", "ಒಂದು", "ಎರಡು", "ಮೂರು", "ನಾಲ್ಕು", "ಐದು", "ಆರು", "ಏಳು", "ಎಂಟು", "ಒಂಬತ್ತು",
        "ಹತ್ತು", "ಹನ್ನೊಂದು", "ಹನ್ನೆರಡು", "ಹದಿಮೂರು", "ಹದಿನಾಲ್ಕು", "ಹದಿನೈದು", "ಹದಿನಾರು", "ಹದಿನೇಳು", "ಹದಿನೆಂಟು", "ಹತ್ತೊಂಬತ್ತು",
        "ಇಪ್ಪತ್ತು", "ಇಪ್ಪತ್ತೊಂದು", "ಇಪ್ಪತ್ತೆರಡು", "ಇಪ್ಪತ್ತಮೂರು", "ಇಪ್ಪತ್ತನಾಲ್ಕು", "ಇಪ್ಪತ್ತೈದು", "ಇಪ್ಪತ್ತಾರು", "ಇಪ್ಪತ್ತೇಳು", "ಇಪ್ಪತ್ತೆಂಟು", "ಇಪ್ಪತ್ತೊಂಬತ್ತು",
        "ಮೂವತ್ತು", "ಮೂವತ್ತೊಂದು", "ಮೂವತ್ತೆರಡು", "ಮೂವತ್ತಮೂರು", "ಮೂವತ್ತನಾಲ್ಕು", "ಮೂವತ್ತೈದು", "ಮೂವತ್ತಾರು", "ಮೂವತ್ತೇಳು", "ಮೂವತ್ತೆಂಟು", "ಮೂವತ್ತೊಂಬತ್ತು",
        "ನಲವತ್ತು", "ನಲವತ್ತೊಂದು", "ನಲವತ್ತೆರಡು", "ನಲವತ್ತಮೂರು", "ನಲವತ್ತನಾಲ್ಕು", "ನಲವತ್ತೈದು", "ನಲವತ್ತಾರು", "ನಲವತ್ತೇಳು", "ನಲವತ್ತೆಂಟು", "ನಲವತ್ತೊಂಬತ್ತು",
        "ಐವತ್ತು", "ಐವತ್ತೊಂದು", "ಐವತ್ತೆರಡು", "ಐವತ್ತಮೂರು", "ಐವತ್ತನಾಲ್ಕು", "ಐವತ್ತೈದು", "ಐವತ್ತಾರು", "ಐವತ್ತೇಳು", "ಐವತ್ತೆಂಟು", "ಐವತ್ತೊಂಬತ್ತು"
    ]

    static func kannadaDigitalTime(_ time: ClockTime) -> String {
        let hour = "\(kannadaNumbers[time.hour]) ಗಂಟೆ"
        return time.minute == 0 ? hour : "\(hour) \(kannadaNumbers[time.minute]) ನಿಮಿಷ"
    }

    static let bangla = Self(
        code: "bn", hours: [banglaNumbers[12]] + Array(banglaNumbers[1...11]),
        slots: [
            .words(.init(id: "quarter", title: "পনেরো মিনিট", choiceIDs: ["past", "to"],
                         words: ["past": "সোয়া", "to": "পৌনে"])),
            .hour(title: "ঘণ্টা"),
            .words(.init(id: "minutes", title: "মিনিট", choiceIDs: (1...44).map { "m\($0)" },
                         words: [:], minuteValues: ["m1": 1])),
            .words(.init(id: "remaining", title: "বাকি মিনিট", choiceIDs: (1...14).map { "r\($0)" },
                         words: Dictionary(uniqueKeysWithValues: (1...14).map { ("r\($0)", "\(banglaNumbers[$0]) মিনিট বাকি") }),
                         minuteValues: Dictionary(uniqueKeysWithValues: (1...14).map { ("r\($0)", $0) })))
        ],
        minuteWord: { "\(banglaNumbers[$0]) মিনিট" },
        rule: { minute in
            switch minute {
            case 0:
                .init(tokens: ["-", "@", "-", "-"], referenceMinute: 0, region: .whole)
            case 15:
                .init(tokens: ["past", "@", "-", "-"], referenceMinute: 0, region: .past, relation: "সোয়া", scaleLabel: "¼")
            case 30:
                .init(tokens: ["-", "@", "-", "-"], referenceMinute: 0, region: .half, scaleLabel: "½")
            case 45:
                .init(tokens: ["to", "+", "-", "-"], referenceMinute: 60, region: .to, relation: "পৌনে", scaleLabel: "¼")
            case 46...59:
                .init(tokens: ["-", "+", "-", "r\(60 - minute)"], referenceMinute: 60, region: .to, relation: "বাকি")
            default:
                .init(tokens: ["-", "@", "m\(minute)", "-"], referenceMinute: 0, region: .past, relation: "বেজে")
            }
        },
        tileStyle: .init(wrapsCompactWords: true),
        inflectHour: { hour, rule in
            if rule.region == .half {
                switch hour {
                case "এক": return "দেড়টা"
                case "দুই": return "আড়াইটা"
                default: return "সাড়ে \(hour)টা"
                }
            }
            if rule.tokens[2] != "-" { return "\(hour)টা বেজে" }
            if rule.tokens[3] != "-" { return "\(hour)টা বাজতে" }
            return "\(hour)টা"
        },
        omitsUnusedSlots: true
    )

    private static let banglaNumbers = [
        "শূন্য", "এক", "দুই", "তিন", "চার", "পাঁচ", "ছয়", "সাত", "আট", "নয়",
        "দশ", "এগারো", "বারো", "তেরো", "চৌদ্দ", "পনেরো", "ষোলো", "সতেরো", "আঠারো", "উনিশ",
        "বিশ", "একুশ", "বাইশ", "তেইশ", "চব্বিশ", "পঁচিশ", "ছাব্বিশ", "সাতাশ", "আটাশ", "ঊনত্রিশ",
        "ত্রিশ", "একত্রিশ", "বত্রিশ", "তেত্রিশ", "চৌত্রিশ", "পঁয়ত্রিশ", "ছত্রিশ", "সাঁইত্রিশ", "আটত্রিশ", "ঊনচল্লিশ",
        "চল্লিশ", "একচল্লিশ", "বিয়াল্লিশ", "তেতাল্লিশ", "চুয়াল্লিশ", "পঁয়তাল্লিশ", "ছেচল্লিশ", "সাতচল্লিশ", "আটচল্লিশ", "ঊনপঞ্চাশ",
        "পঞ্চাশ", "একান্ন", "বাহান্ন", "তিপ্পান্ন", "চুয়ান্ন", "পঞ্চান্ন", "ছাপ্পান্ন", "সাতান্ন", "আটান্ন", "ঊনষাট"
    ]

    static func banglaDigitalTime(_ time: ClockTime) -> String {
        let hour = banglaNumbers[time.hour]
        if time.minute == 0 { return time.hour == 0 ? "মধ্যরাত" : "\(hour)টা" }
        return "\(hour)টা বেজে \(banglaNumbers[time.minute]) মিনিট"
    }

    static let vietnamese = Self(
        code: "vi", hours: (0..<12).map { "\(vietnameseNumber($0 == 0 ? 12 : $0)) giờ" },
        slots: [
            .hour(title: "Giờ"),
            .words(.init(id: "minutes", title: "Phút", choiceIDs: (1..<30).map { "m\($0)" } + ["half"],
                         words: ["half": "rưỡi"], minuteValues: ["half": 30])),
            .words(.init(id: "remaining", title: "Số phút còn lại", choiceIDs: (1..<30).map { "m\($0)" },
                         words: Dictionary(uniqueKeysWithValues: (1..<30).map { ("m\($0)", "kém \(vietnameseNumber($0)) phút") }),
                         minuteValues: ["m1": 1]))
        ],
        minuteWord: { "\(vietnameseNumber($0)) phút" },
        rule: { minute in
            switch minute {
            case 0:
                return .init(tokens: ["@", "-", "-"], referenceMinute: 0, region: .whole)
            case 30:
                return .init(tokens: ["@", "half", "-"], referenceMinute: 0, region: .half, scaleLabel: "½")
            case 1..<30:
                return .init(tokens: ["@", "m\(minute)", "-"], referenceMinute: 0, region: .past)
            default:
                return .init(tokens: ["+", "-", "m\(60 - minute)"], referenceMinute: 60, region: .to, relation: "kém")
            }
        },
        tileStyle: .init(wrapsCompactWords: true),
        omitsUnusedSlots: true
    )

    private static let vietnameseDigits = [
        "không", "một", "hai", "ba", "bốn", "năm", "sáu", "bảy", "tám", "chín"
    ]

    private static func vietnameseNumber(_ value: Int) -> String {
        guard value >= 10 else { return vietnameseDigits[value] }
        let tens = value / 10
        let units = value % 10
        let prefix = tens == 1 ? "mười" : "\(vietnameseDigits[tens]) mươi"
        switch units {
        case 0: return prefix
        case 1 where tens > 1: return "\(prefix) mốt"
        case 5: return "\(prefix) lăm"
        default: return "\(prefix) \(vietnameseDigits[units])"
        }
    }

    static func vietnameseDigitalTime(_ time: ClockTime) -> String {
        let hour = "\(vietnameseNumber(time.hour)) giờ"
        return time.minute == 0 ? hour : "\(hour) \(vietnameseNumber(time.minute)) phút"
    }

    static let turkish = Self(
        code: "tr", hours: turkishClockHours,
        slots: [
            .hour(title: "Saat"),
            .words(turkishMinuteSlot(id: "elapsed", title: "Geçen süre", ending: "geçiyor")),
            .words(.init(id: "half", title: "Yarım saat", choiceIDs: ["half"], words: ["half": "buçuk"])),
            .words(turkishMinuteSlot(id: "remaining", title: "Kalan süre", ending: "var"))
        ],
        minuteWord: { turkishNumber($0) },
        rule: { minute in
            switch minute {
            case 0:
                .init(tokens: ["@", "-", "-", "-"], referenceMinute: 0, region: .whole)
            case 1..<30:
                .init(tokens: ["@", "m\(minute)", "-", "-"], referenceMinute: 0, region: .past, relation: "geçiyor")
            case 30:
                .init(tokens: ["@", "-", "half", "-"], referenceMinute: 0, region: .half)
            default:
                .init(tokens: ["+", "-", "-", "m\(60 - minute)"], referenceMinute: 60, region: .to, relation: "var")
            }
        },
        tileStyle: .init(wrapsCompactWords: true),
        inflectHour: { hour, rule in
            guard let index = turkishClockHours.firstIndex(of: hour) else { return hour }
            switch rule.region {
            case .past: return turkishPastHours[index]
            case .to: return turkishUpcomingHours[index]
            default: return hour
            }
        },
        omitsUnusedSlots: true
    )

    private static let turkishClockHours = (0..<12).map { turkishNumber($0 == 0 ? 12 : $0) }
    private static let turkishPastHours = [
        "on ikiyi", "biri", "ikiyi", "üçü", "dördü", "beşi", "altıyı", "yediyi", "sekizi", "dokuzu", "onu", "on biri"
    ]
    private static let turkishUpcomingHours = [
        "on ikiye", "bire", "ikiye", "üçe", "dörde", "beşe", "altıya", "yediye", "sekize", "dokuza", "ona", "on bire"
    ]

    private static func turkishMinuteSlot(id: String, title: String, ending: String) -> SpokenWordSlot {
        let minutes = 1...29
        let values = minutes.map { ("m\($0)", $0) }
        let words = values.map { id, count in
            let amount = count == 15 ? "çeyrek" : turkishNumber(count)
            return (id, "\(amount) \(ending)")
        }
        return SpokenWordSlot(id: id, title: title, choiceIDs: values.map(\.0),
                              words: Dictionary(uniqueKeysWithValues: words),
                              minuteValues: Dictionary(uniqueKeysWithValues: values))
    }

    private static func turkishNumber(_ number: Int) -> String {
        let units = ["sıfır", "bir", "iki", "üç", "dört", "beş", "altı", "yedi", "sekiz", "dokuz"]
        let tens = ["", "on", "yirmi", "otuz", "kırk", "elli"]
        if number < 10 { return units[number] }
        let ten = tens[number / 10]
        return number.isMultiple(of: 10) ? ten : "\(ten) \(units[number % 10])"
    }

    static func turkishDigitalTime(_ time: ClockTime) -> String {
        if time.hour == 0 && time.minute == 0 { return "gece yarısı" }
        let hour = turkishNumber(time.hour)
        if time.minute == 0 { return hour }
        let minute = turkishNumber(time.minute)
        return time.minute < 10 ? "\(hour) sıfır \(minute)" : "\(hour) \(minute)"
    }

    static let marathi = Self(
        code: "mr", hours: [marathiNumbers[12]] + Array(marathiNumbers[1...11]),
        slots: [
            .hour(title: "तास"),
            .words(.init(id: "minutes", title: "मिनिटे", choiceIDs: (1..<60).map { "m\($0)" },
                         words: [:], minuteValues: ["m1": 1]))
        ],
        minuteWord: { "\(marathiNumbers[$0]) \($0 == 1 ? "मिनिट" : "मिनिटे")" },
        rule: { minute in
            switch minute {
            case 0:
                .init(tokens: ["@", "-"], referenceMinute: 0, region: .whole)
            case 15:
                .init(tokens: ["@", "-"], referenceMinute: 0, region: .past, relation: "सव्वा", scaleLabel: "¼")
            case 30:
                .init(tokens: ["@", "-"], referenceMinute: 0, region: .half, relation: "साडे", scaleLabel: "½")
            case 45:
                .init(tokens: ["+", "-"], referenceMinute: 60, region: .to, relation: "पावणे", scaleLabel: "¼")
            default:
                .init(tokens: ["@", "m\(minute)"], referenceMinute: 0, region: .past, relation: "वाजून")
            }
        },
        tileStyle: .init(wrapsCompactWords: true),
        inflectHour: { hour, rule in
            if rule.region == .half {
                switch hour {
                case "एक": return "दीड वाजला"
                case "दोन": return "अडीच वाजले"
                default: return "साडे \(hour) वाजले"
                }
            }
            let ending = hour == "एक" ? "वाजला" : "वाजले"
            if rule.region == .to { return hour == "एक" ? "पाऊण वाजला" : "पावणे \(hour) वाजले" }
            if rule.scaleLabel == "¼" { return "सव्वा \(hour) \(ending)" }
            if rule.region == .past { return "\(hour) वाजून" }
            return "\(hour) \(ending)"
        },
        omitsUnusedSlots: true
    )

    private static let marathiNumbers = [
        "शून्य", "एक", "दोन", "तीन", "चार", "पाच", "सहा", "सात", "आठ", "नऊ",
        "दहा", "अकरा", "बारा", "तेरा", "चौदा", "पंधरा", "सोळा", "सतरा", "अठरा", "एकोणीस",
        "वीस", "एकवीस", "बावीस", "तेवीस", "चोवीस", "पंचवीस", "सव्वीस", "सत्तावीस", "अठ्ठावीस", "एकोणतीस",
        "तीस", "एकतीस", "बत्तीस", "तेहतीस", "चौतीस", "पस्तीस", "छत्तीस", "सदतीस", "अडतीस", "एकोणचाळीस",
        "चाळीस", "एकेचाळीस", "बेचाळीस", "त्रेचाळीस", "चव्वेचाळीस", "पंचेचाळीस", "सेहेचाळीस", "सत्तेचाळीस", "अठ्ठेचाळीस", "एकोणपन्नास",
        "पन्नास", "एकावन्न", "बावन्न", "त्रेपन्न", "चोपन्न", "पंचावन्न", "छप्पन्न", "सत्तावन्न", "अठ्ठावन्न", "एकोणसाठ"
    ]

    static func marathiDigitalTime(_ time: ClockTime) -> String {
        let hour = marathiNumbers[time.hour]
        if time.minute == 0 {
            if time.hour == 0 { return "मध्यरात्र" }
            if time.hour == 12 { return "दुपारचे बारा वाजले" }
            return "\(hour) \(time.hour == 1 ? "वाजला" : "वाजले")"
        }
        let unit = time.minute == 1 ? "मिनिट" : "मिनिटे"
        return "\(hour) वाजून \(marathiNumbers[time.minute]) \(unit)"
    }

    static let punjabi = Self(
        code: "pa", hours: [punjabiNumbers[12]] + Array(punjabiNumbers[1...11]),
        slots: [
            .hour(title: "ਘੰਟਾ"),
            .words(.init(id: "minutes", title: "ਮਿੰਟ", choiceIDs: (1..<60).map { "m\($0)" },
                         words: [:], minuteValues: ["m1": 1])),
            .words(.init(id: "remaining", title: "ਬਾਕੀ ਮਿੰਟ", choiceIDs: (1..<15).map { "r\($0)" },
                         words: Dictionary(uniqueKeysWithValues: (1..<15).map { ("r\($0)", "\(punjabiMinutes($0)) ਬਾਕੀ") }),
                         minuteValues: Dictionary(uniqueKeysWithValues: (1..<15).map { ("r\($0)", $0) })))
        ],
        minuteWord: { punjabiMinutes($0) },
        rule: { minute in
            switch minute {
            case 0:
                .init(tokens: ["@", "-", "-"], referenceMinute: 0, region: .whole)
            case 15:
                .init(tokens: ["@", "-", "-"], referenceMinute: 0, region: .past, relation: "ਸਵਾ", scaleLabel: "¼")
            case 30:
                .init(tokens: ["@", "-", "-"], referenceMinute: 0, region: .half, scaleLabel: "½")
            case 45:
                .init(tokens: ["+", "-", "-"], referenceMinute: 60, region: .to, scaleLabel: "¼")
            case 46...59:
                .init(tokens: ["+", "-", "r\(60 - minute)"], referenceMinute: 60, region: .to, relation: "ਬਾਕੀ")
            default:
                .init(tokens: ["@", "m\(minute)", "-"], referenceMinute: 0, region: .past, relation: "ਵੱਜ ਕੇ")
            }
        },
        tileStyle: .init(wrapsCompactWords: true),
        inflectHour: { hour, rule in
            switch rule.region {
            case .whole:
                return "\(hour) ਵਜੇ"
            case .half:
                switch hour {
                case "ਇੱਕ": return "ਡੇਢ ਵਜੇ"
                case "ਦੋ": return "ਢਾਈ ਵਜੇ"
                default: return "ਸਾਢੇ \(hour) ਵਜੇ"
                }
            case .to:
                if rule.scaleLabel == "¼" {
                    return hour == "ਇੱਕ" ? "ਪੌਣਾ ਇੱਕ ਵਜੇ" : "ਪੌਣੇ \(hour) ਵਜੇ"
                }
                return "\(hour) ਵੱਜਣ ਵਿੱਚ"
            default:
                return rule.scaleLabel == "¼" ? "ਸਵਾ \(hour) ਵਜੇ" : "\(hour) ਵੱਜ ਕੇ"
            }
        },
        omitsUnusedSlots: true
    )

    private static let punjabiNumbers = [
        "ਸਿਫ਼ਰ", "ਇੱਕ", "ਦੋ", "ਤਿੰਨ", "ਚਾਰ", "ਪੰਜ", "ਛੇ", "ਸੱਤ", "ਅੱਠ", "ਨੌਂ",
        "ਦਸ", "ਗਿਆਰਾਂ", "ਬਾਰਾਂ", "ਤੇਰਾਂ", "ਚੌਦਾਂ", "ਪੰਦਰਾਂ", "ਸੋਲਾਂ", "ਸਤਾਰਾਂ", "ਅਠਾਰਾਂ", "ਉੱਨੀ",
        "ਵੀਹ", "ਇੱਕੀ", "ਬਾਈ", "ਤੇਈ", "ਚੌਵੀ", "ਪੱਚੀ", "ਛੱਬੀ", "ਸਤਾਈ", "ਅਠਾਈ", "ਉਣੱਤੀ",
        "ਤੀਹ", "ਇਕੱਤੀ", "ਬੱਤੀ", "ਤੇਤੀ", "ਚੌਂਤੀ", "ਪੈਂਤੀ", "ਛੱਤੀ", "ਸੈਂਤੀ", "ਅਠੱਤੀ", "ਉਣਤਾਲੀ",
        "ਚਾਲੀ", "ਇਕਤਾਲੀ", "ਬਤਾਲੀ", "ਤਰਤਾਲੀ", "ਚੁਤਾਲੀ", "ਪੰਤਾਲੀ", "ਛਿਆਲੀ", "ਸੰਤਾਲੀ", "ਅਠਤਾਲੀ", "ਉਣੰਜਾ",
        "ਪੰਜਾਹ", "ਇਕਵੰਜਾ", "ਬਵੰਜਾ", "ਤਰਵੰਜਾ", "ਚੁਰੰਜਾ", "ਪਚਵੰਜਾ", "ਛਪੰਜਾ", "ਸਤਵੰਜਾ", "ਅਠਵੰਜਾ", "ਉਣਾਹਠ"
    ]

    private static func punjabiMinutes(_ minute: Int) -> String { "\(punjabiNumbers[minute]) ਮਿੰਟ" }

    static func punjabiDigitalTime(_ time: ClockTime) -> String {
        if time.hour == 0 {
            return time.minute == 0 ? "ਅੱਧੀ ਰਾਤ" : "ਅੱਧੀ ਰਾਤ ਤੋਂ \(punjabiMinutes(time.minute)) ਬਾਅਦ"
        }
        let hour = time.hour == 12 ? "ਦੁਪਹਿਰ ਦੇ ਬਾਰਾਂ" : punjabiNumbers[time.hour]
        return time.minute == 0 ? "\(hour) ਵਜੇ" : "\(hour) ਵੱਜ ਕੇ \(punjabiMinutes(time.minute))"
    }

    static let hindi = Self(
        code: "hi", hours: [hindiNumbers[12]] + Array(hindiNumbers[1...11]),
        slots: [
            .words(.init(id: "quarter", title: "चौथाई घंटा", choiceIDs: ["past", "to"],
                         words: ["past": "सवा", "to": "पौने"])),
            .hour(title: "घंटा"),
            .words(.init(id: "minutes", title: "मिनट", choiceIDs: (1..<60).map { "m\($0)" },
                         words: [:], minuteValues: ["m1": 1]))
        ],
        minuteWord: { "\(hindiNumbers[$0]) मिनट" },
        rule: { minute in
            switch minute {
            case 0:
                .init(tokens: ["-", "@", "-"], referenceMinute: 0, region: .whole)
            case 15:
                .init(tokens: ["past", "@", "-"], referenceMinute: 0, region: .past, relation: "सवा", scaleLabel: "¼")
            case 30:
                .init(tokens: ["-", "@", "-"], referenceMinute: 0, region: .half, scaleLabel: "½")
            case 45:
                .init(tokens: ["to", "+", "-"], referenceMinute: 60, region: .to, relation: "पौने", scaleLabel: "¼")
            default:
                .init(tokens: ["-", "@", "m\(minute)"], referenceMinute: 0, region: .past, relation: "बजकर")
            }
        },
        tileStyle: .init(wrapsCompactWords: true),
        inflectHour: { hour, rule in
            if rule.region == .half {
                switch hour {
                case "एक": return "डेढ़ बजे"
                case "दो": return "ढाई बजे"
                default: return "साढ़े \(hour) बजे"
                }
            }
            return rule.tokens[2] == "-" ? "\(hour) बजे" : "\(hour) बजकर"
        },
        omitsUnusedSlots: true
    )

    private static let hindiNumbers = [
        "शून्य", "एक", "दो", "तीन", "चार", "पाँच", "छह", "सात", "आठ", "नौ",
        "दस", "ग्यारह", "बारह", "तेरह", "चौदह", "पंद्रह", "सोलह", "सत्रह", "अठारह", "उन्नीस",
        "बीस", "इक्कीस", "बाईस", "तेईस", "चौबीस", "पच्चीस", "छब्बीस", "सत्ताईस", "अट्ठाईस", "उनतीस",
        "तीस", "इकतीस", "बत्तीस", "तैंतीस", "चौंतीस", "पैंतीस", "छत्तीस", "सैंतीस", "अड़तीस", "उनतालीस",
        "चालीस", "इकतालीस", "बयालीस", "तैंतालीस", "चवालीस", "पैंतालीस", "छियालीस", "सैंतालीस", "अड़तालीस", "उनचास",
        "पचास", "इक्यावन", "बावन", "तिरपन", "चौवन", "पचपन", "छप्पन", "सत्तावन", "अट्ठावन", "उनसठ"
    ]

    static func hindiDigitalTime(_ time: ClockTime) -> String {
        let hour = hindiNumbers[time.hour]
        if time.minute == 0 {
            if time.hour == 0 { return "आधी रात" }
            if time.hour == 12 { return "दोपहर के बारह बजे" }
            return "\(hour) बजे"
        }
        return "\(hour) बजकर \(hindiNumbers[time.minute]) मिनट"
    }

    static let ukrainian = Self(
        code: "uk", hours: ukrainianClockHours,
        slots: [
            .words(.init(id: "elapsed", title: "Від початку години", choiceIDs: (1...30).map { "p\($0)" },
                         words: Dictionary(uniqueKeysWithValues: (1...30).map { minute in
                             let word = switch minute {
                             case 15: "чверть"
                             case 30: "пів"
                             default: ukrainianMinutes(minute)
                             }
                             return ("p\(minute)", word)
                         }),
                         minuteValues: Dictionary(uniqueKeysWithValues: (1...30).map { ("p\($0)", $0) }))),
            .words(.init(id: "remaining", title: "До наступної години", choiceIDs: (1...29).map { "t\($0)" },
                         words: Dictionary(uniqueKeysWithValues: (1...29).map {
                             ("t\($0)", $0 == 15 ? "за чверть" : "за \(ukrainianMinutes($0, accusative: true))")
                         }),
                         minuteValues: Dictionary(uniqueKeysWithValues: (1...29).map { ("t\($0)", $0) }))),
            .hour(title: "Година")
        ],
        minuteWord: { ukrainianMinutes($0) },
        rule: { minute in
            switch minute {
            case 0:
                .init(tokens: ["-", "-", "@"], referenceMinute: 0, region: .whole)
            case 1...30:
                .init(tokens: ["p\(minute)", "-", "+"], referenceMinute: 0,
                      region: minute == 30 ? .half : .past, relation: "на",
                      scaleLabel: [15: "¼", 30: "½"][minute])
            default:
                .init(tokens: ["-", "t\(60 - minute)", "+"], referenceMinute: 60, region: .to, relation: "за",
                      scaleLabel: minute == 45 ? "¼" : nil)
            }
        },
        tileStyle: .init(wrapsCompactWords: true),
        inflectHour: { hour, rule in
            switch rule.region {
            case .whole: return "\(hour) година"
            case .to: return hour
            default:
                let accusative = hour == "третя" ? "третю" : "\(hour.dropLast())у"
                return "на \(accusative)"
            }
        },
        omitsUnusedSlots: true
    )

    private static let ukrainianClockHours = [
        "дванадцята", "перша", "друга", "третя", "четверта", "п’ята",
        "шоста", "сьома", "восьма", "дев’ята", "десята", "одинадцята"
    ]
    private static let ukrainianOrdinalTeens = [
        "тринадцята", "чотирнадцята", "п’ятнадцята", "шістнадцята", "сімнадцята", "вісімнадцята",
        "дев’ятнадцята", "двадцята"
    ]

    static func ukrainianHours(_ count: Int, number: String, accusative: Bool = false) -> String {
        ukrainianQuantity(count, number: number, unit: (accusative ? "годину" : "година", "години", "годин"))
    }

    static func ukrainianMinutes(_ count: Int, number: String? = nil, accusative: Bool = false) -> String {
        let small = ["нуль", accusative ? "одну" : "одна", "дві", "три", "чотири", "п’ять", "шість", "сім",
                     "вісім", "дев’ять", "десять", "одинадцять", "дванадцять", "тринадцять", "чотирнадцять",
                     "п’ятнадцять", "шістнадцять", "сімнадцять", "вісімнадцять", "дев’ятнадцять"]
        let tens = ["двадцять", "тридцять", "сорок", "п’ятдесят"]
        let amount: String
        if let number {
            amount = number
        } else if small.indices.contains(count) {
            amount = small[count]
        } else if (20..<60).contains(count) {
            let ten = tens[count / 10 - 2]
            amount = count.isMultiple(of: 10) ? ten : "\(ten) \(small[count % 10])"
        } else {
            amount = String(count)
        }
        return ukrainianQuantity(count, number: amount, unit: (accusative ? "хвилину" : "хвилина", "хвилини", "хвилин"))
    }

    private static func ukrainianQuantity(_ count: Int, number: String,
                                          unit: (one: String, few: String, many: String)) -> String {
        let noun: String
        switch (count % 100, count % 10) {
        case (11...14, _): noun = unit.many
        case (_, 1): noun = unit.one
        case (_, 2...4): noun = unit.few
        default: noun = unit.many
        }
        return "\(number) \(noun)"
    }

    static func ukrainianDigitalTime(_ time: ClockTime) -> String {
        let hour: String
        switch time.hour {
        case 0:
            if time.minute == 0 { return "північ" }
            hour = "нуль годин"
        case 1...12:
            if time.hour == 12 && time.minute == 0 { return "полудень" }
            hour = "\(ukrainianClockHours[time.hour % 12]) година"
        case 13...20:
            hour = "\(ukrainianOrdinalTeens[time.hour - 13]) година"
        default:
            hour = "двадцять \(ukrainianClockHours[time.hour - 20]) година"
        }
        return time.minute == 0 ? hour : "\(hour) \(ukrainianMinutes(time.minute))"
    }

    static let russian = Self(
        code: "ru", hours: russianClockHours,
        slots: [
            .words(.init(id: "elapsed", title: "Часть часа", choiceIDs: (1...30).map { "p\($0)" },
                         words: Dictionary(uniqueKeysWithValues: (1...30).map { minute in
                             let word = switch minute {
                             case 15: "четверть"
                             case 30: "половина"
                             default: russianMinutes(minute)
                             }
                             return ("p\(minute)", word)
                         }),
                         minuteValues: Dictionary(uniqueKeysWithValues: (1...30).map { ("p\($0)", $0) }))),
            .words(.init(id: "remaining", title: "Осталось", choiceIDs: (1...29).map { "t\($0)" },
                         words: Dictionary(uniqueKeysWithValues: (1...29).map {
                             ("t\($0)", $0 == 15 ? "без четверти" : "без \(russianRemainingNumber($0))")
                         }),
                         minuteValues: Dictionary(uniqueKeysWithValues: (1...29).map { ("t\($0)", $0) }))),
            .hour(title: "Час")
        ],
        minuteWord: { russianMinutes($0) },
        rule: { minute in
            switch minute {
            case 0:
                .init(tokens: ["-", "-", "@"], referenceMinute: 0, region: .whole)
            case 1...30:
                .init(tokens: ["p\(minute)", "-", "+"], referenceMinute: 0,
                      region: minute == 30 ? .half : .past)
            default:
                .init(tokens: ["-", "t\(60 - minute)", "+"], referenceMinute: 60, region: .to, relation: "без")
            }
        },
        tileStyle: .init(wrapsCompactWords: true),
        inflectHour: { hour, rule in
            guard let index = russianClockHours.firstIndex(of: hour) else { return hour }
            switch rule.region {
            case .whole: return index == 1 ? "час" : russianHours(index == 0 ? 12 : index)
            case .to: return index == 1 ? "час" : hour
            default: return russianOrdinalHours[index]
            }
        },
        omitsUnusedSlots: true
    )

    private static let russianClockHours = (0..<12).map { russianNumber($0 == 0 ? 12 : $0) }
    private static let russianOrdinalHours = [
        "двенадцатого", "первого", "второго", "третьего", "четвёртого", "пятого",
        "шестого", "седьмого", "восьмого", "девятого", "десятого", "одиннадцатого"
    ]

    private static func russianNumber(_ count: Int, feminine: Bool = false) -> String {
        let small = ["ноль", feminine ? "одна" : "один", feminine ? "две" : "два", "три", "четыре", "пять",
                     "шесть", "семь", "восемь", "девять", "десять", "одиннадцать", "двенадцать", "тринадцать",
                     "четырнадцать", "пятнадцать", "шестнадцать", "семнадцать", "восемнадцать", "девятнадцать"]
        if count < 20 { return small[count] }
        let tens = ["двадцать", "тридцать", "сорок", "пятьдесят", "шестьдесят", "семьдесят", "восемьдесят", "девяносто"][count / 10 - 2]
        return count.isMultiple(of: 10) ? tens : "\(tens) \(small[count % 10])"
    }

    private static func russianRemainingNumber(_ count: Int) -> String {
        let small = ["", "одной минуты", "двух", "трёх", "четырёх", "пяти", "шести", "семи", "восьми", "девяти",
                     "десяти", "одиннадцати", "двенадцати", "тринадцати", "четырнадцати", "пятнадцати",
                     "шестнадцати", "семнадцати", "восемнадцати", "девятнадцати"]
        if count < 20 { return small[count] }
        if count == 20 { return "двадцати" }
        return "двадцати \(small[count % 10])"
    }

    static func russianHours(_ count: Int, number: String? = nil) -> String {
        russianQuantity(count, number: number, unit: ("час", "часа", "часов"))
    }

    static func russianMinutes(_ count: Int, number: String? = nil, accusative: Bool = false) -> String {
        russianQuantity(count, number: number, unit: (accusative ? "минуту" : "минута", "минуты", "минут"),
                        feminine: true)
    }

    private static func russianQuantity(_ count: Int, number: String?,
                                        unit: (one: String, few: String, many: String), feminine: Bool = false) -> String {
        let noun: String
        switch (count % 100, count % 10) {
        case (11...14, _): noun = unit.many
        case (_, 1): noun = unit.one
        case (_, 2...4): noun = unit.few
        default: noun = unit.many
        }
        let amount = number ?? (0..<100 ~= count ? russianNumber(count, feminine: feminine) : String(count))
        return "\(amount) \(noun)"
    }

    static func russianDigitalTime(_ time: ClockTime) -> String {
        if time.minute == 0 && time.hour == 0 { return "полночь" }
        if time.minute == 0 && time.hour == 12 { return "полдень" }
        let hour = russianHours(time.hour)
        return time.minute == 0 ? hour : "\(hour) \(russianMinutes(time.minute))"
    }

    static let hungarian = Self(
        code: "hu", hours: (0..<12).map { hungarianNumber($0 == 0 ? 12 : $0) },
        slots: [
            .words(.init(id: "minutes", title: "Percek", choiceIDs: hungarianMinuteOffsets.map {
                hungarianOffsetID($0)
            }, words: Dictionary(uniqueKeysWithValues: hungarianMinuteOffsets.map { offset in
                let count = hungarianNumber(abs(offset), beforeUnit: true)
                // The verb and case ending belong together on the same tile.
                let phrase = offset < 0 ? "\(count) perc múlva lesz" : "\(count) perccel múlt"
                return (hungarianOffsetID(offset), phrase)
            }))),
            .words(.init(id: "fraction", title: "Az óra része", choiceIDs: ["quarter", "half", "threeQuarters"],
                         words: ["quarter": "negyed", "half": "fél", "threeQuarters": "háromnegyed"])),
            .hour(title: "Óra")
        ],
        minuteWord: { "\(hungarianNumber($0, beforeUnit: true)) perc" },
        rule: { minute in
            // The nearest quarter mark gives a unique reading with at most seven minutes' difference.
            let reference = ((minute + 7) / 15) * 15
            let offset = minute - reference
            let region: DinoTimeReading.Region
            let fraction: String
            switch reference {
            case 0:
                region = offset == 0 ? .whole : .past
                fraction = "-"
            case 15:
                (region, fraction) = (.beforeHalf, "quarter")
            case 30:
                (region, fraction) = (.half, "half")
            case 45:
                (region, fraction) = (.afterHalf, "threeQuarters")
            default:
                (region, fraction) = (.to, "-")
            }
            return .init(tokens: [offset == 0 ? "-" : hungarianOffsetID(offset), fraction, reference == 0 ? "@" : "+"],
                         referenceMinute: reference, region: region,
                         relation: offset < 0 ? "múlva lesz" : offset > 0 ? "múlt" : "",
                         scaleLabel: offset == 0 ? [15: "¼", 30: "½", 45: "¾"][reference] : nil)
        },
        tileStyle: .init(wrapsCompactWords: true),
        inflectHour: { hour, rule in
            guard rule.referenceMinute.isMultiple(of: 60) else { return hour }
            let count = hour.hasSuffix("kettő") ? String(hour.dropLast("kettő".count)) + "két" : hour
            return "\(count) óra"
        },
        omitsUnusedSlots: true
    )

    private static let hungarianMinuteOffsets = Array(-7 ... -1) + Array(1...7)
    private static let hungarianDigits = ["nulla", "egy", "kettő", "három", "négy", "öt", "hat", "hét", "nyolc", "kilenc"]
    private static let hungarianTens = ["", "tíz", "húsz", "harminc", "negyven", "ötven", "hatvan",
                                       "hetven", "nyolcvan", "kilencven"]

    private static func hungarianOffsetID(_ offset: Int) -> String {
        offset < 0 ? "before\(-offset)" : "after\(offset)"
    }

    static func hungarianNumber(_ value: Int, beforeUnit: Bool = false) -> String {
        guard (0..<100).contains(value) else { return String(value) }
        let ones = value % 10
        let digit = beforeUnit && ones == 2 ? "két" : hungarianDigits[ones]
        if value < 10 { return digit }
        let tens = hungarianTens[value / 10]
        if ones == 0 { return tens }
        let prefix = value < 20 ? "tizen" : value < 30 ? "huszon" : tens
        return prefix + digit
    }

    static func hungarianDigitalTime(_ time: ClockTime) -> String {
        let hour = "\(hungarianNumber(time.hour, beforeUnit: true)) óra"
        if time.minute == 0 { return hour }
        return "\(hour) \(hungarianNumber(time.minute, beforeUnit: true)) perc"
    }

    static let greek = Self(
        code: "el", hours: (0..<12).map { greekNumber($0 == 0 ? 12 : $0, feminine: true) },
        slots: [
            .hour(title: "Ώρα"),
            .words(.init(id: "expression", title: "Έκφραση", choiceIDs: ["exact", "half"],
                         words: ["exact": "ακριβώς", "half": "και μισή"])),
            .words(.init(id: "direction", title: "Και ή παρά", choiceIDs: ["past", "to"],
                         words: ["past": "και", "to": "παρά"])),
            .words(.init(id: "minutes", title: "Λεπτά", choiceIDs: (1..<30).map { "m\($0)" },
                         words: ["m1": "ένα λεπτό", "m15": "τέταρτο"], minuteValues: ["m1": 1]))
        ],
        minuteWord: { greekNumber($0) },
        rule: { minute in
            switch minute {
            case 0:
                return .init(tokens: ["@", "exact", "-", "-"], referenceMinute: 0, region: .whole)
            case 30:
                return .init(tokens: ["@", "half", "-", "-"], referenceMinute: 0, region: .half,
                             relation: "και", scaleLabel: "μισή")
            default:
                let beforeNextHour = minute > 30
                let count = beforeNextHour ? 60 - minute : minute
                return .init(tokens: [beforeNextHour ? "+" : "@", "-", beforeNextHour ? "to" : "past", "m\(count)"],
                             referenceMinute: beforeNextHour ? 60 : 0, region: beforeNextHour ? .to : .past,
                             relation: beforeNextHour ? "παρά" : "και", scaleLabel: count == 15 ? "τέταρτο" : nil)
            }
        },
        tileStyle: .init(wrapsCompactWords: true),
        omitsUnusedSlots: true
    )

    private static let greekNumbers = [
        "μηδέν", "ένα", "δύο", "τρία", "τέσσερα", "πέντε", "έξι", "επτά", "οκτώ", "εννέα",
        "δέκα", "έντεκα", "δώδεκα", "δεκατρία", "δεκατέσσερα", "δεκαπέντε",
        "δεκαέξι", "δεκαεπτά", "δεκαοκτώ", "δεκαεννέα"
    ]
    private static let greekTens = ["είκοσι", "τριάντα", "σαράντα", "πενήντα"]

    private static func greekNumber(_ value: Int, feminine: Bool = false) -> String {
        switch value {
        case 1 where feminine: return "μία"
        case 3 where feminine: return "τρεις"
        case 4 where feminine: return "τέσσερις"
        case 13 where feminine: return "δεκατρείς"
        case 14 where feminine: return "δεκατέσσερις"
        case 0..<20: return greekNumbers[value]
        default:
            let tens = greekTens[value / 10 - 2]
            let units = value % 10
            return units == 0 ? tens : "\(tens) \(greekNumber(units, feminine: feminine))"
        }
    }

    static func greekDigitalTime(_ time: ClockTime) -> String {
        let hour = greekNumber(time.hour, feminine: true)
        if time.minute == 0 {
            return time.hour == 0 ? "μεσάνυχτα" : "\(hour) ακριβώς"
        }
        let minutes = time.minute == 1 ? "ένα λεπτό" : "\(greekNumber(time.minute)) λεπτά"
        return "\(hour) και \(minutes)"
    }

    static let slovenian = Self(
        code: "sl", hours: slovenianClockHours,
        slots: [
            .words(.init(id: "minutes", title: "Minute", choiceIDs: ["m1", "m5", "m10", "m15", "m20", "m25"],
                         words: [:], minuteValues: ["m1": 1])),
            .words(.init(id: "direction", title: "Čez ali do", choiceIDs: ["past", "to"],
                         words: ["past": "čez", "to": "do"])),
            .words(.init(id: "half", title: "Pol ure", choiceIDs: ["half"], words: ["half": "pol"])),
            .hour(title: "Ura")
        ],
        minuteWord: { $0 == 1 ? "ena minuta" : slovenianNumber($0) },
        rule: { minute in
            switch minute {
            case 0:
                return .init(tokens: ["-", "-", "-", "@"], referenceMinute: 0, region: .whole)
            case 1..<30:
                return .init(tokens: ["m\(minute)", "past", "-", "@"], referenceMinute: 0, region: .past,
                             relation: "čez")
            case 30:
                return .init(tokens: ["-", "-", "half", "+"], referenceMinute: 30, region: .half,
                             scaleLabel: "pol")
            default:
                return .init(tokens: ["m\(60 - minute)", "to", "-", "+"], referenceMinute: 60, region: .to,
                             relation: "do")
            }
        },
        tileStyle: .init(wrapsCompactWords: true),
        inflectHour: { hour, rule in
            if rule.region == .past && hour == "ena" { return "eno" }
            guard rule.namedHourOffset == 1, let index = slovenianClockHours.firstIndex(of: hour) else { return hour }
            return slovenianReferenceHours[index]
        },
        omitsUnusedSlots: true,
        instructionKey: { rule in
            switch rule.region {
            case .whole: nil
            case .half: "dino.question.sayTime.aroundHalf"
            default: "dino.question.sayTime.aroundHour"
            }
        }
    )

    private static let slovenianClockHours = (0..<12).map { slovenianNumber($0 == 0 ? 12 : $0) }
    private static let slovenianReferenceHours = [
        "dvanajstih", "enih", "dveh", "treh", "štirih", "petih",
        "šestih", "sedmih", "osmih", "devetih", "desetih", "enajstih"
    ]
    private static let slovenianNumbers = [
        "nič", "ena", "dve", "tri", "štiri", "pet", "šest", "sedem", "osem", "devet",
        "deset", "enajst", "dvanajst", "trinajst", "štirinajst", "petnajst", "šestnajst",
        "sedemnajst", "osemnajst", "devetnajst"
    ]
    private static let slovenianTens = ["dvajset", "trideset", "štirideset", "petdeset"]

    private static func slovenianNumber(_ value: Int) -> String {
        if value < slovenianNumbers.count { return slovenianNumbers[value] }
        let tens = slovenianTens[value / 10 - 2]
        let ones = value % 10
        let prefix = ones == 1 ? "en" : ones == 2 ? "dva" : slovenianNumbers[ones]
        return ones == 0 ? tens : "\(prefix)in\(tens)"
    }

    static func slovenianDigitalTime(_ time: ClockTime) -> String {
        let hour = slovenianNumber(time.hour)
        if time.minute == 0 { return hour }
        let minutes = slovenianNumber(time.minute)
        return time.minute < 10 ? "\(hour) nič \(minutes)" : "\(hour) \(minutes)"
    }

    static let croatian = Self(
        code: "hr", hours: (0..<12).map { croatianNumber($0 == 0 ? 12 : $0) },
        slots: [
            .words(.init(id: "before", title: "Dio sata", choiceIDs: ["half"] + (1...15).map { "m\($0)" },
                         words: ["half": "pola"], minuteValues: ["half": 30])),
            .hour(title: "Sati"),
            .words(.init(id: "after", title: "Minute",
                         choiceIDs: croatianPastMinutes.map { "m\($0)" },
                         words: Dictionary(uniqueKeysWithValues: croatianPastMinutes.map {
                            ("m\($0)", "i \(croatianMinutes($0))")
                         }), minuteValues: ["m1": 1]))
        ],
        minuteWord: { "\(croatianMinutes($0)) do" },
        rule: { minute in
            switch minute {
            case 0:
                return .init(tokens: ["-", "@", "-"], referenceMinute: 0, region: .whole)
            case 30:
                return .init(tokens: ["half", "+", "-"], referenceMinute: 30, region: .half, scaleLabel: "pola")
            case 45...59:
                return .init(tokens: ["m\(60 - minute)", "+", "-"], referenceMinute: 60, region: .to, relation: "do")
            default:
                return .init(tokens: ["-", "@", "m\(minute)"], referenceMinute: 0, region: .past, relation: "i")
            }
        },
        tileStyle: .init(wrapsCompactWords: true),
        inflectHour: { hour, rule in
            guard rule.namedHourOffset == 0, let index = croatianNumbers.firstIndex(of: hour) else { return hour }
            return croatianHours(index)
        },
        omitsUnusedSlots: true,
        instructionKey: { $0.region == .half ? "dino.question.sayTime.aroundHalf" : nil }
    )

    private static let croatianPastMinutes = (1..<45).filter { $0 != 30 }
    private static let croatianNumbers = ["nula", "jedan", "dva", "tri", "četiri", "pet", "šest", "sedam", "osam", "devet",
                                          "deset", "jedanaest", "dvanaest", "trinaest", "četrnaest", "petnaest",
                                          "šesnaest", "sedamnaest", "osamnaest", "devetnaest"]
    private static let croatianTens = ["", "", "dvadeset", "trideset", "četrdeset", "pedeset"]

    private static func croatianNumber(_ value: Int, feminine: Bool = false) -> String {
        switch value {
        case 1 where feminine: return "jedna"
        case 2 where feminine: return "dvije"
        case 0..<20: return croatianNumbers[value]
        default:
            let tens = croatianTens[value / 10]
            let units = value % 10
            return units == 0 ? tens : "\(tens) \(croatianNumber(units, feminine: feminine))"
        }
    }

    private static func croatianUnit(_ value: Int, forms: (one: String, few: String, other: String)) -> String {
        if (11...14).contains(value % 100) { return forms.other }
        switch value % 10 {
        case 1: return forms.one
        case 2...4: return forms.few
        default: return forms.other
        }
    }

    static func croatianHours(_ value: Int, number: String? = nil) -> String {
        let unit = croatianUnit(value, forms: ("sat", "sata", "sati"))
        let count = (0..<60).contains(value) ? croatianNumber(value) : number ?? String(value)
        return "\(count) \(unit)"
    }

    static func croatianMinutes(_ value: Int, number: String? = nil) -> String {
        let unit = croatianUnit(value, forms: ("minuta", "minute", "minuta"))
        let count = (0..<60).contains(value) ? croatianNumber(value, feminine: true) : number ?? String(value)
        return "\(count) \(unit)"
    }

    static func croatianDigitalTime(_ time: ClockTime) -> String {
        let hour = croatianHours(time.hour)
        return time.minute == 0 ? hour : "\(hour) i \(croatianMinutes(time.minute))"
    }

    static let serbian = Self(
        code: "sr", hours: (0..<12).map { serbianNumber($0 == 0 ? 12 : $0) },
        slots: [
            .words(.init(id: "before", title: "Део сата", choiceIDs: ["half"] + (1...15).map { "m\($0)" },
                         words: ["half": "пола"], minuteValues: ["half": 30])),
            .hour(title: "Сати"),
            .words(.init(id: "after", title: "Минути", choiceIDs: serbianPastMinutes.map { "m\($0)" },
                         words: Dictionary(uniqueKeysWithValues: serbianPastMinutes.map {
                             ("m\($0)", "и \(serbianMinutes($0))")
                         }), minuteValues: ["m1": 1]))
        ],
        minuteWord: { "\(serbianMinutes($0)) до" },
        rule: { minute in
            switch minute {
            case 0:
                return .init(tokens: ["-", "@", "-"], referenceMinute: 0, region: .whole)
            case 30:
                return .init(tokens: ["half", "+", "-"], referenceMinute: 30, region: .half, scaleLabel: "пола")
            case 45...59:
                return .init(tokens: ["m\(60 - minute)", "+", "-"], referenceMinute: 60, region: .to, relation: "до")
            default:
                return .init(tokens: ["-", "@", "m\(minute)"], referenceMinute: 0, region: .past, relation: "и")
            }
        },
        tileStyle: .init(wrapsCompactWords: true),
        inflectHour: { hour, rule in
            guard rule.namedHourOffset == 0, let index = serbianNumbers.firstIndex(of: hour) else { return hour }
            return serbianHours(index)
        },
        omitsUnusedSlots: true,
        instructionKey: { $0.region == .half ? "dino.question.sayTime.aroundHalf" : nil }
    )

    private static let serbianPastMinutes = (1..<45).filter { $0 != 30 }
    private static let serbianNumbers = ["нула", "један", "два", "три", "четири", "пет", "шест", "седам", "осам", "девет",
                                        "десет", "једанаест", "дванаест", "тринаест", "четрнаест", "петнаест",
                                        "шеснаест", "седамнаест", "осамнаест", "деветнаест"]
    private static let serbianTens = ["двадесет", "тридесет", "четрдесет", "педесет"]

    private static func serbianNumber(_ value: Int, fallback: String? = nil) -> String {
        switch value {
        case 0..<20: return serbianNumbers[value]
        case 20..<60:
            let tens = serbianTens[value / 10 - 2]
            let ones = value % 10
            return ones == 0 ? tens : "\(tens) \(serbianNumbers[ones])"
        default: return fallback ?? String(value)
        }
    }

    static func serbianHours(_ value: Int, number: String? = nil) -> String {
        let unit: String
        switch (value % 100, value % 10) {
        case (11...14, _): unit = "сати"
        case (_, 1): unit = "сат"
        case (_, 2...4): unit = "сата"
        default: unit = "сати"
        }
        return "\(serbianNumber(value, fallback: number)) \(unit)"
    }

    static func serbianMinutes(_ value: Int, number: String? = nil) -> String {
        let singular = value % 10 == 1 && value % 100 != 11
        return "\(serbianNumber(value, fallback: number)) \(singular ? "минут" : "минута")"
    }

    static func serbianDigitalTime(_ time: ClockTime) -> String {
        let hour = serbianHours(time.hour)
        return time.minute == 0 ? hour : "\(hour) и \(serbianMinutes(time.minute))"
    }

    static let finnish = Self(
        code: "fi", hours: (0..<12).map { finnishNumber($0 == 0 ? 12 : $0) },
        slots: [
            .words(.init(id: "minutes", title: "Minuutit", choiceIDs: ["m1", "m5", "m10", "quarter", "m20", "m25"],
                         words: ["quarter": "varttia"], minuteValues: ["quarter": 15])),
            .words(.init(id: "direction", title: "Yli vai vaille?", choiceIDs: ["after", "before"],
                         words: ["after": "yli", "before": "vaille"])),
            .words(.init(id: "half", title: "Puoli tuntia", choiceIDs: ["half"], words: ["half": "puoli"])),
            .hour(title: "Tunti")
        ],
        minuteWord: { count in count == 1 ? "yksi minuutti" : "\(finnishNumber(count)) minuuttia" },
        rule: { minute in
            switch minute {
            case 0:
                return .init(tokens: ["-", "-", "-", "@"], referenceMinute: 0, region: .whole)
            case 30:
                return .init(tokens: ["-", "-", "half", "+"], referenceMinute: 30, region: .half, scaleLabel: "puoli")
            default:
                let past = minute < 30
                let reference = past ? 0 : 60
                let count = abs(minute - reference)
                return .init(tokens: [count == 15 ? "quarter" : "m\(count)", past ? "after" : "before", "-", past ? "@" : "+"],
                             referenceMinute: reference, region: past ? .past : .to, relation: past ? "yli" : "vaille",
                             scaleLabel: count == 15 ? "varttia" : nil)
            }
        },
        tileStyle: .init(wrapsCompactWords: true),
        omitsUnusedSlots: true,
        instructionKey: { rule in
            switch rule.region {
            case .whole: return nil
            case .beforeHalf, .half, .afterHalf: return "dino.question.sayTime.aroundHalf"
            case .past, .to: return "dino.question.sayTime.aroundHour"
            }
        }
    )

    private static let finnishDigits = ["nolla", "yksi", "kaksi", "kolme", "neljä", "viisi", "kuusi", "seitsemän",
                                        "kahdeksan", "yhdeksän"]

    private static func finnishNumber(_ value: Int) -> String {
        if value < 10 { return finnishDigits[value] }
        if value == 10 { return "kymmenen" }
        if value < 20 { return finnishDigits[value % 10] + "toista" }
        let tens = finnishDigits[value / 10] + "kymmentä"
        return value.isMultiple(of: 10) ? tens : tens + finnishDigits[value % 10]
    }

    static func finnishDigitalTime(_ time: ClockTime) -> String {
        let hour = finnishNumber(time.hour)
        if time.minute == 0 { return hour }
        let minute = finnishNumber(time.minute)
        return time.minute < 10 ? "\(hour) nolla \(minute)" : "\(hour) \(minute)"
    }

    static let norwegianBokmal = Self(
        code: "nb", hours: (0..<12).map { norwegianNumber($0 == 0 ? 12 : $0) },
        slots: [
            .words(.init(id: "minutes", title: "Minutter", choiceIDs: ["m1", "m5", "m10", "quarter"],
                         words: ["quarter": "kvart"], minuteValues: ["quarter": 15])),
            .words(.init(id: "direction", title: "På eller over", choiceIDs: ["before", "after"],
                         words: ["before": "på", "after": "over"])),
            .words(.init(id: "half", title: "Halv time", choiceIDs: ["half"], words: ["half": "halv"])),
            .hour(title: "Time")
        ],
        minuteWord: { count in count == 1 ? "ett minutt" : "\(norwegianNumber(count)) minutter" },
        rule: { minute in
            let reference: Int
            let region: DinoTimeReading.Region
            switch minute {
            case 0:
                return .init(tokens: ["-", "-", "-", "@"], referenceMinute: 0, region: .whole)
            case 1...19:
                (reference, region) = (0, .past)
            case 20...29:
                (reference, region) = (30, .beforeHalf)
            case 30:
                return .init(tokens: ["-", "-", "half", "+"], referenceMinute: 30, region: .half, scaleLabel: "halv")
            case 31...40:
                (reference, region) = (30, .afterHalf)
            default:
                (reference, region) = (60, .to)
            }
            let count = abs(minute - reference)
            let before = minute < reference
            let relation = before ? "på" : "over"
            let half = reference == 30
            return .init(tokens: [count == 15 ? "quarter" : "m\(count)", before ? "before" : "after",
                                  half ? "half" : "-", reference == 0 ? "@" : "+"],
                         referenceMinute: reference, region: region, relation: half ? "\(relation) halv" : relation,
                         scaleLabel: count == 15 ? "kvart" : nil)
        },
        omitsUnusedSlots: true,
        instructionKey: { rule in
            switch rule.region {
            case .whole: return nil
            case .beforeHalf, .half, .afterHalf: return "dino.question.sayTime.aroundHalf"
            case .past, .to: return "dino.question.sayTime.aroundHour"
            }
        }
    )

    private static let norwegianNumbers = ["null", "ett", "to", "tre", "fire", "fem", "seks", "sju", "åtte", "ni",
                                           "ti", "elleve", "tolv", "tretten", "fjorten", "femten",
                                           "seksten", "sytten", "atten", "nitten"]
    private static let norwegianTens = ["", "", "tjue", "tretti", "førti", "femti"]

    private static func norwegianNumber(_ value: Int) -> String {
        if value < norwegianNumbers.count { return norwegianNumbers[value] }
        let tens = norwegianTens[value / 10]
        let ones = value % 10
        return ones == 0 ? tens : tens + (ones == 1 ? "en" : norwegianNumbers[ones])
    }

    static func norwegianDigitalTime(_ time: ClockTime) -> String {
        let hour = norwegianNumber(time.hour)
        if time.minute == 0 { return hour }
        let minutes = norwegianNumber(time.minute)
        return time.minute < 10 ? "\(hour) null \(minutes)" : "\(hour) \(minutes)"
    }

    static let danish = Self(
        code: "da", hours: (0..<12).map { danishNumber($0 == 0 ? 12 : $0) },
        slots: [
            .words(.init(id: "minutes", title: "Minutter", choiceIDs: ["m1", "m5", "m10", "quarter", "m20"],
                         words: ["quarter": "kvart"], minuteValues: ["quarter": 15])),
            .words(.init(id: "direction", title: "Før eller efter", choiceIDs: ["before", "after"],
                         words: ["before": "i", "after": "over"])),
            .words(.init(id: "half", title: "Halv time", choiceIDs: ["half"], words: ["half": "halv"])),
            .hour(title: "Time")
        ],
        minuteWord: { count in count == 1 ? "ét minut" : "\(danishNumber(count)) minutter" },
        rule: { minute in
            let reference: Int
            let region: DinoTimeReading.Region
            switch minute {
            case 0:
                return .init(tokens: ["-", "-", "-", "@"], referenceMinute: 0, region: .whole)
            case 1...20:
                (reference, region) = (0, .past)
            case 21...29:
                (reference, region) = (30, .beforeHalf)
            case 30:
                return .init(tokens: ["-", "-", "half", "+"], referenceMinute: 30, region: .half, scaleLabel: "halv")
            case 31...39:
                (reference, region) = (30, .afterHalf)
            default:
                (reference, region) = (60, .to)
            }
            let count = abs(minute - reference)
            let before = minute < reference
            let relation = before ? "i" : "over"
            let half = reference == 30
            return .init(tokens: [count == 15 ? "quarter" : "m\(count)", before ? "before" : "after",
                                  half ? "half" : "-", reference == 0 ? "@" : "+"],
                         referenceMinute: reference, region: region, relation: half ? "\(relation) halv" : relation,
                         scaleLabel: count == 15 ? "kvart" : nil)
        },
        omitsUnusedSlots: true,
        instructionKey: { rule in
            switch rule.region {
            case .whole: return nil
            case .beforeHalf, .half, .afterHalf: return "dino.question.sayTime.aroundHalf"
            case .past, .to: return "dino.question.sayTime.aroundHour"
            }
        }
    )

    private static let danishNumbers = ["nul", "ét", "to", "tre", "fire", "fem", "seks", "syv", "otte", "ni",
                                        "ti", "elleve", "tolv", "tretten", "fjorten", "femten",
                                        "seksten", "sytten", "atten", "nitten"]
    private static let danishTens = ["", "", "tyve", "tredive", "fyrre", "halvtreds"]

    private static func danishNumber(_ value: Int) -> String {
        if value < danishNumbers.count { return danishNumbers[value] }
        let tens = danishTens[value / 10]
        let ones = value % 10
        let prefix = ones == 1 ? "en" : danishNumbers[ones]
        return ones == 0 ? tens : "\(prefix)og\(tens)"
    }

    static func danishDigitalTime(_ time: ClockTime) -> String {
        let hour = danishNumber(time.hour)
        if time.minute == 0 { return hour }
        let minutes = danishNumber(time.minute)
        return time.minute < 10 ? "\(hour) nul \(minutes)" : "\(hour) \(minutes)"
    }

    static let swedish = Self(
        code: "sv", hours: (0..<12).map { swedishNumber($0 == 0 ? 12 : $0) },
        slots: [
            .words(.init(id: "minutes", title: "Minuter", choiceIDs: ["m1", "m5", "m10", "quarter", "m20"],
                         words: ["quarter": "kvart"], minuteValues: ["quarter": 15])),
            .words(.init(id: "direction", title: "I eller över", choiceIDs: ["before", "after"],
                         words: ["before": "i", "after": "över"])),
            .words(.init(id: "half", title: "Halvtimme", choiceIDs: ["half"], words: ["half": "halv"])),
            .hour(title: "Timme")
        ],
        minuteWord: { count in count == 1 ? "en minut" : "\(swedishNumber(count)) minuter" },
        rule: { minute in
            var reading = danish.rule(minute)
            reading.relation = reading.relation.replacingOccurrences(of: "over", with: "över")
            return reading
        },
        omitsUnusedSlots: true,
        instructionKey: danish.instructionKey
    )

    private static let swedishClockNumbers: [String] = {
        let formatter = NumberFormatter()
        formatter.locale = Locale(identifier: "sv-SE")
        formatter.numberStyle = .spellOut
        // ICU inserts soft hyphens into Swedish compound numbers.
        return (0..<60).map { value in
            formatter.string(from: NSNumber(value: value))!.replacingOccurrences(of: "\u{00AD}", with: "")
        }
    }()

    private static func swedishNumber(_ value: Int) -> String {
        swedishClockNumbers[value]
    }

    static func swedishDigitalTime(_ time: ClockTime) -> String {
        let hour = swedishNumber(time.hour)
        if time.minute == 0 { return hour }
        let minutes = swedishNumber(time.minute)
        return time.minute < 10 ? "\(hour) noll \(minutes)" : "\(hour) \(minutes)"
    }

    static let slovak = Self(
        code: "sk", hours: slovakClockHours,
        slots: [
            .words(.init(id: "quarter", title: "Časť hodiny", choiceIDs: ["quarter", "threeQuarters"],
                         words: ["quarter": "štvrť na", "threeQuarters": "trištvrte na"])),
            .words(.init(id: "half", title: "Polhodina", choiceIDs: ["half"], words: ["half": "pol"])),
            .hour(title: "Hodina"),
            .words(.init(id: "minutes", title: "Minúty",
                         choiceIDs: (1..<60).filter { !$0.isMultiple(of: 15) }.map { "m\($0)" },
                         words: [:], minuteValues: ["m1": 1]))
        ],
        minuteWord: { slovakMinutes($0) },
        rule: { minute in
            switch minute {
            case 0: .init(tokens: ["-", "-", "@", "-"], referenceMinute: 0, region: .whole)
            case 15: .init(tokens: ["quarter", "-", "+", "-"], referenceMinute: 0, region: .beforeHalf)
            case 30: .init(tokens: ["-", "half", "+", "-"], referenceMinute: 0, region: .half)
            case 45: .init(tokens: ["threeQuarters", "-", "+", "-"], referenceMinute: 0, region: .to)
            default: .init(tokens: ["-", "-", "@", "m\(minute)"], referenceMinute: 0, region: .past)
            }
        },
        tileStyle: .init(wrapsCompactWords: true),
        inflectHour: { hour, rule in
            guard let index = slovakClockHours.firstIndex(of: hour) else { return hour }
            if rule.region == .half { return slovakHalfHours[index] }
            if rule.namedHourOffset == 1 { return hour == "jedna" ? "jednu" : hour }
            return slovakHours(index == 0 ? 12 : index)
        },
        omitsUnusedSlots: true
    )

    private static let slovakClockHours = (0..<12).map { slovakNumber($0 == 0 ? 12 : $0) }
    private static let slovakHalfHours = [
        "dvanástej", "jednej", "druhej", "tretej", "štvrtej", "piatej",
        "šiestej", "siedmej", "ôsmej", "deviatej", "desiatej", "jedenástej"
    ]

    private static func slovakNumber(_ value: Int) -> String {
        let small = ["nula", "jedna", "dve", "tri", "štyri", "päť", "šesť", "sedem", "osem", "deväť",
                     "desať", "jedenásť", "dvanásť", "trinásť", "štrnásť", "pätnásť",
                     "šestnásť", "sedemnásť", "osemnásť", "devätnásť"]
        if value < 20 { return small[value] }
        let tens = ["dvadsať", "tridsať", "štyridsať", "päťdesiat"][value / 10 - 2]
        switch value % 10 {
        case 0: return tens
        case 1: return tens + "jeden"
        case 2: return tens + "dva"
        default: return tens + small[value % 10]
        }
    }

    static func slovakHours(_ count: Int, number: String? = nil) -> String {
        slovakQuantity(count, number: number, unit: ("hodina", "hodiny", "hodín"))
    }

    static func slovakMinutes(_ count: Int, number: String? = nil) -> String {
        slovakQuantity(count, number: number, unit: ("minúta", "minúty", "minút"))
    }

    private static func slovakQuantity(_ count: Int, number: String?, unit: (one: String, few: String, other: String)) -> String {
        let amount = count == 1 || count == 2 ? slovakNumber(count) : number ?? slovakNumber(count)
        let noun = count == 1 ? unit.one : (2...4).contains(count) ? unit.few : unit.other
        return "\(amount) \(noun)"
    }

    static func slovakDigitalTime(_ time: ClockTime) -> String {
        let hour = slovakHours(time.hour)
        return time.minute == 0 ? hour : "\(hour) \(slovakMinutes(time.minute))"
    }

    static let czech = Self(
        code: "cs", hours: czechClockHours,
        slots: [
            .words(.init(id: "quarter", title: "Část hodiny", choiceIDs: ["quarter", "threeQuarters"],
                         words: ["quarter": "čtvrt na", "threeQuarters": "tři čtvrtě na"])),
            .words(.init(id: "half", title: "Půlhodina", choiceIDs: ["half"], words: ["half": "půl"])),
            .hour(title: "Hodina"),
            .words(.init(id: "minutes", title: "Minuty",
                         choiceIDs: (1..<60).filter { !$0.isMultiple(of: 15) }.map { "m\($0)" },
                         words: [:], minuteValues: ["m1": 1]))
        ],
        minuteWord: { "a \(czechMinutes($0))" },
        rule: { minute in
            switch minute {
            case 0: .init(tokens: ["-", "-", "@", "-"], referenceMinute: 0, region: .whole)
            case 15: .init(tokens: ["quarter", "-", "+", "-"], referenceMinute: 0, region: .beforeHalf)
            case 30: .init(tokens: ["-", "half", "+", "-"], referenceMinute: 0, region: .half)
            case 45: .init(tokens: ["threeQuarters", "-", "+", "-"], referenceMinute: 0, region: .to)
            default: .init(tokens: ["-", "-", "@", "m\(minute)"], referenceMinute: 0, region: .past)
            }
        },
        tileStyle: .init(wrapsCompactWords: true),
        inflectHour: { hour, rule in
            guard let index = czechClockHours.firstIndex(of: hour) else { return hour }
            if rule.region == .half { return czechHalfHours[index] }
            if rule.namedHourOffset == 1 { return hour == "jedna" ? "jednu" : hour }
            return czechHours(index == 0 ? 12 : index)
        },
        omitsUnusedSlots: true
    )

    private static let czechClockHours = (0..<12).map { czechNumber($0 == 0 ? 12 : $0) }
    private static let czechHalfHours = [
        "dvanácté", "jedné", "druhé", "třetí", "čtvrté", "páté",
        "šesté", "sedmé", "osmé", "deváté", "desáté", "jedenácté"
    ]

    private static func czechNumber(_ value: Int) -> String {
        let small = ["nula", "jedna", "dvě", "tři", "čtyři", "pět", "šest", "sedm", "osm", "devět",
                     "deset", "jedenáct", "dvanáct", "třináct", "čtrnáct", "patnáct",
                     "šestnáct", "sedmnáct", "osmnáct", "devatenáct"]
        if value < 20 { return small[value] }
        let tens = ["dvacet", "třicet", "čtyřicet", "padesát"][value / 10 - 2]
        return value.isMultiple(of: 10) ? tens : "\(tens) \(small[value % 10])"
    }

    static func czechHours(_ count: Int, number: String? = nil) -> String {
        czechQuantity(count, number: number, unit: ("hodina", "hodiny", "hodin"))
    }

    static func czechMinutes(_ count: Int, number: String? = nil) -> String {
        czechQuantity(count, number: number, unit: ("minuta", "minuty", "minut"))
    }

    private static func czechQuantity(_ count: Int, number: String?, unit: (one: String, few: String, other: String)) -> String {
        let amount = count == 1 || count == 2 ? czechNumber(count) : number ?? czechNumber(count)
        let noun = count == 1 ? unit.one : (2...4).contains(count) ? unit.few : unit.other
        return "\(amount) \(noun)"
    }

    static func czechDigitalTime(_ time: ClockTime) -> String {
        let hour = czechHours(time.hour)
        return time.minute == 0 ? hour : "\(hour) a \(czechMinutes(time.minute))"
    }

    static let polish = Self(
        code: "pl", hours: polishClockHours,
        slots: [
            .words(.init(id: "expression", title: "Sposób", choiceIDs: polishExpressionIDs,
                         words: polishExpressionWords, minuteValues: polishExpressionMinutes)),
            .hour(title: "Godzina")
        ],
        minuteWord: { polishNumber($0, feminine: true) },
        rule: { minute in
            switch minute {
            case 0:
                return .init(tokens: ["-", "@"], referenceMinute: 0, region: .whole)
            case 15:
                return .init(tokens: ["quarterPast", "@"], referenceMinute: 0, region: .past,
                             relation: "po", scaleLabel: "kwadrans")
            case 30:
                return .init(tokens: ["half", "+"], referenceMinute: 0, region: .half,
                             relation: "wpół", scaleLabel: "wpół")
            case 45:
                return .init(tokens: ["quarterTo", "+"], referenceMinute: 60, region: .to,
                             relation: "za", scaleLabel: "kwadrans")
            case 1..<30:
                return .init(tokens: ["p\(minute)", "@"], referenceMinute: 0, region: .past, relation: "po")
            default:
                return .init(tokens: ["z\(60 - minute)", "+"], referenceMinute: 60, region: .to, relation: "za")
            }
        },
        tileStyle: .init(wrapsCompactWords: true),
        inflectHour: { hour, rule in
            guard let index = polishClockHours.firstIndex(of: hour) else { return hour }
            switch rule.region {
            case .past, .half: return polishObliqueHours[index]
            case .whole, .beforeHalf, .afterHalf, .to: return hour
            }
        },
        omitsUnusedSlots: true,
        instructionKey: { rule in
            switch rule.region {
            case .half: "dino.question.sayTime.aroundHalf"
            case .past, .to: "dino.question.sayTime.aroundHour"
            case .whole, .beforeHalf, .afterHalf: nil
            }
        }
    )

    private static let polishClockHours = [
        "dwunasta", "pierwsza", "druga", "trzecia", "czwarta", "piąta",
        "szósta", "siódma", "ósma", "dziewiąta", "dziesiąta", "jedenasta"
    ]
    private static let polishObliqueHours = [
        "dwunastej", "pierwszej", "drugiej", "trzeciej", "czwartej", "piątej",
        "szóstej", "siódmej", "ósmej", "dziewiątej", "dziesiątej", "jedenastej"
    ]

    private static let polishExpressionWords: [String: String] = {
        var words = ["quarterPast": "kwadrans po", "quarterTo": "za kwadrans", "half": "wpół do"]
        for minute in 1...29 where minute != 15 {
            let count = polishNumber(minute, feminine: true)
            words["p\(minute)"] = minute == 1 ? "minuta po" : "\(count) po"
            words["z\(minute)"] = minute == 1 ? "za minutę" : "za \(count)"
        }
        return words
    }()

    private static let polishExpressionMinutes: [String: Int] = {
        var values = ["quarterPast": 15, "quarterTo": 45, "half": 30]
        for minute in 1...29 where minute != 15 {
            values["p\(minute)"] = minute
            values["z\(minute)"] = 60 - minute
        }
        return values
    }()

    private static let polishExpressionIDs = polishExpressionWords.keys.sorted()

    static func polishNumber(_ value: Int, feminine: Bool) -> String {
        let small = ["zero", "jeden", feminine ? "dwie" : "dwa", "trzy", "cztery", "pięć", "sześć", "siedem",
                     "osiem", "dziewięć", "dziesięć", "jedenaście", "dwanaście", "trzynaście", "czternaście",
                     "piętnaście", "szesnaście", "siedemnaście", "osiemnaście", "dziewiętnaście"]
        if value < small.count { return small[value] }
        let tens = ["dwadzieścia", "trzydzieści", "czterdzieści", "pięćdziesiąt"][value / 10 - 2]
        let ones = value % 10
        return ones == 0 ? tens : "\(tens) \(polishNumber(ones, feminine: feminine))"
    }

    static func polishHours(_ count: Int, number: String) -> String {
        polishQuantity(count, number: number, one: "godzina", few: "godziny", many: "godzin")
    }

    static func polishMinutes(_ count: Int, number: String) -> String {
        polishQuantity(count, number: number, one: "minuta", few: "minuty", many: "minut")
    }

    private static func polishQuantity(_ count: Int, number: String, one: String, few: String, many: String) -> String {
        if count == 1 { return "jedna \(one)" }
        if count == 2 { return "dwie \(few)" }
        let tens = count % 10
        let hundreds = count % 100
        let form = (2...4).contains(tens) && !(12...14).contains(hundreds) ? few : many
        return "\(number) \(form)"
    }

    static func polishDigitalHour(_ hour: Int) -> String {
        switch hour {
        case 0: return "zerowa"
        case 1...12: return polishClockHours[hour % 12]
        case 13: return "trzynasta"
        case 14: return "czternasta"
        case 15: return "piętnasta"
        case 16: return "szesnasta"
        case 17: return "siedemnasta"
        case 18: return "osiemnasta"
        case 19: return "dziewiętnasta"
        case 20: return "dwudziesta"
        case 21: return "dwudziesta pierwsza"
        case 22: return "dwudziesta druga"
        default: return "dwudziesta trzecia"
        }
    }

    static func polishDigitalTime(_ time: ClockTime) -> String {
        if time.hour == 0, time.minute == 0 { return "północ" }
        if time.hour == 12, time.minute == 0 { return "południe" }
        let hour = polishDigitalHour(time.hour)
        guard time.minute != 0 else { return hour }
        let minutes = polishNumber(time.minute, feminine: false)
        return time.minute < 10 ? "\(hour) zero \(minutes)" : "\(hour) \(minutes)"
    }

    static let catalan = Self(
        code: "ca", hours: (0..<12).map { catalanNumber($0 == 0 ? 12 : $0, feminine: true) },
        slots: [
            .words(.init(id: "quarters", title: "Quarts", choiceIDs: ["q1", "q2", "q3"],
                         words: ["q1": "un quart", "q2": "dos quarts", "q3": "tres quarts"])),
            .words(.init(id: "extraMinutes", title: "Minuts", choiceIDs: (1..<15).map { "m\($0)" },
                         words: [:], minuteValues: ["m1": 1])),
            .hour(title: "Hora"),
            .words(.init(id: "pastMinutes", title: "Minuts", choiceIDs: (0..<15).map { "m\($0)" },
                         words: ["m0": "en punt"], minuteValues: ["m0": 0]))
        ],
        minuteWord: { "i \(catalanMinuteWords($0))" },
        rule: { minute in
            let quarters = minute / 15
            guard quarters > 0 else {
                return .init(tokens: ["-", "-", "@", "m\(minute)"], referenceMinute: 0,
                             region: minute == 0 ? .whole : .past)
            }
            let remainder = minute % 15
            let region: DinoTimeReading.Region = switch quarters {
            case 1: .beforeHalf
            case 2: .afterHalf
            default: .to
            }
            return .init(tokens: ["q\(quarters)", remainder == 0 ? "-" : "m\(remainder)", "+", "-"],
                         referenceMinute: 0, region: region)
        },
        tileStyle: .init(wrapsCompactWords: true),
        inflectHour: { hour, rule in
            if rule.namedHourOffset == 1 {
                return ["una", "onze"].contains(hour) ? "d’\(hour)" : "de \(hour)"
            }
            return hour == "una" ? "la una" : "les \(hour)"
        },
        omitsUnusedSlots: true
    )

    private static func catalanNumber(_ value: Int, feminine: Bool = false) -> String {
        let small = ["zero", "un", "dos", "tres", "quatre", "cinc", "sis", "set", "vuit", "nou",
                     "deu", "onze", "dotze", "tretze", "catorze", "quinze", "setze", "disset", "divuit", "dinou"]
        let ones = value % 10
        let unit = switch ones {
        case 1 where feminine: "una"
        case 2 where feminine: "dues"
        default: small[ones]
        }
        if value < 10 { return unit }
        if value < 20 { return small[value] }
        let tens = ["vint", "trenta", "quaranta", "cinquanta"][value / 10 - 2]
        if ones == 0 { return tens }
        return value < 30 ? "vint-i-\(unit)" : "\(tens)-\(unit)"
    }

    private static func catalanMinuteWords(_ minute: Int) -> String {
        minute == 1 ? "un minut" : "\(catalanNumber(minute)) minuts"
    }

    static func catalanDigitalTime(_ time: ClockTime) -> String {
        let hour = time.hour == 1 ? "la una" : "les \(catalanNumber(time.hour, feminine: true)) hores"
        return time.minute == 0 ? hour : "\(hour) i \(catalanMinuteWords(time.minute))"
    }

    static let romanian = hourThenDirection(
        code: "ro", hours: (0..<12).map { romanianTimeNumber($0 == 0 ? 12 : $0) },
        expressionTitle: "Expresie", directionTitle: "Legătură",
        exact: "fix", past: "și", oneMinute: "un minut",
        quarter: "un sfert", quarterLabel: "¼", half: "jumătate",
        hourTitle: "Ora", minuteTitle: "Minute", to: "fără",
        minuteWord: { romanianTimeNumber($0) }
    )

    // Both clock hours and counted minutes use the feminine forms of two and its compounds.
    private static func romanianTimeNumber(_ value: Int) -> String {
        let small = ["zero", "unu", "două", "trei", "patru", "cinci", "șase", "șapte", "opt", "nouă",
                     "zece", "unsprezece", "douăsprezece", "treisprezece", "paisprezece",
                     "cincisprezece", "șaisprezece", "șaptesprezece", "optsprezece", "nouăsprezece"]
        if value < 20 { return small[value] }
        let tens = ["douăzeci", "treizeci", "patruzeci", "cincizeci"][value / 10 - 2]
        let ones = value % 10
        return ones == 0 ? tens : "\(tens) și \(small[ones])"
    }

    static func romanianDigitalTime(_ time: ClockTime) -> String {
        let hour = "ora \(romanianTimeNumber(time.hour))"
        guard time.minute != 0 else { return hour }
        let minutes = romanianQuantity(time.minute, number: romanianTimeNumber(time.minute),
                                       singular: "un minut", plural: "minute")
        return "\(hour) și \(minutes)"
    }

    static func romanianQuantity(_ count: Int, number: String, singular: String, plural: String) -> String {
        if count == 1 { return singular }
        let remainder = count % 100
        let link = remainder >= 20 || (count >= 100 && remainder == 0) ? " de " : " "
        return "\(number)\(link)\(plural)"
    }

    static let italian = hourThenDirection(
        code: "it", hours: (0..<12).map { italianClockHour($0 == 0 ? 12 : $0) },
        expressionTitle: "Espressione", directionTitle: "Collegamento",
        exact: "in punto", past: "e", oneMinute: "un minuto",
        quarter: "un quarto", quarterLabel: "¼", half: "mezza",
        hourTitle: "Ore", minuteTitle: "Minuti", to: "meno",
        minuteWord: { italianClockNumbers[$0] }
    )

    private static let italianClockNumbers: [String] = {
        let formatter = NumberFormatter()
        formatter.locale = Locale(identifier: "it-IT")
        formatter.numberStyle = .spellOut
        return (0..<60).map { value in
            formatter.string(from: NSNumber(value: value))!.replacingOccurrences(of: "\u{00AD}", with: "")
        }
    }()

    private static func italianClockHour(_ hour: Int) -> String {
        hour == 1 ? "l’una" : "le \(italianClockNumbers[hour])"
    }

    static func italianDigitalTime(_ time: ClockTime) -> String {
        let hour = time.hour == 0 ? "mezzanotte" : italianClockHour(time.hour)
        if time.minute == 0 { return time.hour == 12 ? "mezzogiorno" : hour }
        let minutes = time.minute == 1 ? "un minuto" : italianClockNumbers[time.minute]
        return "\(hour) e \(minutes)"
    }

    static let spanish = hourThenDirection(
        code: "es", hours: (0..<12).map { spanishClockHour($0 == 0 ? 12 : $0) },
        expressionTitle: "Expresión", directionTitle: "Enlace",
        exact: "en punto", past: "y", oneMinute: "un minuto",
        quarter: "cuarto", quarterLabel: "cuarto", half: "media",
        minuteWord: { spanishClockNumber($0) }
    )

    static let mexicanSpanish = Self(
        code: "es-MX", hours: spanish.hours,
        slots: [
            .words(.init(id: "remainingMinutes", title: "Minutos", choiceIDs: (1..<30).map { "m\($0)" },
                         words: Dictionary(uniqueKeysWithValues: (1..<30).map { minute in
                             let count = switch minute {
                             case 1: "un minuto"
                             case 15: "cuarto"
                             default: spanishClockNumber(minute)
                             }
                             return ("m\(minute)", "\(count) para")
                         }), minuteValues: ["m1": 1])),
            .hour(title: "Horas"),
            .words(.init(id: "pastMinutes", title: "Minutos", choiceIDs: (0...30).map { "m\($0)" },
                         words: ["m0": "en punto", "m1": "y un minuto", "m15": "y cuarto", "m30": "y media"],
                         minuteValues: ["m0": 0]))
        ],
        minuteWord: { "y \(spanishClockNumber($0))" },
        rule: { minute in
            switch minute {
            case 0:
                return .init(tokens: ["-", "@", "m0"], referenceMinute: 0, region: .whole)
            case 15:
                return .init(tokens: ["-", "@", "m15"], referenceMinute: 0, region: .past,
                             relation: "y", scaleLabel: "cuarto")
            case 30:
                return .init(tokens: ["-", "@", "m30"], referenceMinute: 0, region: .half,
                             relation: "y", scaleLabel: "media")
            case 1..<30:
                return .init(tokens: ["-", "@", "m\(minute)"], referenceMinute: 0, region: .past, relation: "y")
            default:
                return .init(tokens: ["m\(60 - minute)", "+", "-"], referenceMinute: 60, region: .to,
                             relation: "para", scaleLabel: minute == 45 ? "cuarto" : nil)
            }
        },
        omitsUnusedSlots: true
    )

    static let europeanPortuguese = hourThenDirection(
        code: "pt-PT", hours: (0..<12).map { hour in
            portugueseClockNumber(hour == 0 ? 12 : hour, feminine: true)
        },
        expressionTitle: "Expressão", directionTitle: "Ligação",
        exact: "em ponto", past: "e", oneMinute: "um minuto",
        quarter: "um quarto", quarterLabel: "quarto", half: "meia",
        minuteWord: { portugueseClockNumber($0) },
        inflectHour: { hour, rule in hour == "uma" && rule.region == .whole ? "uma hora" : hour }
    )

    /// The hour is followed by either a fixed expression or a direction and amount.
    private static func hourThenDirection(
        code: String, hours: [String], expressionTitle: String, directionTitle: String,
        exact: String, past: String, oneMinute: String, quarter: String, quarterLabel: String, half: String,
        hourTitle: String = "Horas", minuteTitle: String = "Minutos", to: String = "menos",
        minuteWord: @escaping @Sendable (Int) -> String,
        inflectHour: @escaping @Sendable (String, SpokenTimeRule) -> String = { hour, _ in hour }
    ) -> Self {
        Self(
            code: code, hours: hours,
            slots: [
                .hour(title: hourTitle),
                .words(.init(id: "expression", title: expressionTitle, choiceIDs: ["exact", "quarterPast", "half"],
                             words: ["exact": exact, "quarterPast": "\(past) \(quarter)", "half": "\(past) \(half)"])),
                .words(.init(id: "direction", title: directionTitle, choiceIDs: ["past", "to"],
                             words: ["past": past, "to": to])),
                .words(.init(id: "minutes", title: minuteTitle, choiceIDs: (1..<30).map { "m\($0)" },
                             words: ["m1": oneMinute, "m15": quarter], minuteValues: ["m1": 1]))
            ],
            minuteWord: minuteWord,
            rule: { minute in
                switch minute {
                case 0:
                    return .init(tokens: ["@", "exact", "-", "-"], referenceMinute: 0, region: .whole)
                case 30:
                    return .init(tokens: ["@", "half", "-", "-"], referenceMinute: 0, region: .half,
                                 relation: past, scaleLabel: half)
                default:
                    let beforeNextHour = minute > 30
                    let count = beforeNextHour ? 60 - minute : minute
                    return .init(tokens: [beforeNextHour ? "+" : "@", "-", beforeNextHour ? "to" : "past", "m\(count)"],
                                 referenceMinute: beforeNextHour ? 60 : 0, region: beforeNextHour ? .to : .past,
                                 relation: beforeNextHour ? to : past, scaleLabel: count == 15 ? quarterLabel : nil)
                }
            },
            tileStyle: .init(wrapsCompactWords: true),
            inflectHour: inflectHour,
            omitsUnusedSlots: true
        )
    }

    static let brazilianPortuguese = Self(
        code: "pt-BR", hours: (0..<12).map { hour in
            portugueseClockNumber(hour == 0 ? 12 : hour, feminine: true)
        },
        slots: [
            .words(.init(id: "remainingMinutes", title: "Minutos", choiceIDs: (1..<30).map { "m\($0)" },
                         words: Dictionary(uniqueKeysWithValues: (1..<30).map { minute in
                             let count = minute == 1 ? "um minuto" : portugueseClockNumber(minute, brazilian: true)
                             return ("m\(minute)", "\(count) para")
                         }), minuteValues: ["m1": 1])),
            .hour(title: "Horas"),
            .words(.init(id: "pastMinutes", title: "Minutos", choiceIDs: (0...30).map { "m\($0)" },
                         words: ["m0": "em ponto", "m1": "e um minuto", "m30": "e meia"],
                         minuteValues: ["m0": 0]))
        ],
        minuteWord: { "e \(portugueseClockNumber($0, brazilian: true))" },
        rule: { minute in
            switch minute {
            case 0:
                return .init(tokens: ["-", "@", "m0"], referenceMinute: 0, region: .whole)
            case 1...30:
                return .init(tokens: ["-", "@", "m\(minute)"], referenceMinute: 0,
                             region: minute == 30 ? .half : .past, relation: "e",
                             scaleLabel: minute == 30 ? "meia" : nil)
            default:
                return .init(tokens: ["m\(60 - minute)", "+", "-"], referenceMinute: 60, region: .to, relation: "para")
            }
        },
        tileStyle: .init(wrapsCompactWords: true),
        inflectHour: { hour, rule in rule.region == .to && hour != "uma" ? "as \(hour)" : hour },
        omitsUnusedSlots: true
    )

    private static func portugueseClockNumber(_ value: Int, feminine: Bool = false, brazilian: Bool = false) -> String {
        if brazilian {
            switch value {
            case 16: return "dezesseis"
            case 17: return "dezessete"
            case 19: return "dezenove"
            default: break
            }
        }
        let small = ["zero", "um", "dois", "três", "quatro", "cinco", "seis", "sete", "oito", "nove", "dez",
                     "onze", "doze", "treze", "catorze", "quinze", "dezasseis", "dezassete", "dezoito", "dezanove"]
        let ones = value % 10
        let unit = switch ones {
        case 1 where feminine: "uma"
        case 2 where feminine: "duas"
        default: small[ones]
        }
        guard value >= 20 else { return value < 10 ? unit : small[value] }
        let tens = ["vinte", "trinta", "quarenta", "cinquenta"][value / 10 - 2]
        return ones == 0 ? tens : "\(tens) e \(unit)"
    }

    static func portugueseDigitalTime(_ time: ClockTime, brazilian: Bool = false) -> String {
        let hour = switch time.hour {
        case 0: "meia-noite"
        case 1: "uma hora"
        case 12: "meio-dia"
        default: "\(portugueseClockNumber(time.hour, feminine: true, brazilian: brazilian)) horas"
        }
        switch time.minute {
        case 0: return hour
        case 1: return "\(hour) e um minuto"
        default: return "\(hour) e \(portugueseClockNumber(time.minute, brazilian: brazilian)) minutos"
        }
    }

    private static func spanishClockNumber(_ value: Int) -> String {
        let small = ["cero", "uno", "dos", "tres", "cuatro", "cinco", "seis", "siete", "ocho", "nueve",
                     "diez", "once", "doce", "trece", "catorce", "quince", "dieciséis", "diecisiete",
                     "dieciocho", "diecinueve", "veinte", "veintiuno", "veintidós", "veintitrés", "veinticuatro",
                     "veinticinco", "veintiséis", "veintisiete", "veintiocho", "veintinueve"]
        guard value >= 30 else { return small[value] }
        let tens = ["treinta", "cuarenta", "cincuenta"][value / 10 - 3]
        let ones = value % 10
        return ones == 0 ? tens : "\(tens) y \(small[ones])"
    }

    private static func spanishClockHour(_ value: Int) -> String {
        value == 1 ? "la una" : "las \(spanishClockNumber(value))"
    }

    static func spanishDigitalTime(_ time: ClockTime) -> String {
        let hour = time.hour == 0 ? "las cero horas" : spanishClockHour(time.hour)
        return switch time.minute {
        case 0: hour
        case 1: "\(hour) y un minuto"
        default: "\(hour) y \(spanishClockNumber(time.minute))"
        }
    }

    static func mexicanDigitalTime(_ time: ClockTime) -> String {
        let hour = time.hour == 1 ? "la una" : "\(spanishClockHour(time.hour)) horas"
        return switch time.minute {
        case 0: hour
        case 1: "\(hour) con un minuto"
        default: "\(hour) con \(spanishClockNumber(time.minute)) minutos"
        }
    }

    static let french = Self(
        code: "fr", hours: (0..<12).map { frenchClockHour($0 == 0 ? 12 : $0) },
        slots: [
            .hour(title: "Heures"),
            .words(.init(id: "minutes", title: "Minutes", choiceIDs: (1..<60).map { "m\($0)" },
                         words: [:], minuteValues: ["m1": 1])),
            .words(.init(id: "expression", title: "Formule",
                         choiceIDs: ["quarterPast", "half", "quarterTo"],
                         words: ["quarterPast": "et quart", "half": "et demie", "quarterTo": "moins le quart"])),
            .words(.init(id: "remainingMinutes", title: "Minutes",
                         choiceIDs: ["before5", "before10", "before20"],
                         words: ["before5": "moins cinq", "before10": "moins dix", "before20": "moins vingt"]))
        ],
        minuteWord: { frenchClockNumber($0) },
        rule: { minute in
            switch minute {
            case 0:
                return .init(tokens: ["@", "-", "-", "-"], referenceMinute: 0, region: .whole)
            case 15:
                return .init(tokens: ["@", "-", "quarterPast", "-"], referenceMinute: 0, region: .past,
                             scaleLabel: "quart")
            case 30:
                return .init(tokens: ["@", "-", "half", "-"], referenceMinute: 0, region: .half,
                             scaleLabel: "demie")
            case 45:
                return .init(tokens: ["+", "-", "quarterTo", "-"], referenceMinute: 60, region: .to,
                             relation: "moins", scaleLabel: "quart")
            case 40, 50, 55:
                return .init(tokens: ["+", "-", "-", "before\(60 - minute)"], referenceMinute: 60,
                             region: .to, relation: "moins")
            default:
                return .init(tokens: ["@", "m\(minute)", "-", "-"], referenceMinute: 0, region: .past)
            }
        },
        omitsUnusedSlots: true
    )

    private static func frenchClockHour(_ value: Int) -> String {
        "\(frenchClockNumber(value)) \(value == 1 ? "heure" : "heures")"
    }

    private static func frenchClockNumber(_ value: Int) -> String {
        let small = ["zéro", "une", "deux", "trois", "quatre", "cinq", "six", "sept", "huit", "neuf",
                     "dix", "onze", "douze", "treize", "quatorze", "quinze", "seize",
                     "dix-sept", "dix-huit", "dix-neuf"]
        guard value >= 20 else { return small[value] }
        let tens = ["vingt", "trente", "quarante", "cinquante"][value / 10 - 2]
        switch value % 10 {
        case 0: return tens
        case 1: return "\(tens) et une"
        default: return "\(tens)-\(small[value % 10])"
        }
    }

    static func frenchDigitalTime(_ time: ClockTime) -> String {
        let hour = switch time.hour {
        case 0: "minuit"
        case 12: "midi"
        default: frenchClockHour(time.hour)
        }
        return time.minute == 0 ? hour : "\(hour) \(frenchClockNumber(time.minute))"
    }

    static let urdu = Self(
        code: "ur", hours: (0..<12).map { urduNumber($0 == 0 ? 12 : $0) },
        slots: [
            .words(.init(id: "quarter", title: "وقت کا لفظ",
                         choiceIDs: ["quarterPast", "exact", "quarterTo"],
                         words: ["quarterPast": "سوا", "exact": "ٹھیک", "quarterTo": "پونے"])),
            .hour(title: "گھنٹہ"),
            .words(.init(id: "minutes", title: "منٹ",
                         choiceIDs: (1..<60).map { "m\($0)" }, words: [:],
                         minuteValues: ["m1": 1]))
        ],
        minuteWord: { "\(urduNumber($0)) منٹ" },
        rule: { minute in
            switch minute {
            case 0:
                return .init(tokens: ["-", "@", "-"], referenceMinute: 0, region: .whole)
            case 15:
                return .init(tokens: ["quarterPast", "@", "-"], referenceMinute: 0, region: .past)
            case 30:
                return .init(tokens: ["-", "@", "-"], referenceMinute: 0, region: .half)
            case 45:
                return .init(tokens: ["quarterTo", "+", "-"], referenceMinute: 60, region: .to)
            default:
                return .init(tokens: ["-", "@", "m\(minute)"], referenceMinute: 0, region: .past)
            }
        },
        inflectHour: { hour, rule in
            if rule.region == .half {
                switch hour {
                case "ایک": return "ڈیڑھ بجے"
                case "دو": return "ڈھائی بجے"
                default: return "ساڑھے \(hour) بجے"
                }
            }
            return rule.tokens[2] == "-" ? "\(hour) بجے" : "\(hour) بج کر"
        },
        omitsUnusedSlots: true, promptNotation: .twelve
    )

    // The forms from 1 to 59 are used for hours and exact minutes.
    static func urduNumber(_ value: Int) -> String {
        urduNumbers[value]
    }

    private static let urduNumbers = [
        "صفر", "ایک", "دو", "تین", "چار", "پانچ", "چھ", "سات", "آٹھ", "نو",
        "دس", "گیارہ", "بارہ", "تیرہ", "چودہ", "پندرہ", "سولہ", "سترہ", "اٹھارہ", "انیس",
        "بیس", "اکیس", "بائیس", "تیئیس", "چوبیس", "پچیس", "چھبیس", "ستائیس", "اٹھائیس", "انتیس",
        "تیس", "اکتیس", "بتیس", "تینتیس", "چونتیس", "پینتیس", "چھتیس", "سینتیس", "اڑتیس", "انتالیس",
        "چالیس", "اکتالیس", "بیالیس", "تینتالیس", "چوالیس", "پینتالیس", "چھیالیس", "سینتالیس", "اڑتالیس", "انچاس",
        "پچاس", "اکیاون", "باون", "ترپن", "چوّن", "پچپن", "چھپن", "ستاون", "اٹھاون", "انسٹھ"
    ]

    static let hebrew = Self(
        code: "he", hours: (0..<12).map { hebrewNumber($0 == 0 ? 12 : $0) },
        slots: [
            .words(.init(id: "remaining", title: "כמה דקות",
                         choiceIDs: (1..<30).map { $0 == 15 ? "quarterTo" : "m\($0)" },
                         words: ["quarterTo": "רבע"], minuteValues: ["quarterTo": 15])),
            .hour(title: "איזו שעה"),
            .words(.init(id: "minutes", title: "כמה דקות",
                         choiceIDs: (1...30).map(hebrewPastToken),
                         words: Dictionary(uniqueKeysWithValues: (1...30).map { minute in
                             let word = switch minute {
                             case 15: "ורבע"
                             case 30: "וחצי"
                             default: "ו" + hebrewMinutes(minute)
                             }
                             return (hebrewPastToken(minute), word)
                         }), minuteValues: ["quarterPast": 15, "half": 30]))
        ],
        minuteWord: { hebrewMinutes($0) },
        rule: { minute in
            switch minute {
            case 0: return .init(tokens: ["-", "@", "-"], referenceMinute: 0, region: .whole)
            case 30: return .init(tokens: ["-", "@", "half"], referenceMinute: 0, region: .half)
            case 1..<30:
                return .init(tokens: ["-", "@", hebrewPastToken(minute)], referenceMinute: 0, region: .past)
            default:
                let remaining = 60 - minute
                return .init(tokens: [remaining == 15 ? "quarterTo" : "m\(remaining)", "+", "-"],
                             referenceMinute: 60, region: .to)
            }
        },
        inflectHour: { hour, rule in rule.region == .to ? "ל" + hour : hour },
        omitsUnusedSlots: true, promptNotation: .twelve
    )

    private static func hebrewPastToken(_ minute: Int) -> String {
        switch minute {
        case 15: return "quarterPast"
        case 30: return "half"
        default: return "m\(minute)"
        }
    }

    static func hebrewMinutes(_ minute: Int) -> String {
        switch minute {
        case 1: return "דקה אחת"
        case 2: return "שתי דקות"
        default: return "\(hebrewNumber(minute)) דקות"
        }
    }

    /// Feminine cardinal forms agree with both hour and minute in Hebrew.
    static func hebrewNumber(_ value: Int) -> String {
        let units = ["אפס", "אחת", "שתיים", "שלוש", "ארבע", "חמש", "שש", "שבע", "שמונה", "תשע"]
        let teens = ["עשר", "אחת עשרה", "שתים עשרה", "שלוש עשרה", "ארבע עשרה",
                     "חמש עשרה", "שש עשרה", "שבע עשרה", "שמונה עשרה", "תשע עשרה"]
        let tens = ["", "", "עשרים", "שלושים", "ארבעים", "חמישים"]
        if value < 10 { return units[value] }
        if value < 20 { return teens[value - 10] }
        let remainder = value % 10
        let decade = tens[value / 10]
        return remainder == 0 ? decade : "\(decade) ו\(units[remainder])"
    }

    static let simplifiedChinese = chinese(code: "zh-Hans", hourTitle: "几点", minuteTitle: "几分", hourWord: simplifiedChineseHour)
    static let traditionalChinese = chinese(code: "zh-Hant", hourTitle: "幾點", minuteTitle: "幾分", hourWord: traditionalChineseHour)

    private static func chinese(code: String, hourTitle: String, minuteTitle: String,
                                hourWord: (Int) -> String) -> Self {
        Self(
            code: code, hours: (0..<12).map { hourWord($0 == 0 ? 12 : $0) },
            slots: [
                .hour(title: hourTitle),
                .words(.init(id: "minutes", title: minuteTitle,
                             choiceIDs: (1..<60).map { $0 == 30 ? "half" : "m\($0)" },
                             words: ["half": "半"], minuteValues: ["half": 30]))
            ],
            minuteWord: { chineseClockMinute($0) },
            rule: { minute in
                switch minute {
                case 0: return .init(tokens: ["@", "-"], referenceMinute: 0, region: .whole)
                case 30: return .init(tokens: ["@", "half"], referenceMinute: 0, region: .half)
                default: return .init(tokens: ["@", "m\(minute)"], referenceMinute: 0, region: .past)
                }
            },
            tileStyle: .init(separator: "", wrapsCompactWords: true),
            descriptionStyle: .init(separator: ""),
            omitsUnusedSlots: true, promptNotation: .twentyFour
        )
    }

    static func simplifiedChineseHour(_ hour: Int) -> String {
        (hour == 2 ? "两" : chineseNumber(hour)) + "点"
    }

    static func traditionalChineseHour(_ hour: Int) -> String {
        (hour == 2 ? "兩" : chineseNumber(hour)) + "點"
    }

    static func chineseClockMinute(_ minute: Int) -> String {
        (minute < 10 ? "零" : "") + chineseNumber(minute) + "分"
    }

    /// Spell the clock's hour and minute values, which are always below 60.
    private static func chineseNumber(_ value: Int) -> String {
        let digits = ["零", "一", "二", "三", "四", "五", "六", "七", "八", "九"]
        if value < 10 { return digits[value] }
        let tens = value / 10
        let ones = value % 10
        return (tens == 1 ? "" : digits[tens]) + "十" + (ones == 0 ? "" : digits[ones])
    }

    static let japanese = Self(
        code: "ja", hours: (0..<12).map { japaneseHour($0 == 0 ? 12 : $0) },
        slots: [
            .hour(title: "なんじ"),
            .words(.init(id: "minutes", title: "なんぷん",
                         choiceIDs: (1..<60).map { $0 == 30 ? "half" : "m\($0)" },
                         words: ["half": "はん"], minuteValues: ["half": 30]))
        ],
        minuteWord: { japaneseMinute($0) },
        rule: { minute in
            switch minute {
            case 0: return .init(tokens: ["@", "-"], referenceMinute: 0, region: .whole)
            case 30: return .init(tokens: ["@", "half"], referenceMinute: 0, region: .half)
            default: return .init(tokens: ["@", "m\(minute)"], referenceMinute: 0, region: .past)
            }
        },
        tileStyle: .init(wrapsCompactWords: true),
        // The lesson names 12 as the hour. The local 12-hour display uses 午後0 instead.
        omitsUnusedSlots: true, promptNotation: .twentyFour
    )

    static func japaneseHour(_ hour: Int) -> String {
        let readings = ["れい", "いち", "に", "さん", "よ", "ご", "ろく", "しち", "はち", "く"]
        return japaneseTens(hour / 10) + (hour > 0 && hour.isMultiple(of: 10) ? "" : readings[hour % 10]) + "じ"
    }

    static func japaneseMinute(_ minute: Int) -> String {
        if minute == 0 { return "れいふん" }
        let endings = ["", "いっぷん", "にふん", "さんぷん", "よんぷん", "ごふん",
                       "ろっぷん", "ななふん", "はっぷん", "きゅうふん"]
        let tens = japaneseTens(minute / 10)
        if minute.isMultiple(of: 10) { return String(tens.dropLast()) + "っぷん" }
        return tens + endings[minute % 10]
    }

    private static func japaneseTens(_ tens: Int) -> String {
        ["", "じゅう", "にじゅう", "さんじゅう", "よんじゅう", "ごじゅう"][tens]
    }

    static let korean = Self(
        code: "ko", hours: [koreanHour(12)] + (1...11).map(koreanHour),
        slots: [
            .hour(title: "몇 시"),
            .words(.init(id: "minutes", title: "몇 분",
                         choiceIDs: (1..<60).map { $0 == 30 ? "half" : "m\($0)" },
                         words: ["half": "반"], minuteValues: ["half": 30]))
        ],
        minuteWord: { "\(koreanNumber($0)) 분" },
        rule: { minute in
            switch minute {
            case 0: return .init(tokens: ["@", "-"], referenceMinute: 0, region: .whole)
            case 30: return .init(tokens: ["@", "half"], referenceMinute: 0, region: .half)
            default: return .init(tokens: ["@", "m\(minute)"], referenceMinute: 0, region: .past)
            }
        },
        omitsUnusedSlots: true,
        instructionKey: { $0.region == .half ? "dino.question.sayTime.aroundHalf" : nil },
        promptNotation: .twelve
    )

    static func koreanHour(_ hour: Int) -> String {
        "\(koreanHourCount(hour)) 시"
    }

    static func koreanHourCount(_ value: Int) -> String {
        let hours = ["", "한", "두", "세", "네", "다섯", "여섯", "일곱", "여덟", "아홉", "열", "열한", "열두"]
        return (1...12).contains(value) ? hours[value] : koreanNumber(value)
    }

    static func koreanNumber(_ value: Int) -> String {
        let digits = ["영", "일", "이", "삼", "사", "오", "육", "칠", "팔", "구"]
        if value < 10 { return digits[value] }
        guard value < 100 else { return String(value) }
        let tens = value / 10
        let ones = value % 10
        return (tens == 1 ? "" : digits[tens]) + "십" + (ones == 0 ? "" : digits[ones])
    }

    static let german = Self(
        code: "de", hours: (0..<12).map { germanNumber($0 == 0 ? 12 : $0) },
        slots: [
            .words(.init(id: "minutes", title: "Minuten", choiceIDs: ["m5", "m10", "quarter", "m20"],
                         words: ["quarter": "Viertel"], minuteValues: ["quarter": 15])),
            .words(.init(id: "direction", title: "Richtung", choiceIDs: ["before", "after"],
                         words: ["before": "vor", "after": "nach"])),
            .words(.init(id: "half", title: "Halb", choiceIDs: ["half"], words: ["half": "halb"])),
            .hour(title: "Stunde"),
            .words(.init(id: "closing", title: "Uhr", choiceIDs: ["oclock"], words: ["oclock": "Uhr"])),
            .words(.init(id: "exactMinutes", title: "Minuten", choiceIDs: ["m1", "m15", "m30", "m45", "m59"],
                         words: [:], minuteValues: ["m1": 1]))
        ],
        minuteWord: { germanNumber($0) },
        rule: { minute in
            switch minute {
            case 0:
                return .init(tokens: ["-", "-", "-", "@", "oclock", "-"],
                             referenceMinute: 0, region: .whole, scaleLabel: "Uhr")
            case 5, 10, 15, 20:
                return .init(tokens: [minute == 15 ? "quarter" : "m\(minute)", "after", "-", "@", "-", "-"],
                             referenceMinute: 0, region: .past, relation: "nach", scaleLabel: minute == 15 ? "Viertel" : nil)
            case 25:
                return .init(tokens: ["m5", "before", "half", "+", "-", "-"],
                             referenceMinute: 30, region: .beforeHalf, relation: "vor halb")
            case 30:
                return .init(tokens: ["-", "-", "half", "+", "-", "-"],
                             referenceMinute: 30, region: .half, scaleLabel: "halb")
            case 35:
                return .init(tokens: ["m5", "after", "half", "+", "-", "-"],
                             referenceMinute: 30, region: .afterHalf, relation: "nach halb")
            case 40, 45, 50, 55:
                return .init(tokens: [minute == 45 ? "quarter" : "m\(60 - minute)", "before", "-", "+", "-", "-"],
                             referenceMinute: 60, region: .to, relation: "vor", scaleLabel: minute == 45 ? "Viertel" : nil)
            default:
                return .init(tokens: ["-", "-", "-", "@", "oclock", "m\(minute)"],
                             referenceMinute: 0, region: .whole)
            }
        },
        tileStyle: .init(capitalizesFirstWord: true),
        inflectHour: { word, rule in word == "eins" && rule.tokens.contains("oclock") ? "ein" : word },
        omitsUnusedSlots: true,
        instructionKey: { rule in
            switch rule.region {
            case .whole: return "dino.question.sayTime.digitalWords"
            case .past, .to: return "dino.question.sayTime.aroundHour"
            case .beforeHalf, .half, .afterHalf: return "dino.question.sayTime.aroundHalf"
            }
        }
    )

    static func germanNumber(_ number: Int) -> String {
        let small = ["null", "eins", "zwei", "drei", "vier", "fünf", "sechs", "sieben", "acht", "neun",
                     "zehn", "elf", "zwölf", "dreizehn", "vierzehn", "fünfzehn", "sechzehn", "siebzehn", "achtzehn", "neunzehn"]
        guard number >= 20 else { return small[number] }
        let tens = ["zwanzig", "dreißig", "vierzig", "fünfzig"][number / 10 - 2]
        let ones = number % 10
        return ones == 0 ? tens : (ones == 1 ? "ein" : small[ones]) + "und" + tens
    }

    static let dutch = SpokenTimeLanguage(
        code: "nl",
        hours: ["twaalf", "een", "twee", "drie", "vier", "vijf", "zes", "zeven", "acht", "negen", "tien", "elf"],
        slots: [
            .words(.init(id: "minutes", title: "Minuten", choiceIDs: ["-", "vijf", "tien", "kwart"],
                         words: ["vijf": "vijf", "tien": "tien", "kwart": "kwart"],
                         minuteValues: ["vijf": 5, "tien": 10, "kwart": 15])),
            .words(.init(id: "direction", title: "Richting", choiceIDs: ["-", "voor", "over"],
                         words: ["voor": "voor", "over": "over"])),
            .words(.init(id: "half", title: "Half", choiceIDs: ["-", "half"],
                         words: ["half": "half"])),
            .hour(title: "Uur"),
            .words(.init(id: "closing", title: "Heel uur", choiceIDs: ["-", "uur"],
                         words: ["uur": "uur"]))
        ],
        minuteWord: { dutchMinutes[$0] },
        rule: { minute in
            switch minute {
            case 0:
                return .init(tokens: ["-", "-", "-", "@", "uur"], referenceMinute: 0, region: .whole,
                             scaleLabel: "uur", acceptsEquivalentPhrase: true)
            case 1...15:
                return .init(tokens: [dutchMinuteToken(minute), "over", "-", "@", "-"],
                             referenceMinute: 0, region: .past, relation: "over",
                             scaleLabel: minute == 15 ? "kwart" : nil, describesMinuteAsDigits: !minute.isMultiple(of: 5))
            case 16...29:
                return .init(tokens: [dutchMinuteToken(30 - minute), "voor", "half", "+", "-"],
                             referenceMinute: 30, region: .beforeHalf, relation: "voor half",
                             describesMinuteAsDigits: !minute.isMultiple(of: 5))
            case 30:
                return .init(tokens: ["-", "-", "half", "+", "-"], referenceMinute: 30, region: .half, scaleLabel: "half")
            case 31...44:
                return .init(tokens: [dutchMinuteToken(minute - 30), "over", "half", "+", "-"],
                             referenceMinute: 30, region: .afterHalf, relation: "over half",
                             describesMinuteAsDigits: !minute.isMultiple(of: 5))
            default:
                return .init(tokens: [dutchMinuteToken(60 - minute), "voor", "-", "+", "-"],
                             referenceMinute: 60, region: .to, relation: "voor",
                             scaleLabel: minute == 45 ? "kwart" : nil, describesMinuteAsDigits: !minute.isMultiple(of: 5))
            }
        },
        tileStyle: .legacy
    )

    static let english = SpokenTimeLanguage(
        code: "en",
        hours: ["twelve", "one", "two", "three", "four", "five", "six", "seven", "eight", "nine", "ten", "eleven"],
        slots: [
            .words(.init(id: "minutes", title: "Minutes",
                         choiceIDs: ["-", "five", "ten", "quarter", "twenty", "twentyFive", "half"],
                         words: ["five": "five", "ten": "ten", "quarter": "quarter", "twenty": "twenty",
                                 "twentyFive": "twenty-five", "half": "half"],
                         minuteValues: ["five": 5, "ten": 10, "quarter": 15, "twenty": 20, "twentyFive": 25, "half": 30])),
            .words(.init(id: "direction", title: "Direction", choiceIDs: ["-", "past", "to"],
                         words: ["past": "past", "to": "to"])),
            .hour(title: "Hour"),
            .words(.init(id: "closing", title: "O'clock", choiceIDs: ["-", "oclock"],
                         words: ["oclock": "o\u{2019}clock"]))
        ],
        minuteWord: { englishMinutes[$0] },
        rule: { minute in
            if minute == 0 {
                return .init(tokens: ["-", "-", "@", "oclock"], referenceMinute: 0, region: .whole,
                             scaleLabel: "o’clock", acceptsEquivalentPhrase: true)
            }
            let past = minute <= 30
            let count = past ? minute : 60 - minute
            let token = englishMinuteToken(count)
            let scaleLabel = count == 15 ? "quarter" : count == 30 ? "half" : nil
            return .init(tokens: [token, past ? "past" : "to", past ? "@" : "+", "-"],
                         referenceMinute: past ? 0 : 60, region: past ? .past : .to,
                         relation: past ? "past" : "to", scaleLabel: scaleLabel,
                         describesMinuteAsDigits: scaleLabel == nil)
        },
        tileStyle: .legacy
    )

    private static func dutchMinuteToken(_ count: Int) -> String {
        switch count {
        case 5: return "vijf"
        case 10: return "tien"
        case 15: return "kwart"
        default: return "m\(count)"
        }
    }

    private static func englishMinuteToken(_ count: Int) -> String {
        switch count {
        case 5: return "five"
        case 10: return "ten"
        case 15: return "quarter"
        case 20: return "twenty"
        case 25: return "twentyFive"
        case 30: return "half"
        default: return "m\(count)"
        }
    }

    private static let dutchMinutes = ["", "een", "twee", "drie", "vier", "vijf", "zes", "zeven", "acht", "negen", "tien",
        "elf", "twaalf", "dertien", "veertien", "vijftien", "zestien", "zeventien", "achttien", "negentien", "twintig",
        "eenentwintig", "tweeëntwintig", "drieëntwintig", "vierentwintig", "vijfentwintig",
        "zesentwintig", "zevenentwintig", "achtentwintig", "negenentwintig"]
    private static let englishMinutes = ["", "one", "two", "three", "four", "five", "six", "seven", "eight", "nine", "ten",
        "eleven", "twelve", "thirteen", "fourteen", "fifteen", "sixteen", "seventeen", "eighteen", "nineteen",
        "twenty", "twenty-one", "twenty-two", "twenty-three", "twenty-four", "twenty-five",
        "twenty-six", "twenty-seven", "twenty-eight", "twenty-nine"]
}
