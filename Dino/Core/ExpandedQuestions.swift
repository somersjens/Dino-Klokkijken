import Foundation

enum DinoDayPart: String, CaseIterable, Sendable {
    case night, morning, afternoon, evening
    init(hour: Int, schedule: DinoDayPartSchedule = .standard) {
        self = schedule.part(at: hour)
    }
    var titleKey: String { "dino.dayPart.\(rawValue)" }
    func next() -> DinoDayPart {
        switch self {
        case .night: return .morning
        case .morning: return .afternoon
        case .afternoon: return .evening
        case .evening: return .night
        }
    }
    func previous() -> DinoDayPart {
        switch self {
        case .night: return .evening
        case .morning: return .night
        case .afternoon: return .morning
        case .evening: return .afternoon
        }
    }
    var symbol: String {
        switch self {
        case .night: return "moon.stars.fill"
        case .morning: return "sunrise.fill"
        case .afternoon: return "sun.max.fill"
        case .evening: return "sunset.fill"
        }
    }
}

/// The four parts of the day, in clock order, covering every hour exactly once.
/// A part may cross midnight: night from 22:00 until 06:00 is one part.
struct DinoDayPartSchedule: Equatable, Sendable {
    var night: Int
    var morning: Int
    var afternoon: Int
    var evening: Int

    static let standard = DinoDayPartSchedule(night: 0, morning: 6, afternoon: 12, evening: 18)

    struct Segment: Equatable, Sendable {
        let part: DinoDayPart
        /// Inclusive start hour on the 00:00–24:00 line.
        let start: Int
        /// Exclusive end hour, at most 24.
        let end: Int

        func contains(_ time: ClockTime) -> Bool {
            let minute = time.minutesOfDay
            return minute >= start * 60 && minute < end * 60
        }
    }

    func start(of part: DinoDayPart) -> Int {
        switch part {
        case .night: return night
        case .morning: return morning
        case .afternoon: return afternoon
        case .evening: return evening
        }
    }

    mutating func setStart(_ part: DinoDayPart, _ hour: Int) {
        switch part {
        case .night: night = hour
        case .morning: morning = hour
        case .afternoon: afternoon = hour
        case .evening: evening = hour
        }
    }

    /// The hour this part ends. Midnight at the end of the clock is 24.
    func endClock(of part: DinoDayPart) -> Int {
        let next = start(of: part.next())
        return next == 0 ? 24 : next
    }

    func length(of part: DinoDayPart) -> Int {
        (start(of: part.next()) - start(of: part) + 24) % 24
    }

    var isValid: Bool {
        let starts = [night, morning, afternoon, evening]
        guard starts.allSatisfy({ (0..<24).contains($0) }), Set(starts).count == 4 else { return false }
        let toMorning = forward(night, morning)
        let toAfternoon = forward(night, afternoon)
        let toEvening = forward(night, evening)
        return toMorning < toAfternoon && toAfternoon < toEvening
    }

    func part(at hour: Int) -> DinoDayPart {
        let hour = ((hour % 24) + 24) % 24
        for part in DinoDayPart.allCases where forward(start(of: part), hour) < length(of: part) {
            return part
        }
        return .night
    }

    /// One boundary at a time, each set straight to its hour in `target`, as the settings menus allow.
    func edits(to target: DinoDayPartSchedule) -> [(part: DinoDayPart, hour: Int)]? {
        if self == target { return [] }
        guard isValid, target.isValid else { return nil }
        var queue: [(DinoDayPartSchedule, [(DinoDayPart, Int)])] = [(self, [])]
        var seen: Set<String> = [storageKey]
        var head = 0
        while head < queue.count {
            let (current, path) = queue[head]
            head += 1
            for part in DinoDayPart.allCases {
                let hour = target.start(of: part)
                guard current.start(of: part) != hour, current.validStarts(for: part).contains(hour) else { continue }
                var next = current
                next.setStart(part, hour)
                guard seen.insert(next.storageKey).inserted else { continue }
                let steps = path + [(part: part, hour: hour)]
                if next == target { return steps }
                queue.append((next, steps))
            }
        }
        return nil
    }

    /// Start hours that keep every part at least one hour long, in clock order.
    func validStarts(for part: DinoDayPart) -> [Int] {
        let anchor = start(of: part.previous())
        return (0..<24).filter { hour in
            var copy = self
            copy.setStart(part, hour)
            return copy.isValid
        }.sorted { forward(anchor, $0) < forward(anchor, $1) }
    }

    /// Pieces of the 00:00–24:00 line. A part that crosses midnight appears at both ends.
    func timeline() -> [Segment] {
        var segments: [Segment] = []
        var hour = 0
        while hour < 24 && segments.count < 8 {
            let part = part(at: hour)
            let next = start(of: part.next())
            let end = next == 0 || next <= hour ? 24 : next
            guard end > hour else { break }
            segments.append(Segment(part: part, start: hour, end: end))
            hour = end
        }
        return segments
    }

    var storageKey: String { "\(night),\(morning),\(afternoon),\(evening)" }

    var summary: String {
        DinoDayPart.allCases.map { part in
            "\(Self.hourText(start(of: part)))–\(Self.hourText(endClock(of: part)))"
        }.joined(separator: " · ")
    }

    func clockText(startOf part: DinoDayPart) -> String {
        String(format: "%02d:00", start(of: part))
    }

    func clockText(endOf part: DinoDayPart) -> String {
        String(format: "%02d:00", endClock(of: part))
    }

    static func hourText(_ hour: Int) -> String { String(format: "%02d", hour) }

    init(night: Int, morning: Int, afternoon: Int, evening: Int) {
        self.night = night
        self.morning = morning
        self.afternoon = afternoon
        self.evening = evening
    }

    init?(storageKey: String) {
        let parts = storageKey.split(separator: ",").compactMap { Int($0) }
        guard parts.count == 4 else { return nil }
        self.init(night: parts[0], morning: parts[1], afternoon: parts[2], evening: parts[3])
        guard isValid else { return nil }
    }

    private func forward(_ from: Int, _ to: Int) -> Int { (to - from + 24) % 24 }
}

enum ClockAnswer: Equatable, Hashable, Sendable {
    case time(ClockTime), duration(Int), truth(Bool), dayPart(DinoDayPart)
    case ordering([ClockTime]), pairs([ClockTime]), spoken(SpokenTimeAnswer)
}

enum DinoScheduleActivity: String, CaseIterable, Sendable {
    case drawing, reading, sports, music, building, puzzles
    var titleKey: String { "dino.schedule.activity.\(rawValue)" }
    var symbol: String {
        switch self {
        case .drawing: return "paintpalette.fill"
        case .reading: return "book.fill"
        case .sports: return "soccerball"
        case .music: return "music.note"
        case .building: return "building.2.fill"
        case .puzzles: return "puzzlepiece.fill"
        }
    }
}

/// A train ride: departure, two trains, and the transfer you have to count between them.
struct DinoDaySchedule: Equatable, Sendable {
    let start: ClockTime
    let firstActivity: DinoScheduleActivity
    let firstMinutes: Int
    let breakMinutes: Int
    let secondActivity: DinoScheduleActivity
    let secondMinutes: Int
    var totalMinutes: Int { firstMinutes + breakMinutes + secondMinutes }
    var firstEnd: ClockTime { start.adding(minutes: firstMinutes) }
    var secondStart: ClockTime { firstEnd.adding(minutes: breakMinutes) }
    var end: ClockTime { secondStart.adding(minutes: secondMinutes) }
    var durations: [Int] { [firstMinutes, breakMinutes, secondMinutes] }
    var hasMinuteTerms: Bool { durations.contains { !$0.isMultiple(of: 60) } }
    var writtenDuration: (hours: Int, minutes: Int) {
        (durations.reduce(0) { $0 + $1 / 60 }, durations.reduce(0) { $0 + $1 % 60 })
    }

    /// Add the units as written on each leg before carrying sixty minutes into an hour.
    func summedDurationText(language: String) -> String {
        DinoTimeWords.compactDuration(hours: writtenDuration.hours, minutes: writtenDuration.minutes,
                                      language: language, padMinutes: hasMinuteTerms)
    }

    /// Keep both replay units visible from zero whenever the worked sum uses them.
    func addedDurationText(_ appliedMinutes: Int, language: String) -> String {
        var units: [String] = []
        if totalMinutes >= 60 {
            units.append(DinoTimeWords.compactHours(appliedMinutes / 60, language: language))
        }
        if hasMinuteTerms { units.append(DinoTimeWords.compactMinutes(appliedMinutes % 60, language: language, padded: true)) }
        return "+" + units.joined(separator: " ")
    }

    /// Share the hour-boundary route used by time zones and flights.
    func walkMinutes() -> [Int] {
        DinoTimeZoneStep.steps(from: start, offsetMinutes: totalMinutes).map(\.addedMinutes)
    }
}

enum DinoExpandedQuestions {
    static func generate<R: RandomNumberGenerator>(kind: ClockQuestionKind, time: DinoPracticeTime,
                                                   index: Int, previousTarget: ClockTime?, language: String = "nl",
                                                   difficulty: DinoQuestionDifficulty = .challenge,
                                                   dayPartSchedule: DinoDayPartSchedule = .standard,
                                                   recentQuestions: [ClockQuestion] = [],
                                                   using rng: inout R) -> ClockQuestion {
        generate(kind: kind, minutes: time.minutes, minuteStep: time.minuteStep,
                 index: index, previousTarget: previousTarget, language: language, difficulty: difficulty,
                 dayPartSchedule: dayPartSchedule, recentQuestions: recentQuestions, using: &rng)
    }

