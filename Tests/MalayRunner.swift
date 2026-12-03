import Foundation
import CoreGraphics
import ImageIO
import Combine

#if !canImport(UIKit)
// The command-line suite exercises settings persistence on macOS. Actual
// playback remains in the iOS app and simulator tests.
@MainActor
final class DinoAnswerFeedback {
    static let shared = DinoAnswerFeedback()
    nonisolated func setSoundEnabled(_ enabled: Bool) {}
}
#endif

private var checks = 0
private func expect(_ condition: @autoclosure () -> Bool, _ message: String) {
    checks += 1
    guard condition() else { fatalError("FAILED: \(message)") }
}

@main
@MainActor
struct MalayRunner {
    static func spokenPhrase(_ code: String, hour: Int, minute: Int) -> String {
        var rng = SeededGenerator(seed: 1)
        return SpokenTimeCatalog.language(code: code).prompt(for: ClockTime(hour: hour, minute: minute), using: &rng).phrase
    }

    static func testMalayLocalization() {
        let profile = AppLanguage.malay
        let code = profile.code
        expect(AppLanguage.named("ms-MY") == profile && AppLanguage.named("ms_Latn_MY") == profile
               && AppLanguage.named("ms-Arab-MY") == nil && AppLanguage.named("id-ID") != profile
               && profile.resourceCodes == ["ms", "en"] && !profile.runsRightToLeft,
               "Malaysia resolves to the written Rumi Malay resources")
        let malay = DinoSpeechVoice(identifier: "malay", name: "Malay", language: "ms-MY", quality: 1)
        let indonesian = DinoSpeechVoice(identifier: "indonesian", name: "Indonesian", language: "id-ID", quality: 3)
        expect(DinoSpeechVoicePicker.preferredLanguageIdentifier(for: code) == "ms-MY"
               && DinoSpeechVoicePicker.bestVoice(for: code, among: [indonesian, malay]) == malay
               && DinoSpeechVoicePicker.bestVoice(for: code, among: [indonesian]) == nil,
               "Malay speech is preferred and Indonesian is not a voice fallback")

        let readings = [
            0: "pukul tujuh", 1: "pukul tujuh satu minit", 5: "pukul tujuh lima minit",
            14: "pukul tujuh empat belas minit", 15: "pukul tujuh suku", 16: "pukul tujuh enam belas minit",
            20: "pukul tujuh dua puluh minit", 25: "pukul tujuh dua puluh lima minit",
            29: "pukul tujuh dua puluh sembilan minit", 30: "pukul tujuh setengah",
            31: "pukul tujuh tiga puluh satu minit", 35: "pukul tujuh tiga puluh lima minit",
            40: "pukul tujuh empat puluh minit", 44: "pukul tujuh empat puluh empat minit",
            45: "pukul tujuh empat puluh lima minit", 46: "pukul tujuh empat puluh enam minit",
            55: "pukul tujuh lima puluh lima minit", 59: "pukul tujuh lima puluh sembilan minit"
        ]
        var rng = SeededGenerator(seed: 42)
        var phrases: Set<String> = []
        for hour in 0..<24 {
            for minute in 0..<60 {
                let time = ClockTime(hour: hour, minute: minute)
                let prompt = profile.spokenTime.prompt(for: time, using: &rng)
                let hint = SpokenClockReadingHint(minute: minute, language: code)
                let namedHour = hour.isMultiple(of: 12) ? 12 : hour % 12
                let context = "Malay clock at \(time.digitalText)"
                expect(prompt.phrase == DinoTimeWords.time(time, language: code)
                       && prompt.correct.choiceIDs.first == "h\(hour % 12)"
                       && hint.spokenHour(for: hour) == namedHour && hint.referenceMinute == 0 && hint.count == minute,
                       "\(context) uses the current hour in its words and its hint")
                if hour == 7, let reading = readings[minute] {
                    expect(prompt.phrase == reading, "\(context) matches the lesson wording")
                }
                expect(prompt.slots.count == (minute == 0 ? 1 : 2) && prompt.accepts(prompt.correct),
                       "\(context) has the right number of rows and a reachable answer")
                for (index, slot) in prompt.slots.enumerated() {
                    expect(Set(slot.choices.map(\.word)).count == slot.choices.count
                           && slot.choices.contains { $0.id == prompt.correct.choiceIDs[index] },
                           "\(context) has distinguishable choices with the correct tile")
                    for choice in slot.choices where choice.id != prompt.correct.choiceIDs[index] {
                        var ids = prompt.correct.choiceIDs
                        ids[index] = choice.id
                        expect(!prompt.accepts(.init(choiceIDs: ids)), "\(context) rejects a mismatched tile")
                    }
                }
                expect(phrases.insert(DinoTimeWords.digitalTimeInWords(time, language: code)).inserted,
                       "\(context) has distinct formal wording")
            }
        }
        expect(spokenPhrase(code, hour: 8, minute: 0) == "pukul lapan"
               && spokenPhrase(code, hour: 1, minute: 30) == "pukul satu setengah"
               && spokenPhrase(code, hour: 2, minute: 30) == "pukul dua setengah",
               "whole and half hours use Malay number words")
        for (hour, minute, words, part) in [
            (0, 0, "pukul dua belas tengah malam", "tengah malam"),
            (0, 5, "pukul dua belas lima minit tengah malam", "tengah malam"),
            (12, 0, "pukul dua belas", "tengah hari"),
            (12, 5, "pukul dua belas lima minit", "tengah hari"),
            (17, 5, "pukul tujuh belas lima minit", "petang"),
            (23, 59, "pukul dua puluh tiga lima puluh sembilan minit", "malam")
        ] {
            let time = ClockTime(hour: hour, minute: minute)
            let twelve = time.digitalReading(notation: .twelve, languageCode: code)
            let twentyFour = time.digitalReading(notation: .twentyFour, languageCode: code)
            expect(DinoTimeWords.digitalTimeInWords(time, language: code) == words
                   && DinoTimeWords.dayPartSuffix(time, language: code) == part
                   && twelve.hour == String(hour % 12 == 0 ? 12 : hour % 12)
                   && twelve.period != nil && !twelve.periodBeforeClock
                   && twentyFour.hour == String(format: "%02d", hour)
                   && twentyFour.minute == String(format: "%02d", minute) && twentyFour.period == nil,
                   "the reading, day part and displayed notation agree at \(time.digitalText)")
        }
        expect(DinoTimeWords.spokenDuration(65, language: code) == "1 jam 5 minit"
               && DinoTimeWords.zoneHours(90, language: code) == "1.5"
               && ClockTime(hour: 23, minute: 55).adding(minutes: 10) == .init(hour: 0, minute: 5)
               && ClockTime(hour: 0, minute: 5).adding(minutes: -10) == .init(hour: 23, minute: 55),
               "Malay durations and zone offsets use their own units and clock arithmetic crosses midnight")

        let schedule = profile.defaultDayPartSchedule
        let defaults = InMemoryKeyValueStore()
        let settings = DinoSettings(defaults: defaults)
        expect((0..<24).map { schedule.part(at: $0) }
               == [.night] + Array(repeating: .morning, count: 11) + Array(repeating: .afternoon, count: 2)
                  + Array(repeating: .evening, count: 5) + Array(repeating: .night, count: 5)
               && settings.dayPartSchedule(for: profile) == schedule,
               "each hour belongs to the expected local day part")
        settings.setDayPartSchedule(.standard, for: profile)
        expect(DinoSettings(defaults: defaults).dayPartSchedule(for: profile) == .standard,
               "the player's day-part schedule survives a restart")
        settings.setDayPartSchedule(schedule, for: profile)
        expect(DinoSettings(defaults: defaults).dayPartSchedule(for: .english) == .standard
               && DinoSettings(defaults: defaults).dayPartSchedule(for: profile) == schedule,
               "restoring the default follows the selected game language")

        let january = DinoTimeZoneJourney.atlasDate
        let july = january.addingTimeInterval(181 * 86_400)
        let origin = DinoTimeZoneJourney.kualaLumpur
        func offset(to id: String, on date: Date) -> Int {
            let destination = (DinoTimeZoneJourney.capitals + profile.regionalTimeZoneCapitals).first { $0.id == id }!
            return DinoTimeZoneJourney(origin: origin, destination: destination, date: date).offsetMinutes
        }
        expect(origin.utcMinutes == 480
               && offset(to: "bangkok", on: january) == -60 && offset(to: "tokyo", on: january) == 60
               && offset(to: "manila", on: january) == 0 && offset(to: "darwin", on: january) == 90
               && offset(to: "adelaide", on: january) == 150 && offset(to: "adelaide", on: july) == 90
               && DinoTimeZoneJourney.displayedDate(language: code, date: january) == "15 Januari",
               "Kuala Lumpur's zone and Malay date agree with named destinations in both seasons")
        for date in [january, july] {
            for step in [60, 30, 15, 10, 5, 1] {
                for difficulty in DinoTimeZoneDifficulty.allCases {
                    let journey = DinoTimeZoneJourney.generate(language: code, difficulty: difficulty,
                                                               minuteStep: step, date: date, using: &rng)
                    expect(journey.origin == origin && journey.date == date
                           && journey.offsetMinutes != 0 && journey.offsetMinutes.isMultiple(of: step),
                           "Kuala Lumpur has suitable journeys at every difficulty and minute step")
                }
            }
        }

        let root = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
        func localizedStrings(_ filename: String) throws -> [String: String] {
            let data = try Data(contentsOf: root.appendingPathComponent(filename))
            let catalog = try JSONSerialization.jsonObject(with: data) as! [String: Any]
            let strings = catalog["strings"] as! [String: [String: Any]]
            return strings.compactMapValues { entry in
                let languages = entry["localizations"] as? [String: [String: Any]]
                let unit = languages?[code]?["stringUnit"] as? [String: String]
                expect(unit?["state"] == "translated" && unit?["value"] != nil, "\(filename) has a Malay translation for every entry")
                return unit?["value"]
            }
        }
        let strings = try! localizedStrings("Localizable.xcstrings")
        expect(try! localizedStrings("InfoPlist.xcstrings")["CFBundleDisplayName"] == "Jam Dino",
               "iOS has a Malay app name")
        for type in DinoPracticeQuestion.allCases {
            for time in DinoPracticeTime.allCases {
                var generator = DinoPracticeGenerator(configuration: .init(time: time, order: .specific(type)),
                                                      seed: 71, language: code, dayPartSchedule: schedule)
                for index in 0..<3 {
                    let question = generator.next(index: index)
                    let prompt = DinoQuestionPrompt.make(question: question, language: code, instructionKey: question.kind.instructionKey)
                    let text = prompt.spoken { strings[$0] ?? $0 }
                    expect(!text.contains("dino.") && !text.contains("$@") && !text.contains("%@"),
                           "the Malay prompt resolves for \(type) and \(time)")
                    if let key = prompt.formatKey {
                        expect(DinoQuestionPrompt.interpolated(strings[key] ?? key, arguments: prompt.arguments) != nil,
                               "the Malay prompt retains all format arguments")
                    }
                    if type == .dayPart {
                        expect(question.expectedAnswer == .dayPart(schedule.part(at: question.target.hour)),
                               "the day-part question uses the local timetable to grade the answer")
                    }
                }
            }
        }
    }

    static func main() {
        testMalayLocalization()
        print("PASS: \(checks) Malay localization checks.")
    }
}