    static func generate<R: RandomNumberGenerator>(kind: ClockQuestionKind, minutes: [Int], minuteStep: Int,
                                                   index: Int, previousTarget: ClockTime?, preferredTarget: ClockTime? = nil,
                                                   isDemonstration: Bool = false,
                                                   language: String = "nl",
                                                   difficulty: DinoQuestionDifficulty = .challenge,
                                                   dayPartSchedule: DinoDayPartSchedule = .standard,
                                                   recentQuestions: [ClockQuestion] = [],
                                                   using rng: inout R) -> ClockQuestion {
        let family = DinoPracticeTime.allCases.first { $0.minuteStep == minuteStep } ?? .minutes
        let step = minuteStep
        let minimumDuration = kind == .advanceAnalog ? 2 * step : max(2, step)
        let arithmeticLimit = difficulty == .introduction ? minimumDuration : difficulty == .familiar ? 90 : 240
        let sequenceLimit = difficulty == .challenge ? 90 : arithmeticLimit
        let durations = Array(stride(from: minimumDuration, through: max(minimumDuration, kind == .timeSequence ? sequenceLimit : arithmeticLimit), by: step))
        let duration = DinoQuestionTeaching.varied(durations, recent: recentQuestions.map(\.durationMinutes), using: &rng)
        let scheduleDurations: [Int]
        if kind == .daySchedule {
            let legLimit = difficulty == .introduction ? max(20, step) : difficulty == .familiar ? 90 : 150
            let legs = Array(stride(from: max(step, ((10 + step - 1) / step) * step), through: max(step, legLimit), by: step))
            let transfers = Array(stride(from: minimumDuration, through: max(minimumDuration, 30), by: step))
            scheduleDurations = [
                DinoQuestionTeaching.varied(legs, recent: recentQuestions.compactMap { $0.daySchedule?.firstMinutes }, using: &rng),
                DinoQuestionTeaching.varied(transfers, recent: recentQuestions.compactMap { $0.daySchedule?.breakMinutes }, using: &rng),
                DinoQuestionTeaching.varied(legs, recent: recentQuestions.compactMap { $0.daySchedule?.secondMinutes }, using: &rng)
            ]
        } else { scheduleDurations = [] }
        let zoneJourney = kind == .timeZone ? DinoTimeZoneJourney.generate(language: language,
            difficulty: difficulty == .introduction ? .nearby : difficulty == .familiar ? .regional : .worldwide,
            minuteStep: step, recentDestinations: recentQuestions.compactMap { $0.timeZoneJourney?.destination.id }, using: &rng) : nil
        var flightOffsets = difficulty == .familiar ? [60, -60] : [120, -120, 180, -180, 240, -240]
        // Half-hour differences are occasional, and only used when both clocks stay on the selected grid.
        if difficulty == .challenge && 30.isMultiple(of: step) { flightOffsets += [210, -210] }
        let flightOffset = kind == .flightArrival && difficulty != .introduction
            ? DinoQuestionTeaching.varied(flightOffsets, recent: recentQuestions.map(\.offsetMinutes), using: &rng) : 0
        let flightDuration = kind == .flightArrival
            ? Self.flightDurationMinutes(offsetMinutes: flightOffset, minuteStep: step,
                extraSteps: Int.random(in: 0...max(1, (difficulty == .introduction ? 60 : 180) / step), using: &rng)) : 0
        let shift: Int
        switch kind {
        case .addTime, .advanceAnalog: shift = duration
        case .subtractTime: shift = -duration
        case .timeSequence: shift = 3 * duration
        case .flightArrival: shift = flightDuration + flightOffset
        case .timeZone: shift = zoneJourney!.offsetMinutes
        default: shift = 0
        }
        let hours = [.readDigital, .spokenTime, .trueFalse, .sayTime].contains(kind) ? Array(1...12) : Array(0...23)
        let spoken = kind == .sayTime ? SpokenTimeCatalog.language(code: language) : nil
        let pool = hours.flatMap { hour in minutes.map { ClockTime(hour: hour, minute: $0) } }
            .filter { time in
                if kind == .sayTime { return spoken!.supports(minute: time.minute) }
                // The built-in timetable leaves 06:00 and 22:00–23:59 unasked, because schools disagree there.
                // A timetable chosen in Settings defines those hours, so practice includes them.
                if kind == .dayPart && !isDemonstration && dayPartSchedule == .standard {
                    return time.hour != 6 && time.hour < 22
                }
                if kind == .sortTimes { return time.minutesOfDay != 0 }
                if kind == .minutesBetween { return time.minutesOfDay >= 60 + (minutes.min() ?? 0) }
                if kind == .daySchedule {
                    return time.minutesOfDay >= 6 * 60 + scheduleDurations.reduce(0, +)
                        && time.minutesOfDay <= 22 * 60
                }
                return true
            }
        // This lesson teaches subtracting twelve from afternoon/evening hours.
        // Keep morning distractors available, but never ask a morning or noon target.
        var targets = kind == .read24Hour ? pool.filter { $0.hour > 12 } : pool
        if !isDemonstration && difficulty != .challenge {
            let noMidnight = targets.filter { (0..<1440).contains($0.minutesOfDay - shift) }
            if !noMidnight.isEmpty { targets = noMidnight }
            if difficulty == .introduction && recentQuestions.isEmpty && shift != 0 && abs(shift) < 60 {
                let sameHour = targets.filter { $0.hour == $0.adding(minutes: -shift).hour }
                if !sameHour.isEmpty { targets = sameHour }
            }
        }
        if kind == .dayPart && !recentQuestions.isEmpty {
            // A custom day part can contain just one whole hour. Exclude the
            // previous answer before balancing parts, so that part cannot force a repeat.
            let fresh = targets.filter { $0 != previousTarget }
            if !fresh.isEmpty { targets = fresh }
            let counts = Dictionary(grouping: recentQuestions) { dayPartSchedule.part(at: $0.target.hour) }.mapValues(\.count)
            let minimum = targets.map { counts[dayPartSchedule.part(at: $0.hour), default: 0] }.min()!
            targets = targets.filter { counts[dayPartSchedule.part(at: $0.hour), default: 0] == minimum }
        }
        let target = preferredTarget.flatMap {
            pool.contains($0) && (kind != .read24Hour || $0.hour > 12) ? $0 : nil
        }
            ?? DinoQuestionTeaching.target(pool: targets, time: family, difficulty: difficulty, previous: previousTarget,
                recent: recentQuestions.map(\.target), using: &rng)
        let operation: Int
        switch kind {
        case .timeSequence: operation = duration
        default: operation = shift
        }
        let other = kind == .readDigital
            ? DinoTimeReading.distractors(target: target, minuteStep: step, using: &rng)
            : DinoQuestionTeaching.distractors(pool: pool, target: target, kind: kind, difficulty: difficulty,
                                               minuteStep: step, operation: operation, using: &rng)
        let count = difficulty.optionCount
        var choices = Array(other.prefix(count - 1))
        choices.insert(target, at: Int.random(in: 0..<count, using: &rng))
        var q = ClockQuestion(id: index, kind: kind, target: target, options: choices,
                              activity: nil, companionClocks: Array(other.prefix(2)))
        q.difficulty = difficulty
        q.timeFamily = family
        switch kind {
        case .readDigital, .spokenTime, .read24Hour: break
        case .sayTime:
            q.options = []
            q.spokenPrompt = SpokenTimeCatalog.language(code: language).prompt(for: target, using: &rng)
            q.answer = .spoken(q.spokenPrompt!.correct)
        case .trueFalse:
            let recentTruths = recentQuestions.compactMap { question -> Bool? in
                if case .truth(let value) = question.expectedAnswer { return value }; return nil
            }
            let truthful = DinoQuestionTeaching.varied([true, false], recent: recentTruths, using: &rng)
            q.statement = truthful ? target : other[0]
            q.options = []; q.answerChoices = [.truth(true), .truth(false)]; q.answer = .truth(truthful)
        case .dayPart:
            q.options = []; q.answerChoices = DinoDayPart.allCases.map(ClockAnswer.dayPart)
            q.answer = .dayPart(.init(hour: target.hour, schedule: dayPartSchedule))
        case .sortTimes:
            q.options = ([target] + Array(other.prefix(3))).shuffled(using: &rng)
            q.answer = .ordering(q.options.sorted { $0.minutesOfDay < $1.minutesOfDay })
        case .timeSequence:
            q.durationMinutes = duration
            q.relatedTimes = [target.adding(minutes: -3 * duration), target.adding(minutes: -2 * duration), target.adding(minutes: -duration)]
        case .addTime, .advanceAnalog:
            q.durationMinutes = duration
            q.relatedTimes = [target.adding(minutes: -q.durationMinutes)]
            if kind == .advanceAnalog { q.options = [] }
        case .subtractTime:
            q.durationMinutes = duration; q.relatedTimes = [target.adding(minutes: duration)]
        case .flightArrival:
            // Introduce flight duration before combining it with a zone difference.
            q.offsetMinutes = flightOffset
            q.durationMinutes = flightDuration
            q.relatedTimes = [target.adding(minutes: -(q.durationMinutes + q.offsetMinutes))]
            if q.offsetMinutes != 0 {
                let forgotten = target.adding(minutes: -q.offsetMinutes)
                let reversed = target.adding(minutes: q.offsetMinutes)
                let nudged = target.adding(minutes: q.offsetMinutes > 0 ? 60 : -60)
                let slipped = [target.adding(minutes: -step), target.adding(minutes: step)]
                let distractors = DinoQuestionTeaching.spacedDistractors(
                    [forgotten, reversed, nudged] + slipped + other + pool, target: target)
                q.options = (Array(distractors.prefix(count - 1)) + [target]).shuffled(using: &rng)
            }
        case .daySchedule:
            let activities = DinoScheduleActivity.allCases.shuffled(using: &rng)
            let schedule = DinoDaySchedule(start: target.adding(minutes: -scheduleDurations.reduce(0, +)),
                firstActivity: activities[0], firstMinutes: scheduleDurations[0],
                breakMinutes: scheduleDurations[1], secondActivity: activities[1], secondMinutes: scheduleDurations[2])
            q.daySchedule = schedule
            q.durationMinutes = schedule.totalMinutes
            q.relatedTimes = [schedule.start]
            // Stopping after the first activity, skipping the transfer, or leaving before the second activity.
            let candidates = [schedule.firstEnd, target.adding(minutes: -step),
                              target.adding(minutes: -schedule.breakMinutes), target.adding(minutes: step),
                              schedule.secondStart, target.adding(minutes: -schedule.firstMinutes), schedule.start,
                              target.adding(minutes: -60), target.adding(minutes: 60)] + other
            let distractors = DinoQuestionTeaching.spacedDistractors(
                (candidates + pool).filter { minutes.contains($0.minute) }, target: target)
            q.options = (Array(distractors.prefix(count - 1)) + [target]).shuffled(using: &rng)
        case .minutesBetween:
            let maxGap = difficulty == .introduction ? minimumDuration : difficulty == .familiar ? 90 : 180
            let starts = (minimumDuration...min(maxGap, target.minutesOfDay))
                .map { target.adding(minutes: -$0) }
                .filter { minutes.contains($0.minute) }
            let elapsedOptions = starts.map { target.minutesOfDay - $0.minutesOfDay }
            let selectedGap = DinoQuestionTeaching.varied(elapsedOptions, recent: recentQuestions.map(\.durationMinutes), using: &rng)
            let start = target.adding(minutes: -selectedGap)
            let elapsed = target.minutesOfDay - start.minutesOfDay
            q.relatedTimes = [start, target]
            q.durationMinutes = elapsed
            // A missed step, a forgotten hour, or the minutes left after a missed borrow.
            let gap = max(2, minuteStep)
            let minuteGap = abs(target.minute - start.minute)
            let hourGap = abs(target.hour - start.hour) * 60
            var slips = [minuteGap, hourGap, elapsed % 60]
            if start.hour != target.hour || elapsed >= 60 {
                slips += [elapsed + 60, elapsed - 60]
            }
            let nearby = (1...6).flatMap { [elapsed + $0 * gap, elapsed - $0 * gap] }
            var seen: Set<Int> = [elapsed]
            func accept(_ values: [Int]) -> [Int] {
                values.filter { value in
                    guard value > 1, value.isMultiple(of: minuteStep),
                          seen.allSatisfy({ abs($0 - value) > 1 }) else { return false }
                    seen.insert(value)
                    return true
                }
            }
            let primary = accept([elapsed - gap, elapsed + gap, elapsed - 2 * gap, elapsed + 2 * gap])
                .sorted { abs($0 - elapsed) == abs($1 - elapsed) ? $0 < $1 : abs($0 - elapsed) < abs($1 - elapsed) }
            let tricks = accept(slips).sorted { abs($0 - elapsed) == abs($1 - elapsed) ? $0 < $1 : abs($0 - elapsed) < abs($1 - elapsed) }
            let rest = accept(nearby)
            let lead = difficulty == .challenge ? tricks : primary
            let follow = difficulty == .challenge ? primary : tricks
            var distractors: [Int] = []
            for index in 0..<max(lead.count, follow.count) {
                if index < lead.count { distractors.append(lead[index]) }
                if index < follow.count { distractors.append(follow[index]) }
            }
            distractors += rest
            q.options = []
            q.answerChoices = (Array(distractors.prefix(count - 1)) + [elapsed])
                .shuffled(using: &rng).map(ClockAnswer.duration)
            q.answer = .duration(elapsed)
        case .timeZone:
            q.timeZoneJourney = zoneJourney
            q.offsetMinutes = q.timeZoneJourney!.offsetMinutes
            q.relatedTimes = [target.adding(minutes: -q.offsetMinutes)]
            // Plausible mistakes: the given time and reversing the difference.
            q.options = Array(Set([q.relatedTimes[0], target.adding(minutes: -2 * q.offsetMinutes),
                                   target.adding(minutes: 60), target.adding(minutes: -60)])
                .subtracting([target])).sorted { $0.minutesOfDay < $1.minutesOfDay }
                .shuffled(using: &rng).prefix(count - 1).map { $0 }
            q.options.insert(target, at: Int.random(in: 0...q.options.count, using: &rng))
        default: preconditionFailure("Use the original clock generator for \(kind)")
        }
        return q
    }

    /// A zone change needs at least two extra flying hours, so two hours aloft never crosses four zones.
    static func flightDurationMinutes(offsetMinutes: Int, minuteStep: Int, extraSteps: Int) -> Int {
        let base = offsetMinutes == 0 ? 120 : ((abs(offsetMinutes) + 59) / 60 + 2) * 60
        return base + minuteStep * extraSteps
    }

    static func example(kind: ClockQuestionKind, time: DinoPracticeTime,
                        dayPartSchedule: DinoDayPartSchedule = .standard) -> ClockQuestion {
        var rng = SeededGenerator(seed: 20261012)
        return generate(kind: kind, minutes: time.minutes, minuteStep: time.minuteStep,
                        index: 0, previousTarget: nil, isDemonstration: true, difficulty: .introduction,
                        dayPartSchedule: dayPartSchedule, using: &rng)
    }
}

/// Examples follow the selected minute family, independently of the live question.
enum DinoDemonstrationExamples {
    static func time(index: Int, minutes: [Int], hours: Int = 12) -> ClockTime {
        let slots = minutes.sorted()
        precondition(!slots.isEmpty)
        let position = (index % (hours * slots.count) + 3 * slots.count) % (hours * slots.count)
        let hour = position / slots.count
        return ClockTime(hour: hours == 12 && hour == 0 ? 12 : hour, minute: slots[position % slots.count])
    }

    static func activity(index: Int) -> DinoActivity {
        // Start with the familiar three-o'clock fruit example, then cycle real activities.
        let activities: [DinoActivity] = [.fruit, .nest, .breakfast, .play, .lunch]
        return activities[index % activities.count]
    }

    static func question(kind: ClockQuestionKind, minutes: [Int], minuteStep: Int,
                         index: Int, previousTarget: ClockTime?, language: String = "nl",
                         dayPartSchedule: DinoDayPartSchedule = .standard) -> ClockQuestion {
        let sequential = [.readDigital, .spokenTime, .trueFalse, .dayPart, .read24Hour].contains(kind)
        let hours = [.readDigital, .spokenTime, .trueFalse].contains(kind) ? 12 : 24
        let sequentialTime = kind == .read24Hour
            ? ClockTime(hour: 13 + (index / minutes.count) % 11, minute: minutes.sorted()[index % minutes.count])
            : time(index: index, minutes: minutes, hours: hours)
        var rng = SeededGenerator(seed: 20261012 &+ UInt64(index))
        return DinoExpandedQuestions.generate(kind: kind, minutes: minutes, minuteStep: minuteStep,
                                              index: index, previousTarget: previousTarget,
                                              preferredTarget: sequential ? sequentialTime : nil,
                                              isDemonstration: true,
                                              language: language, difficulty: .introduction,
                                              dayPartSchedule: dayPartSchedule,
                                              using: &rng)
    }
}

/// A finite script of the same taps as the live analog controls, without a game session.
struct DinoAnalogSettingExample {
    enum Action: Equatable {
        case selectMinutes(Bool), adjust(Int), confirm
    }
    let target: ClockTime
    let minuteStep: Int
    let initialTime: ClockTime
    let actions: [Action]
    var initialHourAngle: Double { target.hourAngle + 180 }
    var initialMinuteAngle: Double { target.minuteAngle + (minuteStep < 60 ? 180 : 0) }

    init(target: ClockTime, minuteStep: Int, clockwise: Bool = true) {
        precondition(minuteStep == 60 || (minuteStep > 0 && 30.isMultiple(of: minuteStep)))
        self.target = target
        self.minuteStep = minuteStep
        initialTime = ClockTime(hour: ClockTime.shiftedHour(target.hour, by: 6),
                                minute: minuteStep < 60 ? ClockTime.shiftedMinute(target.minute, by: 30) : 0)
        var taps: [Action] = []
        if minuteStep < 60 {
            // Correct minutes first, without crossing twelve. The subsequent hour
            // taps therefore always finish at the target, including 12:xx.
            taps.append(.selectMinutes(true))
            let direction = target.minute < 30 ? -1 : 1
            taps += Array(repeating: .adjust(direction), count: 30 / minuteStep)
            taps.append(.selectMinutes(false))
        }
        taps += Array(repeating: .adjust(clockwise ? 1 : -1), count: 6)
        taps.append(.confirm)
        actions = taps
    }

    func applying(_ action: Action, to time: ClockTime, adjustingMinutes: Bool) -> ClockTime {
        Self.applying(action, to: time, adjustingMinutes: adjustingMinutes, minuteStep: minuteStep)
    }

    static func applying(_ action: Action, to time: ClockTime, adjustingMinutes: Bool, minuteStep: Int) -> ClockTime {
        guard case .adjust(let direction) = action else { return time }
        return adjustingMinutes ? time.shiftingMinutes(by: direction * minuteStep)
            : ClockTime(hour: ClockTime.shiftedHour(time.hour, by: direction), minute: time.minute)
    }

    static func continuingAngle(_ angle: Double, from previous: Double, direction: Int) -> Double {
        var delta = (angle - previous).truncatingRemainder(dividingBy: 360)
        if delta > 180 { delta -= 360 }
        if delta < -180 { delta += 360 }
        if abs(delta) == 180 { delta = Double(direction) * 180 }
        return previous + delta
    }
}

/// Turns the given clock forward by its duration, using the same hour and minute buttons as the question.
struct DinoAnalogAdvanceExample {
    let minuteStep: Int
    let durationMinutes: Int
    let start: ClockTime
    let target: ClockTime
    let actions: [DinoAnalogSettingExample.Action]

    init(question: ClockQuestion, minuteStep: Int) {
        precondition(minuteStep > 0 && 60.isMultiple(of: minuteStep))
        self.minuteStep = minuteStep
        durationMinutes = question.durationMinutes
        start = Self.face(question.relatedTimes[0])
        target = Self.face(question.target)
        let hours = durationMinutes / 60
        let extra = durationMinutes % 60
        var taps: [DinoAnalogSettingExample.Action] = Array(repeating: .adjust(1), count: hours)
        if extra > 0 {
            taps.append(.selectMinutes(true))
            taps += Array(repeating: .adjust(1), count: extra / minuteStep)
        }
        taps.append(.confirm)
        actions = taps
    }

    func applying(_ action: DinoAnalogSettingExample.Action, to time: ClockTime, adjustingMinutes: Bool) -> ClockTime {
        DinoAnalogSettingExample.applying(action, to: time, adjustingMinutes: adjustingMinutes, minuteStep: minuteStep)
    }

    static func face(_ time: ClockTime) -> ClockTime {
        ClockTime(hour: time.hour % 12 == 0 ? 12 : time.hour % 12, minute: time.minute)
    }

    /// Minutes the player moved from the given start to the clock they set, on a 12-hour face.
    /// The shorter direction is used, so going back reads as a negative deviation.
    static func enteredMinutes(from start: ClockTime, to answer: ClockTime) -> Int {
        func minutes(_ time: ClockTime) -> Int {
            let shown = face(time)
            return (shown.hour % 12) * 60 + shown.minute
        }
        var delta = minutes(answer) - minutes(start)
        if delta > 6 * 60 { delta -= 12 * 60 }
        if delta <= -6 * 60 { delta += 12 * 60 }
        return delta
    }
}

/// Subtract clock components with an explicit borrowed hour when minutes require it.
struct DinoMinuteDifference: Equatable, Sendable {
    let earlier: ClockTime
    let later: ClockTime

    init(_ first: ClockTime, _ second: ClockTime) {
        earlier = first.minutesOfDay <= second.minutesOfDay ? first : second
        later = first.minutesOfDay <= second.minutesOfDay ? second : first
    }

    var borrowsHour: Bool { later.minute < earlier.minute }
    var hours: Int { later.hour - earlier.hour - (borrowsHour ? 1 : 0) }
    var minutes: Int { later.minute + (borrowsHour ? 60 : 0) - earlier.minute }
    var totalMinutes: Int { hours * 60 + minutes }
}

/// Count forward via whole hours, or divide a shorter interval into manageable steps.
struct DinoMinuteTimeline: Equatable, Sendable {
    let times: [ClockTime]

    init(_ start: ClockTime, _ end: ClockTime) {
        let first = start.minutesOfDay, last = end.minutesOfDay
        guard last > first else { times = [start, end]; return }
        let duration = last - first
        let hours = stride(from: (first / 60 + 1) * 60, to: last, by: 60).map { $0 }
        let stops: [Int]
        if !hours.isEmpty {
            stops = hours
        } else if duration >= 45 && duration.isMultiple(of: 15) {
            // Three or four familiar quarters, including a single complete hour.
            stops = stride(from: first + 15, to: last, by: 15).map { $0 }
        } else if duration >= 2 {
            if duration.isMultiple(of: 2) {
                stops = [first + duration / 2]
            } else {
                // Prefer a five-minute landmark near the middle of an odd interval.
                let middle = first + duration / 2
                let rounded = ((middle + 2) / 5) * 5
                stops = [rounded > first && rounded < last ? rounded : middle]
            }
        } else {
            // One minute cannot be split without introducing seconds.
            stops = []
        }
        times = ([first] + stops + [last]).map { ClockTime(hour: $0 / 60, minute: $0 % 60) }
    }

    var segments: [Int] {
        zip(times, times.dropFirst()).map { $1.minutesOfDay - $0.minutesOfDay }
    }

    /// Equal minute amounts share a tint; the largest amount uses the first (blue) tint.
    var colorGroups: [Int] {
        let amounts = Array(Set(segments)).sorted(by: >)
        return segments.map { amounts.firstIndex(of: $0)! }
    }
}

/// Locale-specific units and grammar for clock lessons and elapsed time.
struct DinoTimeVocabulary: Sendable {
    let dayPartSuffixes: [DinoDayPart: String]
    let spokenHours: @Sendable (Int, String) -> String
    let spokenMinutes: @Sendable (Int, String) -> String
    let joinSpokenUnits: @Sendable (String, String) -> String
    let shortHours: @Sendable (String) -> String
    let shortMinutes: @Sendable (String) -> String
    let zoneUnit: String
    let atlasZoneUnit: String
    var shortHoursColumnWidth: Double = 22
    var withDayPart: @Sendable (String, String) -> String = { "\($0) \($1)" }
    var formalClockTime: (@Sendable (ClockTime) -> String)?
    var digitalQuestionsIncludeDayPart = false
    var decimalZoneHours = false
    var unitSpacing = " "
    var singularZoneUnit: String? = nil
    var questionMinutes: (@Sendable (Int, String) -> String)?
    var questionHours: (@Sendable (Int, String) -> String)?
    var withZoneDirection: @Sendable (String, String) -> String = { "\($0) \($1)" }
    var digitalDurationSeparator = ":"
    var midnightSuffix: String? = nil
    var noonSuffix: String? = nil

    func hourUnit(for minutes: Int) -> String {
        minutes == 60 ? singularZoneUnit ?? zoneUnit : zoneUnit
    }

    static let thai = Self(
        dayPartSuffixes: [.night: "กลางคืน", .morning: "เช้า", .afternoon: "บ่าย", .evening: "เย็น"],
        spokenHours: { "\($1) ชั่วโมง" }, spokenMinutes: { "\($1) นาที" },
        joinSpokenUnits: { "\($0) \($1)" },
        shortHours: { "\($0) ชม." }, shortMinutes: { "\($0) นาที" },
        zoneUnit: "ชม.", atlasZoneUnit: "ชม.", shortHoursColumnWidth: 42,
        withDayPart: { "\($0) (ช่วง\($1))" },
        formalClockTime: { SpokenTimeLanguage.thaiDigitalTime($0) },
        decimalZoneHours: true,
        withZoneDirection: { "\($1) \($0)" }
    )

    static let vietnamese = Self(
        dayPartSuffixes: [.night: "đêm", .morning: "sáng", .afternoon: "chiều", .evening: "tối"],
        spokenHours: { "\($1) giờ" }, spokenMinutes: { "\($1) phút" },
        joinSpokenUnits: { "\($0) \($1)" },
        shortHours: { "\($0)\u{00A0}giờ" }, shortMinutes: { "\($0)\u{00A0}ph" },
        zoneUnit: "giờ", atlasZoneUnit: "giờ", shortHoursColumnWidth: 42,
        formalClockTime: { SpokenTimeLanguage.vietnameseDigitalTime($0) },
        decimalZoneHours: true, unitSpacing: "\u{00A0}", noonSuffix: "trưa"
    )

    static let indonesian = Self(
        dayPartSuffixes: [.night: "dini hari", .morning: "pagi", .afternoon: "siang dan sore", .evening: "malam"],
        spokenHours: { "\($1) jam" }, spokenMinutes: { "\($1) menit" },
        joinSpokenUnits: { "\($0) \($1)" },
        shortHours: { "\($0) jam" }, shortMinutes: { "\($0) mnt" },
        zoneUnit: "jam", atlasZoneUnit: "jam", shortHoursColumnWidth: 42,
        formalClockTime: { SpokenTimeLanguage.indonesianDigitalTime($0) },
        decimalZoneHours: true, digitalDurationSeparator: "."
    )

    static let filipino = Self(
        dayPartSuffixes: [.night: "ng madaling-araw", .morning: "ng umaga", .afternoon: "ng hapon", .evening: "ng gabi"],
        spokenHours: { count, _ in SpokenTimeLanguage.filipinoCount(count, unit: "oras") },
        spokenMinutes: { count, _ in SpokenTimeLanguage.filipinoCount(count, unit: "minuto") },
        joinSpokenUnits: { "\($0) at \($1)" },
        shortHours: { "\($0) h" }, shortMinutes: { "\($0) min" },
        zoneUnit: "oras", atlasZoneUnit: "h",
        digitalQuestionsIncludeDayPart: true, decimalZoneHours: true,
        midnightSuffix: "ng hatinggabi", noonSuffix: "ng tanghali"
    )

    static let malay = Self(
        dayPartSuffixes: [.night: "malam", .morning: "pagi", .afternoon: "tengah hari", .evening: "petang"],
        spokenHours: { "\($1) jam" }, spokenMinutes: { "\($1) minit" },
        joinSpokenUnits: { "\($0) \($1)" },
        shortHours: { "\($0) j" }, shortMinutes: { "\($0) min" },
        zoneUnit: "jam", atlasZoneUnit: "j", shortHoursColumnWidth: 29,
        formalClockTime: { SpokenTimeLanguage.malayDigitalTime($0) },
        decimalZoneHours: true, midnightSuffix: "tengah malam"
    )

    static let turkish = Self(
        dayPartSuffixes: [.night: "gece", .morning: "sabah",
                          .afternoon: "öğleden sonra", .evening: "akşam"],
        spokenHours: { "\($1) saat" }, spokenMinutes: { "\($1) dakika" },
        joinSpokenUnits: { "\($0) \($1)" },
        shortHours: { "\($0)\u{00A0}sa" }, shortMinutes: { "\($0)\u{00A0}dk" },
        zoneUnit: "sa", atlasZoneUnit: "sa", shortHoursColumnWidth: 32,
        withDayPart: { "\($1) \($0)" },
        formalClockTime: { SpokenTimeLanguage.turkishDigitalTime($0) },
        decimalZoneHours: true, unitSpacing: "\u{00A0}"
    )

    static let english = Self(
        dayPartSuffixes: [.night: "at night", .morning: "in the morning",
                          .afternoon: "in the afternoon", .evening: "in the evening"],
        spokenHours: { "\($1) \($0 == 1 ? "hour" : "hours")" },
        spokenMinutes: { "\($1) \($0 == 1 ? "minute" : "minutes")" },
        joinSpokenUnits: { "\($0) and \($1)" },
        shortHours: { "\($0)h" }, shortMinutes: { "\($0) min" }, zoneUnit: "h", atlasZoneUnit: "h"
    )
    static let dutch = Self(
        dayPartSuffixes: [.night: "’s nachts", .morning: "’s ochtends",
                          .afternoon: "’s middags", .evening: "’s avonds"],
        spokenHours: { _, number in "\(number) uur" },
        spokenMinutes: { "\($1) \($0 == 1 ? "minuut" : "minuten")" },
        joinSpokenUnits: { "\($0) en \($1)" },
        shortHours: { "\($0) uur" }, shortMinutes: { "\($0) min" }, zoneUnit: "uur", atlasZoneUnit: "u", shortHoursColumnWidth: 44
    )
    static let german = Self(
        dayPartSuffixes: [.night: "nachts", .morning: "morgens", .afternoon: "nachmittags", .evening: "abends"],
        spokenHours: { $0 == 1 ? "eine Stunde" : "\($1) Stunden" },
        spokenMinutes: { $0 == 1 ? "eine Minute" : "\($1) Minuten" },
        joinSpokenUnits: { "\($0) und \($1)" }, shortHours: { "\($0) h" }, shortMinutes: { "\($0) min" },
        zoneUnit: "h", atlasZoneUnit: "h", shortHoursColumnWidth: 35,
        formalClockTime: { time in
            let hour = time.hour == 1 ? "ein" : SpokenTimeLanguage.germanNumber(time.hour)
            return time.minute == 0 ? "\(hour) Uhr" : "\(hour) Uhr \(SpokenTimeLanguage.germanNumber(time.minute))"
        }
    )
    static let romanian = Self(
        dayPartSuffixes: [.night: "noaptea", .morning: "dimineața",
                          .afternoon: "după-amiaza", .evening: "seara"],
        spokenHours: { count, number in
            SpokenTimeLanguage.romanianQuantity(count, number: number, singular: "o oră", plural: "ore")
        },
        spokenMinutes: { count, number in
            SpokenTimeLanguage.romanianQuantity(count, number: number, singular: "un minut", plural: "minute")
        },
        joinSpokenUnits: { "\($0) și \($1)" },
        shortHours: { "\($0)\u{00A0}h" }, shortMinutes: { "\($0)\u{00A0}min" },
        zoneUnit: "h", atlasZoneUnit: "h", shortHoursColumnWidth: 32,
        formalClockTime: { SpokenTimeLanguage.romanianDigitalTime($0) },
        decimalZoneHours: true, unitSpacing: "\u{00A0}"
    )
    static let italian = Self(
        dayPartSuffixes: [.night: "di notte", .morning: "del mattino",
                          .afternoon: "del pomeriggio", .evening: "di sera"],
        spokenHours: { count, number in count == 1 ? "un’ora" : "\(number) ore" },
        spokenMinutes: { count, number in count == 1 ? "un minuto" : "\(number) minuti" },
        joinSpokenUnits: { "\($0) e \($1)" },
        shortHours: { "\($0)\u{00A0}h" }, shortMinutes: { "\($0)\u{00A0}min" },
        zoneUnit: "h", atlasZoneUnit: "h", shortHoursColumnWidth: 32,
        formalClockTime: { SpokenTimeLanguage.italianDigitalTime($0) },
        decimalZoneHours: true, unitSpacing: "\u{00A0}"
    )
    static let spanish = Self(
        dayPartSuffixes: [.night: "de la madrugada", .morning: "de la mañana",
                          .afternoon: "de la tarde", .evening: "de la noche"],
        spokenHours: { $0 == 1 ? "una hora" : "\($1) horas" },
        spokenMinutes: { $0 == 1 ? "un minuto" : "\($1) minutos" },
        joinSpokenUnits: { "\($0) y \($1)" },
        shortHours: { "\($0)\u{00A0}h" }, shortMinutes: { "\($0)\u{00A0}min" },
        zoneUnit: "h", atlasZoneUnit: "h", shortHoursColumnWidth: 32,
        withDayPart: { time, part in
            let suffix = part == "de la tarde" && time.hasPrefix("las doce ") ? "del mediodía" : part
            return "\(time) \(suffix)"
        },
        formalClockTime: { SpokenTimeLanguage.spanishDigitalTime($0) },
        decimalZoneHours: true, unitSpacing: "\u{00A0}"
    )
    static let mexicanSpanish: Self = {
        var vocabulary = spanish
        vocabulary.formalClockTime = { SpokenTimeLanguage.mexicanDigitalTime($0) }
        return vocabulary
    }()
    static let europeanPortuguese = Self(
        dayPartSuffixes: [.night: "da madrugada", .morning: "da manhã", .afternoon: "da tarde", .evening: "da noite"],
        spokenHours: { count, number in count == 1 ? "uma hora" : "\(number) horas" },
        spokenMinutes: { count, number in count == 1 ? "um minuto" : "\(number) minutos" },
        joinSpokenUnits: { "\($0) e \($1)" },
        shortHours: { "\($0)\u{00A0}h" }, shortMinutes: { "\($0)\u{00A0}min" },
        zoneUnit: "h", atlasZoneUnit: "h", shortHoursColumnWidth: 32,
        formalClockTime: { SpokenTimeLanguage.portugueseDigitalTime($0) },
        decimalZoneHours: true, unitSpacing: "\u{00A0}"
    )
    static let brazilianPortuguese: Self = {
        var vocabulary = europeanPortuguese
        vocabulary.formalClockTime = { SpokenTimeLanguage.portugueseDigitalTime($0, brazilian: true) }
        return vocabulary
    }()
    static let ukrainian = Self(
        dayPartSuffixes: [.night: "ніч", .morning: "ранок", .afternoon: "день", .evening: "вечір"],
        spokenHours: { SpokenTimeLanguage.ukrainianHours($0, number: $1) },
        spokenMinutes: { SpokenTimeLanguage.ukrainianMinutes($0, number: $1) },
        joinSpokenUnits: { "\($0) \($1)" },
        shortHours: { "\($0)\u{00A0}год" }, shortMinutes: { "\($0)\u{00A0}хв" },
        zoneUnit: "год", atlasZoneUnit: "год", shortHoursColumnWidth: 42,
        withDayPart: { "\($0) (\($1))" },
        formalClockTime: { SpokenTimeLanguage.ukrainianDigitalTime($0) },
        decimalZoneHours: true, unitSpacing: "\u{00A0}",
        questionMinutes: { SpokenTimeLanguage.ukrainianMinutes($0, number: $1, accusative: true) },
        questionHours: { SpokenTimeLanguage.ukrainianHours($0, number: $1, accusative: true) }
    )
    static let kannada = Self(
        dayPartSuffixes: [.night: "ರಾತ್ರಿ", .morning: "ಬೆಳಗ್ಗೆ", .afternoon: "ಮಧ್ಯಾಹ್ನ", .evening: "ಸಂಜೆ"],
        spokenHours: { "\($1) ಗಂಟೆ" }, spokenMinutes: { "\($1) ನಿಮಿಷ" },
        joinSpokenUnits: { "\($0) \($1)" },
        shortHours: { "\($0)\u{00A0}ಗಂ." }, shortMinutes: { "\($0)\u{00A0}ನಿ." },
        zoneUnit: "ಗಂ.", atlasZoneUnit: "ಗಂ.", shortHoursColumnWidth: 42,
        withDayPart: { "\($1) \($0)" },
        formalClockTime: { SpokenTimeLanguage.kannadaDigitalTime($0) },
        decimalZoneHours: true, unitSpacing: "\u{00A0}"
    )
    static let bangla = Self(
        dayPartSuffixes: [.night: "রাত ও ভোর", .morning: "সকাল", .afternoon: "দুপুর ও বিকেল", .evening: "সন্ধ্যা ও রাত"],
        spokenHours: { "\($1) ঘণ্টা" }, spokenMinutes: { "\($1) মিনিট" },
        joinSpokenUnits: { "\($0) \($1)" },
        shortHours: { "\($0) ঘ." }, shortMinutes: { "\($0) মি." },
        zoneUnit: "ঘণ্টা", atlasZoneUnit: "ঘ.", shortHoursColumnWidth: 42,
        withDayPart: { "\($0) (\($1))" },
        formalClockTime: { SpokenTimeLanguage.banglaDigitalTime($0) },
        decimalZoneHours: true
    )
    static let odia = Self(
        dayPartSuffixes: [.night: "ରାତି", .morning: "ସକାଳ", .afternoon: "ଅପରାହ୍ଣ", .evening: "ସନ୍ଧ୍ୟା"],
        spokenHours: { "\($1) ଘଣ୍ଟା" }, spokenMinutes: { "\($1) ମିନିଟ୍" },
        joinSpokenUnits: { "\($0) \($1)" },
        shortHours: { "\($0) ଘ." }, shortMinutes: { "\($0) ମି." },
        zoneUnit: "ଘଣ୍ଟା", atlasZoneUnit: "ଘ.", shortHoursColumnWidth: 42,
        withDayPart: { "\($1) \($0)" },
        formalClockTime: { SpokenTimeLanguage.odiaDigitalTime($0) },
        decimalZoneHours: true
    )
    static let tamil = Self(
        dayPartSuffixes: [.night: "இரவு", .morning: "காலை", .afternoon: "பிற்பகல்", .evening: "மாலை"],
        spokenHours: { count, number in "\(count == 1 ? "ஒரு" : number) மணி நேரம்" },
        spokenMinutes: { count, number in "\(count == 1 ? "ஒரு" : number) நிமிடம்" },
        joinSpokenUnits: { "\($0) \($1)" },
        shortHours: { "\($0) ம." }, shortMinutes: { "\($0) நி." },
        zoneUnit: "மணி", atlasZoneUnit: "ம.", shortHoursColumnWidth: 42,
        withDayPart: { "\($1) \($0)" },
        formalClockTime: { SpokenTimeLanguage.tamilDigitalTime($0) },
        decimalZoneHours: true
    )
    static let telugu = Self(
        dayPartSuffixes: [.night: "రాత్రి", .morning: "ఉదయం",
                          .afternoon: "మధ్యాహ్నం", .evening: "సాయంత్రం"],
        spokenHours: { count, number in count == 1 ? "ఒక గంట" : "\(number) గంటలు" },
        spokenMinutes: { count, number in count == 1 ? "ఒక నిమిషం" : "\(number) నిమిషాలు" },
        joinSpokenUnits: { "\($0) \($1)" },
        shortHours: { "\($0) గం." }, shortMinutes: { "\($0) ని." },
        zoneUnit: "గంటలు", atlasZoneUnit: "గం.", shortHoursColumnWidth: 42,
        withDayPart: { "\($1) \($0)" },
        formalClockTime: { SpokenTimeLanguage.teluguDigitalTime($0) },
        decimalZoneHours: true, singularZoneUnit: "గంట"
    )
    static let malayalam = Self(
        dayPartSuffixes: [.night: "രാത്രി", .morning: "രാവിലെ", .afternoon: "ഉച്ചയ്ക്കുശേഷം", .evening: "വൈകുന്നേരം"],
        spokenHours: { "\($0 == 1 ? "ഒരു" : $1) മണിക്കൂർ" },
        spokenMinutes: { "\($0 == 1 ? "ഒരു" : $1) മിനിറ്റ്" },
        joinSpokenUnits: { "\($0) \($1)" },
        shortHours: { "\($0) മ." }, shortMinutes: { "\($0) മി." },
        zoneUnit: "മണിക്കൂർ", atlasZoneUnit: "മ.", shortHoursColumnWidth: 42,
        withDayPart: { "\($1) \($0)" },
        formalClockTime: { SpokenTimeLanguage.malayalamDigitalTime($0) },
        decimalZoneHours: true
    )
    static let gujarati = Self(
        dayPartSuffixes: [.night: "રાતે", .morning: "સવારે", .afternoon: "બપોરે", .evening: "સાંજે"],
        spokenHours: { "\($1) કલાક" }, spokenMinutes: { "\($1) મિનિટ" },
        joinSpokenUnits: { "\($0) \($1)" },
        shortHours: { "\($0)\u{00A0}ક." }, shortMinutes: { "\($0)\u{00A0}મિ." },
        zoneUnit: "કલાક", atlasZoneUnit: "ક.", shortHoursColumnWidth: 42,
        withDayPart: { "\($1) \($0)" },
        formalClockTime: { SpokenTimeLanguage.gujaratiDigitalTime($0) },
        decimalZoneHours: true
    )
    static let marathi = Self(
        dayPartSuffixes: [.night: "रात्री", .morning: "सकाळी", .afternoon: "दुपारी", .evening: "संध्याकाळी"],
        spokenHours: { "\($1) तास" },
        spokenMinutes: { count, number in "\(number) \(count == 1 ? "मिनिट" : "मिनिटे")" },
        joinSpokenUnits: { "\($0) \($1)" },
        shortHours: { "\($0)\u{00A0}ता." }, shortMinutes: { "\($0)\u{00A0}मि." },
        zoneUnit: "ता.", atlasZoneUnit: "ता.", shortHoursColumnWidth: 42,
        withDayPart: { "\($1) \($0)" },
        formalClockTime: { SpokenTimeLanguage.marathiDigitalTime($0) },
        decimalZoneHours: true, unitSpacing: "\u{00A0}"
    )
    static let punjabi = Self(
        dayPartSuffixes: [.night: "ਰਾਤ ਦੇ", .morning: "ਸਵੇਰ ਦੇ", .afternoon: "ਦੁਪਹਿਰ ਦੇ", .evening: "ਸ਼ਾਮ ਦੇ"],
        spokenHours: { count, number in "\(number) \(count == 1 ? "ਘੰਟਾ" : "ਘੰਟੇ")" },
        spokenMinutes: { _, number in "\(number) ਮਿੰਟ" },
        joinSpokenUnits: { "\($0) ਤੇ \($1)" },
        shortHours: { "\($0)\u{00A0}ਘੰ." }, shortMinutes: { "\($0)\u{00A0}ਮਿੰ." },
        zoneUnit: "ਘੰ.", atlasZoneUnit: "ਘੰ.", shortHoursColumnWidth: 42,
        withDayPart: { "\($1) \($0)" },
        formalClockTime: { SpokenTimeLanguage.punjabiDigitalTime($0) },
        decimalZoneHours: true, unitSpacing: "\u{00A0}"
    )
    static let hindi = Self(
        dayPartSuffixes: [.night: "रात", .morning: "सुबह", .afternoon: "दोपहर", .evening: "शाम"],
        spokenHours: { count, number in "\(number) \(count == 1 ? "घंटा" : "घंटे")" },
        spokenMinutes: { _, number in "\(number) मिनट" },
        joinSpokenUnits: { "\($0) और \($1)" },
        shortHours: { "\($0)\u{00A0}घं." }, shortMinutes: { "\($0)\u{00A0}मि." },
        zoneUnit: "घं.", atlasZoneUnit: "घं.", shortHoursColumnWidth: 42,
        withDayPart: { "\($1) \($0)" },
        formalClockTime: { SpokenTimeLanguage.hindiDigitalTime($0) },
        decimalZoneHours: true, unitSpacing: "\u{00A0}"
    )
    static let russian = Self(
        dayPartSuffixes: [.night: "ночи", .morning: "утра", .afternoon: "дня", .evening: "вечера"],
        spokenHours: { SpokenTimeLanguage.russianHours($0, number: $1) },
        spokenMinutes: { SpokenTimeLanguage.russianMinutes($0, number: $1) },
        joinSpokenUnits: { "\($0) \($1)" },
        shortHours: { "\($0)\u{00A0}ч" }, shortMinutes: { "\($0)\u{00A0}мин" },
        zoneUnit: "ч", atlasZoneUnit: "ч", shortHoursColumnWidth: 32,
        formalClockTime: { SpokenTimeLanguage.russianDigitalTime($0) },
        decimalZoneHours: true, unitSpacing: "\u{00A0}",
        questionMinutes: { SpokenTimeLanguage.russianMinutes($0, number: $1, accusative: true) }
    )
    static let greek = Self(
        dayPartSuffixes: [.night: "τη νύχτα", .morning: "το πρωί",
                          .afternoon: "το απόγευμα", .evening: "το βράδυ"],
        spokenHours: { count, number in count == 1 ? "μία ώρα" : "\(number) ώρες" },
        spokenMinutes: { count, number in count == 1 ? "ένα λεπτό" : "\(number) λεπτά" },
        joinSpokenUnits: { "\($0) και \($1)" },
        shortHours: { "\($0)\u{00A0}ώ." }, shortMinutes: { "\($0)\u{00A0}λεπ." },
        zoneUnit: "ώ.", atlasZoneUnit: "ώ.", shortHoursColumnWidth: 40,
        formalClockTime: { SpokenTimeLanguage.greekDigitalTime($0) },
        decimalZoneHours: true, unitSpacing: "\u{00A0}"
    )
    static let hungarian = Self(
        dayPartSuffixes: [.night: "éjjel", .morning: "reggel", .afternoon: "délután", .evening: "este"],
        spokenHours: { count, _ in "\(SpokenTimeLanguage.hungarianNumber(count, beforeUnit: true)) óra" },
        spokenMinutes: { count, _ in "\(SpokenTimeLanguage.hungarianNumber(count, beforeUnit: true)) perc" },
        joinSpokenUnits: { "\($0) \($1)" },
        shortHours: { "\($0)\u{00A0}óra" }, shortMinutes: { "\($0)\u{00A0}perc" },
        zoneUnit: "óra", atlasZoneUnit: "ó", shortHoursColumnWidth: 44,
        withDayPart: { "\($1) \($0)" },
        formalClockTime: { SpokenTimeLanguage.hungarianDigitalTime($0) },
        decimalZoneHours: true, unitSpacing: "\u{00A0}"
    )

    static let croatian = Self(
        dayPartSuffixes: [.night: "noću", .morning: "ujutro",
                          .afternoon: "poslijepodne", .evening: "navečer"],
        spokenHours: { SpokenTimeLanguage.croatianHours($0, number: $1) },
        spokenMinutes: { SpokenTimeLanguage.croatianMinutes($0, number: $1) },
        joinSpokenUnits: { "\($0) i \($1)" },
        shortHours: { "\($0)\u{00A0}h" }, shortMinutes: { "\($0)\u{00A0}min" },
        zoneUnit: "h", atlasZoneUnit: "h", shortHoursColumnWidth: 32,
        formalClockTime: { SpokenTimeLanguage.croatianDigitalTime($0) },
        decimalZoneHours: true, unitSpacing: "\u{00A0}"
    )
    static let serbian = Self(
        dayPartSuffixes: [.night: "ноћу", .morning: "ујутру", .afternoon: "поподне", .evening: "увече"],
        spokenHours: { SpokenTimeLanguage.serbianHours($0, number: $1) },
        spokenMinutes: { SpokenTimeLanguage.serbianMinutes($0, number: $1) },
        joinSpokenUnits: { "\($0) и \($1)" },
        shortHours: { "\($0)\u{00A0}h" }, shortMinutes: { "\($0)\u{00A0}min" },
        zoneUnit: "h", atlasZoneUnit: "h", shortHoursColumnWidth: 32,
        formalClockTime: { SpokenTimeLanguage.serbianDigitalTime($0) },
        decimalZoneHours: true, unitSpacing: "\u{00A0}"
    )
    static let finnish = Self(
        dayPartSuffixes: [.night: "yöllä", .morning: "aamulla", .afternoon: "iltapäivällä", .evening: "illalla"],
        spokenHours: { count, number in count == 1 ? "yksi tunti" : "\(number) tuntia" },
        spokenMinutes: { count, number in count == 1 ? "yksi minuutti" : "\(number) minuuttia" },
        joinSpokenUnits: { "\($0) ja \($1)" },
        shortHours: { "\($0)\u{00A0}h" }, shortMinutes: { "\($0)\u{00A0}min" },
        zoneUnit: "h", atlasZoneUnit: "h", shortHoursColumnWidth: 32,
        formalClockTime: { SpokenTimeLanguage.finnishDigitalTime($0) },
        decimalZoneHours: true, unitSpacing: "\u{00A0}"
    )
    static let slovenian = Self(
        dayPartSuffixes: [.night: "ponoči", .morning: "zjutraj", .afternoon: "popoldne", .evening: "zvečer"],
        spokenHours: { count, number in
            switch count % 100 {
            case 1: count == 1 ? "ena ura" : "\(number) ura"
            case 2: count == 2 ? "dve uri" : "\(number) uri"
            case 3...4: "\(number) ure"
            default: "\(number) ur"
            }
        },
        spokenMinutes: { count, number in
            switch count % 100 {
            case 1: count == 1 ? "ena minuta" : "\(number) minuta"
            case 2: count == 2 ? "dve minuti" : "\(number) minuti"
            case 3...4: "\(number) minute"
            default: "\(number) minut"
            }
        },
        joinSpokenUnits: { "\($0) in \($1)" },
        shortHours: { "\($0)\u{00A0}h" }, shortMinutes: { "\($0)\u{00A0}min" },
        zoneUnit: "h", atlasZoneUnit: "h", shortHoursColumnWidth: 32,
        formalClockTime: { SpokenTimeLanguage.slovenianDigitalTime($0) },
        decimalZoneHours: true, unitSpacing: "\u{00A0}"
    )

    static let norwegianBokmal = Self(
        dayPartSuffixes: [.night: "om natta", .morning: "om morgenen",
                          .afternoon: "om ettermiddagen", .evening: "om kvelden"],
        spokenHours: { count, number in count == 1 ? "én time" : "\(number) timer" },
        spokenMinutes: { count, number in count == 1 ? "ett minutt" : "\(number) minutter" },
        joinSpokenUnits: { "\($0) og \($1)" },
        shortHours: { "\($0)\u{00A0}t" }, shortMinutes: { "\($0)\u{00A0}min" },
        zoneUnit: "t", atlasZoneUnit: "t", shortHoursColumnWidth: 32,
        formalClockTime: { SpokenTimeLanguage.norwegianDigitalTime($0) },
        decimalZoneHours: true, unitSpacing: "\u{00A0}"
    )
    static let danish = Self(
        dayPartSuffixes: [.night: "om natten", .morning: "om morgenen",
                          .afternoon: "om eftermiddagen", .evening: "om aftenen"],
        spokenHours: { count, number in count == 1 ? "en time" : "\(number) timer" },
        spokenMinutes: { count, number in count == 1 ? "et minut" : "\(number) minutter" },
        joinSpokenUnits: { "\($0) og \($1)" },
        shortHours: { "\($0)\u{00A0}t" }, shortMinutes: { "\($0)\u{00A0}min" },
        zoneUnit: "t", atlasZoneUnit: "t", shortHoursColumnWidth: 32,
        formalClockTime: { SpokenTimeLanguage.danishDigitalTime($0) },
        decimalZoneHours: true, unitSpacing: "\u{00A0}"
    )
    static let swedish = Self(
        dayPartSuffixes: [.night: "på natten", .morning: "på morgonen",
                          .afternoon: "på eftermiddagen", .evening: "på kvällen"],
        spokenHours: { count, number in count == 1 ? "en timme" : "\(number) timmar" },
        spokenMinutes: { count, number in count == 1 ? "en minut" : "\(number) minuter" },
        joinSpokenUnits: { "\($0) och \($1)" },
        shortHours: { "\($0)\u{00A0}h" }, shortMinutes: { "\($0)\u{00A0}min" },
        zoneUnit: "h", atlasZoneUnit: "h", shortHoursColumnWidth: 32,
        formalClockTime: { SpokenTimeLanguage.swedishDigitalTime($0) },
        decimalZoneHours: true, unitSpacing: "\u{00A0}"
    )
    static let slovak = Self(
        dayPartSuffixes: [.night: "v noci", .morning: "ráno", .afternoon: "popoludní", .evening: "večer"],
        spokenHours: { SpokenTimeLanguage.slovakHours($0, number: $1) },
        spokenMinutes: { SpokenTimeLanguage.slovakMinutes($0, number: $1) },
        joinSpokenUnits: { "\($0) a \($1)" },
        shortHours: { "\($0)\u{00A0}h" }, shortMinutes: { "\($0)\u{00A0}min" },
        zoneUnit: "h", atlasZoneUnit: "h", shortHoursColumnWidth: 32,
        formalClockTime: { SpokenTimeLanguage.slovakDigitalTime($0) },
        decimalZoneHours: true, unitSpacing: "\u{00A0}"
    )
    static let czech = Self(
        dayPartSuffixes: [.night: "v noci", .morning: "ráno", .afternoon: "odpoledne", .evening: "večer"],
        spokenHours: { SpokenTimeLanguage.czechHours($0, number: $1) },
        spokenMinutes: { SpokenTimeLanguage.czechMinutes($0, number: $1) },
        joinSpokenUnits: { "\($0) a \($1)" },
        shortHours: { "\($0)\u{00A0}h" }, shortMinutes: { "\($0)\u{00A0}min" },
        zoneUnit: "h", atlasZoneUnit: "h", shortHoursColumnWidth: 32,
        formalClockTime: { SpokenTimeLanguage.czechDigitalTime($0) },
        decimalZoneHours: true, unitSpacing: "\u{00A0}"
    )
    static let polish = Self(
        dayPartSuffixes: [.night: "w nocy", .morning: "rano", .afternoon: "po południu", .evening: "wieczorem"],
        spokenHours: { SpokenTimeLanguage.polishHours($0, number: $1) },
        spokenMinutes: { SpokenTimeLanguage.polishMinutes($0, number: $1) },
        joinSpokenUnits: { "\($0) i \($1)" },
        shortHours: { "\($0)\u{00A0}godz." }, shortMinutes: { "\($0)\u{00A0}min" },
        zoneUnit: "godz.", atlasZoneUnit: "godz.", shortHoursColumnWidth: 42,
        formalClockTime: { SpokenTimeLanguage.polishDigitalTime($0) },
        decimalZoneHours: true, unitSpacing: "\u{00A0}"
    )
    static let catalan = Self(
        dayPartSuffixes: [.night: "de la matinada", .morning: "del matí",
                          .afternoon: "de la tarda", .evening: "del vespre"],
        spokenHours: { count, number in count == 1 ? "una hora" : "\(number) hores" },
        spokenMinutes: { count, number in count == 1 ? "un minut" : "\(number) minuts" },
        joinSpokenUnits: { "\($0) i \($1)" },
        shortHours: { "\($0)\u{00A0}h" }, shortMinutes: { "\($0)\u{00A0}min" },
        zoneUnit: "h", atlasZoneUnit: "h", shortHoursColumnWidth: 32,
        formalClockTime: { SpokenTimeLanguage.catalanDigitalTime($0) },
        decimalZoneHours: true, unitSpacing: "\u{00A0}"
    )
    static let french = Self(
        dayPartSuffixes: [.night: "de la nuit", .morning: "du matin",
                          .afternoon: "de l’après-midi", .evening: "du soir"],
        spokenHours: { count, number in count == 1 ? "une heure" : "\(number) heures" },
        spokenMinutes: { count, number in
            if count == 1 { return "une minute" }
            return "\(number) \(count == 0 ? "minute" : "minutes")"
        },
        joinSpokenUnits: { "\($0) et \($1)" },
        shortHours: { "\($0)\u{00A0}h" }, shortMinutes: { "\($0)\u{00A0}min" },
        zoneUnit: "h", atlasZoneUnit: "h", shortHoursColumnWidth: 32,
        formalClockTime: { SpokenTimeLanguage.frenchDigitalTime($0) },
        decimalZoneHours: true, unitSpacing: "\u{00A0}"
    )
    static let simplifiedChinese = chinese(two: "两", hours: "小时", minutes: "分钟") {
        SpokenTimeLanguage.simplifiedChineseHour($0)
    }
    static let traditionalChinese = chinese(two: "兩", hours: "小時", minutes: "分鐘") {
        SpokenTimeLanguage.traditionalChineseHour($0)
    }
    static let hebrew = Self(
        dayPartSuffixes: [.night: "בלילה", .morning: "בבוקר", .afternoon: "אחר הצהריים", .evening: "בערב"],
        spokenHours: { count, number in
            switch count {
            case 1: return "שעה אחת"
            case 2: return "שעתיים"
            default: return "\(number) שעות"
            }
        },
        spokenMinutes: { count, number in
            switch count {
            case 1, 2: return SpokenTimeLanguage.hebrewMinutes(count)
            default: return "\(number) דקות"
            }
        },
        joinSpokenUnits: { "\($0) ו\($1)" }, shortHours: { "\($0) ש׳" }, shortMinutes: { "\($0) דק׳" },
        zoneUnit: "ש׳", atlasZoneUnit: "ש׳", shortHoursColumnWidth: 34,
        formalClockTime: { time in
            let hour = SpokenTimeLanguage.hebrewNumber(time.hour)
            if time.minute == 0 { return time.hour == 0 ? "חצות" : "\(hour) בדיוק" }
            return "\(hour) ו\(SpokenTimeLanguage.hebrewMinutes(time.minute))"
        },
        decimalZoneHours: true
    )

    static let urdu = Self(
        dayPartSuffixes: [.night: "رات", .morning: "صبح", .afternoon: "دوپہر", .evening: "شام"],
        spokenHours: { count, number in count == 1 ? "ایک گھنٹہ" : "\(number) گھنٹے" },
        spokenMinutes: { count, number in count == 1 ? "ایک منٹ" : "\(number) منٹ" },
        joinSpokenUnits: { "\($0) اور \($1)" },
        shortHours: { "\($0) \($0 == "1" ? "گھنٹہ" : "گھنٹے")" }, shortMinutes: { "\($0) منٹ" },
        zoneUnit: "گھنٹے", atlasZoneUnit: "گ", shortHoursColumnWidth: 52,
        withDayPart: { time, part in "\(part) \(time)" },
        formalClockTime: { time in
            let hour = SpokenTimeLanguage.urduNumber(time.hour)
            return time.minute == 0 ? "\(hour) بجے" : "\(hour) بج کر \(SpokenTimeLanguage.urduNumber(time.minute)) منٹ"
        },
        decimalZoneHours: true,
        singularZoneUnit: "گھنٹہ"
    )

    private static func chinese(two: String, hours: String, minutes: String,
                                hourWord: @escaping @Sendable (Int) -> String) -> Self {
        Self(dayPartSuffixes: [.night: "凌晨", .morning: "上午", .afternoon: "下午", .evening: "晚上"],
             spokenHours: { count, number in (count == 2 ? two : number) + hours },
             spokenMinutes: { _, number in number + minutes },
             joinSpokenUnits: { $0 + $1 }, shortHours: { $0 + hours }, shortMinutes: { $0 + "分" },
             zoneUnit: hours, atlasZoneUnit: hours, shortHoursColumnWidth: 53,
             withDayPart: { time, part in part + time },
             formalClockTime: { time in
                 let hour = hourWord(time.hour)
                 return time.minute == 0 ? hour : hour + SpokenTimeLanguage.chineseClockMinute(time.minute)
             },
             decimalZoneHours: true, unitSpacing: "")
    }
    static let japanese = Self(
        dayPartSuffixes: [.night: "夜中", .morning: "朝", .afternoon: "昼", .evening: "夜"],
        spokenHours: { _, number in "\(number)時間" },
        spokenMinutes: { _, number in "\(number)分" },
        joinSpokenUnits: { $0 + $1 }, shortHours: { "\($0)時間" }, shortMinutes: { "\($0)分" },
        zoneUnit: "時間", atlasZoneUnit: "h", shortHoursColumnWidth: 53,
        withDayPart: { time, part in "\(part)の\(time)" },
        formalClockTime: { time in
            let hour = SpokenTimeLanguage.japaneseHour(time.hour)
            return time.minute == 0 ? hour : "\(hour) \(SpokenTimeLanguage.japaneseMinute(time.minute))"
        },
        unitSpacing: ""
    )

    static let korean = Self(
        dayPartSuffixes: [.night: "밤", .morning: "아침", .afternoon: "오후", .evening: "저녁"],
        spokenHours: { count, _ in "\(SpokenTimeLanguage.koreanHourCount(count)) 시간" },
        spokenMinutes: { count, _ in "\(SpokenTimeLanguage.koreanNumber(count)) 분" },
        joinSpokenUnits: { "\($0) \($1)" },
        shortHours: { "\($0)시간" }, shortMinutes: { "\($0)분" },
        zoneUnit: "시간", atlasZoneUnit: "시간", shortHoursColumnWidth: 48,
        withDayPart: { time, part in "\(part) \(time)" },
        formalClockTime: { time in
            let hour = SpokenTimeLanguage.koreanHour(time.hour)
            return time.minute == 0 ? hour : "\(hour) \(SpokenTimeLanguage.koreanNumber(time.minute)) 분"
        },
        decimalZoneHours: true
    )
}

enum DinoTimeWords {
    static func number(_ value: Int, language: String, minimumDigits: Int = 1) -> String {
        let profile = AppLanguage.resolved(language)
        return number(value, locale: Locale(identifier: profile.formatLocale), minimumDigits: minimumDigits)
    }

    static func number(_ value: Int, locale: Locale, minimumDigits: Int) -> String {
        value.formatted(.number.grouping(.never).precision(.integerLength(minimumDigits...)).locale(locale))
    }

    /// Also accept decimal keypad digits such as ١٢ in numeric text fields.
    static func parsedInteger(_ text: String) -> Int? {
        if let value = Int(text) { return value }
        var ascii = ""
        for character in text {
            guard character.unicodeScalars.count == 1,
                  character.unicodeScalars.first?.properties.generalCategory == .decimalNumber,
                  let digit = character.wholeNumberValue else { return nil }
            ascii += String(digit)
        }
        return Int(ascii)
    }

    static func time(_ time: ClockTime, language: String, dayPart: Bool = false,
                     schedule: DinoDayPartSchedule? = nil) -> String {
        let profile = AppLanguage.resolved(language)
        let text = profile.spokenTime.description(for: time) { number($0, language: language) }
        guard dayPart else { return text }
        return profile.timeVocabulary.withDayPart(text, dayPartSuffix(time, language: language, schedule: schedule))
    }

    static func digitalTimeInWords(_ time: ClockTime, language: String, dayPart: Bool = false,
                                   schedule: DinoDayPartSchedule? = nil) -> String {
        let vocabulary = AppLanguage.resolved(language).timeVocabulary
        return vocabulary.formalClockTime?(time) ?? Self.time(time, language: language, dayPart: dayPart, schedule: schedule)
    }

    static func dayPartSuffix(_ time: ClockTime, language: String, schedule: DinoDayPartSchedule? = nil) -> String {
        let profile = AppLanguage.resolved(language)
        let part = DinoDayPart(hour: time.hour, schedule: schedule ?? profile.defaultDayPartSchedule)
        let words = profile.timeVocabulary
        if time.hour == 0, part == .night, let midnight = words.midnightSuffix { return midnight }
        if time.hour == 12, part == .afternoon, let noon = words.noonSuffix { return noon }
        return words.dayPartSuffixes[part] ?? DinoTimeVocabulary.english.dayPartSuffixes[part]!
    }

    static func minutes(_ value: Int, language: String) -> String {
        AppLanguage.resolved(language).timeVocabulary.spokenMinutes(value, number(value, language: language))
    }

    static func duration(_ minutes: Int, language: String) -> String {
        let h = minutes / 60, m = minutes % 60
        if h == 0 { return compactMinutes(m, language: language) }
        let hours = AppLanguage.resolved(language).timeVocabulary
        let hoursText = number(h, language: language) + hours.unitSpacing + hours.hourUnit(for: h * 60)
        return m == 0 ? hoursText : hoursText + hours.unitSpacing + compactMinutes(m, language: language)
    }

    /// Elapsed hours and minutes are independent of the clock's 12/24-hour notation.
    static func digitalDuration(_ minutes: Int, language: String = "en") -> String {
        let hours = number(minutes / 60, language: language, minimumDigits: 2)
        let remainder = number(minutes % 60, language: language, minimumDigits: 2)
        let separator = AppLanguage.resolved(language).timeVocabulary.digitalDurationSeparator
        return "\(hours)\(separator)\(remainder)"
    }

    static func compactHours(_ value: Int, language: String) -> String {
        AppLanguage.resolved(language).timeVocabulary.shortHours(number(value, language: language))
    }

    static func compactMinutes(_ value: Int, language: String, padded: Bool = false) -> String {
        AppLanguage.resolved(language).timeVocabulary.shortMinutes(number(value, language: language,
                                                                           minimumDigits: padded ? 2 : 1))
    }

    /// Short units also support a written sum whose minutes have not been carried yet.
    static func compactDuration(hours: Int, minutes: Int, language: String, padMinutes: Bool = false) -> String {
        let minutesText = compactMinutes(minutes, language: language, padded: padMinutes)
        guard hours > 0 else { return minutesText }
        let hoursText = compactHours(hours, language: language)
        let spacing = AppLanguage.resolved(language).timeVocabulary.unitSpacing
        return minutes == 0 && !padMinutes ? hoursText : hoursText + spacing + minutesText
    }

    /// A clock time for a spoken title. Afternoon and night stay distinct from the morning hour.
    static func promptTime(_ time: ClockTime, language: String) -> String {
        Self.time(time, language: language, dayPart: time.hour == 0 || time.hour > 12)
    }

    static func spokenDuration(_ minutes: Int, language: String, forQuestion: Bool = false) -> String {
        let hours = abs(minutes) / 60
        let mins = abs(minutes) % 60
        let words = AppLanguage.resolved(language).timeVocabulary
        let minuteText = forQuestion ? words.questionMinutes ?? words.spokenMinutes : words.spokenMinutes
        if hours == 0 { return minuteText(mins, number(mins, language: language)) }
        let hoursText = forQuestion ? words.questionHours ?? words.spokenHours : words.spokenHours
        let hourText = hoursText(hours, number(hours, language: language))
        return mins == 0 ? hourText : words.joinSpokenUnits(hourText, minuteText(mins, number(mins, language: language)))
    }

    static func hourDifference(_ hours: Int, language: String) -> String {
        zoneDifference(hours * 60, language: language)
    }

    /// Compact hour labels preserve the half hour instead of truncating it.
    static func zoneHours(_ minutes: Int, language: String = "en") -> String {
        let hours = abs(minutes) / 60
        let digits = number(hours, language: language)
        guard !abs(minutes).isMultiple(of: 60) else { return digits }
        let profile = AppLanguage.resolved(language)
        if profile.timeVocabulary.decimalZoneHours {
            return (Double(hours) + 0.5).formatted(.number.locale(Locale(identifier: profile.formatLocale)))
        }
        return "\(hours == 0 ? "" : digits)½"
    }

    static func zoneDifference(_ minutes: Int, language: String) -> String {
        let profile = AppLanguage.resolved(language)
        let signedHours = "\(minutes >= 0 ? "+" : "−")\(zoneHours(minutes, language: language))"
        let amount = profile.runsRightToLeft ? "\u{2066}\(signedHours)\u{2069}" : signedHours
        return amount + profile.timeVocabulary.unitSpacing + profile.timeVocabulary.hourUnit(for: abs(minutes))
    }
}

/// Flight duration and the time-zone difference are combined first. That one shift is then added to the departure.
struct DinoFlightArrivalWork: Equatable {
    let departure: ClockTime
    let durationMinutes: Int
    let offsetMinutes: Int
    let arrival: ClockTime

    var combinedMinutes: Int { durationMinutes + offsetMinutes }
    /// Time after the flight duration alone, before the zone difference is included.
    var afterDuration: ClockTime { departure.adding(minutes: durationMinutes) }
    var zoneSign: String { offsetMinutes >= 0 ? "+" : "−" }

    func durationText(_ language: String) -> String {
        DinoTimeWords.duration(durationMinutes, language: language)
    }

    func zoneText(_ language: String) -> String {
        DinoTimeWords.duration(abs(offsetMinutes), language: language)
    }

    func combinedText(_ language: String) -> String {
        DinoTimeWords.duration(combinedMinutes, language: language)
    }

    func differenceLine(language: String) -> String {
        "\(durationText(language)) \(zoneSign) \(zoneText(language)) = \(combinedText(language))"
    }

    func arrivalLine(language: String) -> String {
        let shift = offsetMinutes == 0 ? durationText(language) : combinedText(language)
        return "\(departure.digitalText) + \(shift) = \(arrival.digitalText)"
    }

    /// Share the train/time-zone route: one hour at a time, with a bridge for minutes.
    func walkMinutes() -> [Int] {
        DinoTimeZoneStep.steps(from: departure, offsetMinutes: combinedMinutes).map(\.addedMinutes)
    }
}

enum DinoClockOperation: Equatable, Sendable {
    case add, subtract
    var symbol: String { self == .add ? "+" : "−" }
    func apply(_ lhs: Int, _ rhs: Int) -> Int { self == .add ? lhs + rhs : lhs - rhs }
}

/// One written sum. A follow-up starts with the previous result, the same digit beside it.
struct DinoClockSum: Equatable, Sendable {
    var terms: [Int]
    var operation: DinoClockOperation
    var result: Int
    var reusesFirstTerm: Bool

    var equation: String {
        let body = terms.map(DinoClockArithmetic.format).joined(separator: " \(operation.symbol) ")
        return "\(body) = \(DinoClockArithmetic.format(result))"
    }
}

/// The hour column or the minute column. No sum is stored when that part of the clock does not change.
struct DinoClockColumnWork: Equatable, Sendable {
    var sums: [DinoClockSum]
    var passthrough: Int?
    var result: Int { sums.last?.result ?? passthrough ?? 0 }
}

/// Splits adding or subtracting a duration into the hour sum and the minute sum.
/// A second sum appears only when the first result does not fit on a clock, and it reuses that result.
struct DinoClockArithmetic: Equatable, Sendable {
    var start: ClockTime
    var adding: Bool
    var differenceHours: Int
    var differenceMinutes: Int
    var hours: DinoClockColumnWork
    var minutes: DinoClockColumnWork

    var difference: ClockTime { ClockTime(hour: differenceHours, minute: differenceMinutes) }
    var result: ClockTime { ClockTime(hour: hours.result, minute: minutes.result) }
    var crossesMidnight: Bool { hours.sums.contains { $0.terms.contains(24) } }

    init(start: ClockTime, durationMinutes: Int, adding: Bool) {
        let duration = max(0, durationMinutes)
        self.start = start
        self.adding = adding
        differenceHours = duration / 60
        differenceMinutes = duration % 60

        let minuteOperation: DinoClockOperation = adding ? .add : .subtract
        if differenceMinutes == 0 {
            minutes = DinoClockColumnWork(sums: [], passthrough: start.minute)
        } else {
            let raw = minuteOperation.apply(start.minute, differenceMinutes)
            var sums = [DinoClockSum(terms: [start.minute, differenceMinutes], operation: minuteOperation,
                                     result: raw, reusesFirstTerm: false)]
            if adding && raw >= 60 {
                sums.append(DinoClockSum(terms: [raw, 60], operation: .subtract, result: raw - 60, reusesFirstTerm: true))
            } else if !adding && raw < 0 {
                sums.append(DinoClockSum(terms: [raw, 60], operation: .add, result: raw + 60, reusesFirstTerm: true))
            }
            minutes = DinoClockColumnWork(sums: sums, passthrough: nil)
        }

        let hourOperation: DinoClockOperation = adding ? .add : .subtract
        var adjustments: [Int] = []
        if differenceHours > 0 { adjustments.append(differenceHours) }
        // A minute carry keeps the hour column as long as the minute column, even when the hours themselves are 0.
        if minutes.sums.count == 2 {
            if adjustments.isEmpty { adjustments.append(0) }
            adjustments.append(1)
        }
        var value = start.hour
        var sums: [DinoClockSum] = []
        for adjustment in adjustments {
            let next = hourOperation.apply(value, adjustment)
            sums.append(DinoClockSum(terms: [value, adjustment], operation: hourOperation,
                                     result: next, reusesFirstTerm: !sums.isEmpty))
            value = next
        }
        if adding && value >= 24 {
            sums.append(DinoClockSum(terms: [value, 24], operation: .subtract, result: value - 24, reusesFirstTerm: !sums.isEmpty))
        } else if !adding && value < 0 {
            sums.append(DinoClockSum(terms: [value, 24], operation: .add, result: value + 24, reusesFirstTerm: !sums.isEmpty))
        }
        hours = sums.isEmpty ? DinoClockColumnWork(sums: [], passthrough: start.hour)
                             : DinoClockColumnWork(sums: sums, passthrough: nil)
    }

    static func format(_ value: Int) -> String {
        value < 0 ? "−\(abs(value))" : String(value)
    }
}

/// The written columns follow the chosen dial, while the actual result keeps its 24-hour day part.
/// Carrying/borrowing minutes and wrapping the dial are separate teaching steps.
struct DinoClockArithmeticDisplay: Equatable, Sendable {
    let startHour: Int
    let hourSubtotal: Int
    let minuteSubtotal: Int
    let hourCarry: Int
    let hourWrap: Int
    let minuteCorrection: Int
    let resultHour: Int
    let changesPeriod: Bool
    let hourEquation: String
    let minuteEquation: String

    init(work: DinoClockArithmetic, notation: DigitalHourNotation) {
        func hour(_ time: ClockTime) -> Int {
            notation == .twelve ? (time.hour + 11) % 12 + 1 : time.hour
        }
        let operation: DinoClockOperation = work.adding ? .add : .subtract
        startHour = hour(work.start)
        hourSubtotal = operation.apply(startHour, work.differenceHours)
        minuteSubtotal = operation.apply(work.start.minute, work.differenceMinutes)
        hourCarry = minuteSubtotal >= 60 ? 1 : minuteSubtotal < 0 ? -1 : 0
        resultHour = hour(work.result)
        hourWrap = resultHour - (hourSubtotal + hourCarry)
        minuteCorrection = work.result.minute - minuteSubtotal
        changesPeriod = notation == .twelve && work.start.hour / 12 != work.result.hour / 12
        hourEquation = "\(startHour) \(operation.symbol) \(work.differenceHours) = \(DinoClockArithmetic.format(hourSubtotal))"
        minuteEquation = "\(work.start.minute) \(operation.symbol) \(work.differenceMinutes) = \(DinoClockArithmetic.format(minuteSubtotal))"
    }
}
