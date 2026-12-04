import SwiftUI
import UIKit

private struct DinoSearchResultsPreviewKey: EnvironmentKey {
    static let defaultValue = false
}

extension EnvironmentValues {
    var dinoSearchResultsPreview: Bool {
        get { self[DinoSearchResultsPreviewKey.self] }
        set { self[DinoSearchResultsPreviewKey.self] = newValue }
    }
}

extension View {
    @ViewBuilder func appPreviewAnswerTarget(_ index: Int) -> some View {
        #if DEBUG && targetEnvironment(simulator)
        if DinoAppPreview.launchScript != nil {
            anchorPreference(key: DinoPreviewAnswerBounds.self, value: .bounds) { [index: $0] }
        } else {
            self
        }
        #else
        self
        #endif
    }
}

#if DEBUG && targetEnvironment(simulator)
private struct DinoPreviewAnswerBounds: PreferenceKey {
    static var defaultValue: [Int: Anchor<CGRect>] { [:] }

    static func reduce(value: inout [Int: Anchor<CGRect>], nextValue: () -> [Int: Anchor<CGRect>]) {
        value.merge(nextValue()) { _, latest in latest }
    }
}

struct DinoAppPreviewScript {
    struct Scene {
        let title: String
        let question: ClockQuestion
        let wrongAnswer: ClockAnswer
        var heightFraction: CGFloat = 0.88
    }

    let language: AppLanguage
    let notation: DigitalHourNotation
    let scenes: [Scene]

    static func load(locale: String, data: Data) throws -> Self {
        guard let language = AppLanguage.all.first(where: { $0.code == locale }) else {
            throw PreviewProfileError("Unknown game locale: \(locale).")
        }
        let profile = try JSONDecoder().decode(Profile.self, from: data)
        guard profile.locale == locale, profile.scenes.count == 5 else {
            throw PreviewProfileError("The profile must name the requested locale and contain five scenes.")
        }
        let scenes = try profile.scenes.enumerated().map { index, entry in
            do {
                return try entry.makeScene(index: index, language: language)
            } catch {
                throw PreviewProfileError("Scene \(index + 1): \(error.localizedDescription)")
            }
        }
        return Self(language: language, notation: profile.notation, scenes: scenes)
    }

    private struct Profile: Decodable {
        let locale: String
        let notation: DigitalHourNotation
        let scenes: [Entry]
    }

    private struct Entry: Decodable {
        let kind: ClockQuestionKind
        let title: String
        let time: String
        let endTime: String?
        let wrong: String
        let timeFamily: String

        func makeScene(index: Int, language: AppLanguage) throws -> Scene {
            guard title.count > 0, !title.contains(where: \.isNewline), title == title.trimmingCharacters(in: .whitespaces),
                  let family = DinoPracticeTime(rawValue: timeFamily) else {
                throw PreviewProfileError("Use a single-line title and a valid time family.")
            }
            let start = try clock(time)
            let end = try endTime.map(clock)
            guard (end != nil) == (kind == .minutesBetween) else {
                throw PreviewProfileError("Only minutesBetween requires an endTime.")
            }
            var question = ClockQuestion(id: index, kind: kind, target: end ?? start, options: [],
                                         activity: nil, companionClocks: [], timeFamily: family)
            let wrongAnswer: ClockAnswer
            let heightFraction: CGFloat
            switch kind {
            case .readDigital, .chooseDigital, .chooseAnalog:
                let other = try clock(wrong)
                guard kind == .chooseDigital || (start.hour % 12, start.minute) != (other.hour % 12, other.minute) else {
                    throw PreviewProfileError("The two analogue readings must be visibly different.")
                }
                question.options = [start, other].sorted { $0.minutesOfDay < $1.minutesOfDay }
                wrongAnswer = .time(other)
                heightFraction = kind == .chooseAnalog ? 0.82 : 0.88
            case .dayPart:
                let correct = DinoDayPart(hour: start.hour, schedule: language.defaultDayPartSchedule)
                guard let other = DinoDayPart(rawValue: wrong) else {
                    throw PreviewProfileError("Use night, morning, afternoon or evening for the other choice.")
                }
                question.answer = .dayPart(correct)
                question.answerChoices = DinoDayPart.allCases.filter { $0 == correct || $0 == other }.map(ClockAnswer.dayPart)
                wrongAnswer = .dayPart(other)
                heightFraction = 0.67
            case .minutesBetween:
                guard let end, end.minutesOfDay > start.minutesOfDay, let other = Int(wrong), other >= 0 else {
                    throw PreviewProfileError("Use two increasing times on one day and a nonnegative minute distractor.")
                }
                let duration = end.minutesOfDay - start.minutesOfDay
                question.relatedTimes = [start, end]
                question.durationMinutes = duration
                question.answer = .duration(duration)
                question.answerChoices = [duration, other].sorted().map(ClockAnswer.duration)
                wrongAnswer = .duration(other)
                heightFraction = 0.65
            default:
                throw PreviewProfileError("Unsupported preview question kind: \(kind.rawValue).")
            }
            guard !AnswerValidator.isCorrect(wrongAnswer, for: question) else {
                throw PreviewProfileError("The other choice must be a wrong answer.")
            }
            return Scene(title: title, question: question, wrongAnswer: wrongAnswer, heightFraction: heightFraction)
        }

        private func clock(_ value: String) throws -> ClockTime {
            let parts = value.split(separator: ":", omittingEmptySubsequences: false)
            guard parts.count == 2, parts.allSatisfy({ $0.count == 2 }),
                  let hour = Int(parts[0]), let minute = Int(parts[1]),
                  (0...23).contains(hour), (0...59).contains(minute) else {
                throw PreviewProfileError("Expected a time in HH:mm format, got \(value).")
            }
            return ClockTime(hour: hour, minute: minute)
        }
    }

    private struct PreviewProfileError: LocalizedError {
        let errorDescription: String?

        init(_ message: String) { errorDescription = message }
    }
}

private struct DinoPreviewCard: Identifiable {
    let scene: DinoAppPreviewScript.Scene
    let session: DinoSession
    let correctIndex: Int

    var id: Int { scene.question.id }
}

/// Plays fixed questions through the actual game renderer without touching player progress.
struct DinoAppPreview: View {
    static let isSearchResults = ProcessInfo.processInfo.environment["DINO_APP_PREVIEW_FORMAT"] == "search-results"
    static let launchScript: DinoAppPreviewScript? = {
        let environment = ProcessInfo.processInfo.environment
        guard let locale = environment["DINO_APP_PREVIEW"] else { return nil }
        do {
            let data = Data((environment["DINO_APP_PREVIEW_PROFILE"] ?? "").utf8)
            return try DinoAppPreviewScript.load(locale: locale, data: data)
        } catch {
            let failure = FileManager.default.temporaryDirectory.appendingPathComponent("preview-error")
            try? "Preview profile \(locale): \(error.localizedDescription)".write(to: failure, atomically: true, encoding: .utf8)
            return nil
        }
    }()

    let script: DinoAppPreviewScript
    @StateObject private var player = DinoPlayer(store: DinoProgressStore(defaults: InMemoryKeyValueStore()))
    @StateObject private var settings = DinoSettings(defaults: InMemoryKeyValueStore([
        "dino.settings.soundEffects": false, "dino.settings.haptics": false,
    ]))
    @State private var cards: [DinoPreviewCard] = []
    @State private var lift: CGFloat = 0
    @State private var tapIndex: Int?
    @State private var showsSlate = false

    private let slate = Color(dinoHex: 0xD70083)
    private let sceneDuration = Duration.seconds(5.5)
    private let thinkingTime = Duration.milliseconds(2500)
    private let tapLead = Duration.milliseconds(133)
    private let liftTime = Duration.milliseconds(533)
    private let cardPreparationTime = Duration.milliseconds(67)
    private let settledTime = Duration.milliseconds(100)
    private let timingTolerance = Duration.milliseconds(2)

    var body: some View {
        GeometryReader { geometry in
            let ready = !Self.isSearchResults || geometry.size.width > geometry.size.height
            captureView(in: geometry.size).task(id: ready) {
                if ready {
                    await play()
                } else if let windowScene = UIApplication.shared.connectedScenes.compactMap({ $0 as? UIWindowScene }).first {
                    windowScene.requestGeometryUpdate(.iOS(interfaceOrientations: .landscapeRight))
                }
            }
        }
        .environmentObject(player)
        .environmentObject(settings)
        .environment(\.locale, Locale(identifier: script.language.interfaceLocale ?? script.language.code))
        .environment(\.layoutDirection, script.language.runsRightToLeft ? .rightToLeft : .leftToRight)
        .environment(\.dinoSearchResultsPreview, Self.isSearchResults)
        .statusBarHidden()
        .persistentSystemOverlays(.hidden)
    }

    private func captureView(in size: CGSize) -> some View {
        ZStack {
            JungleBackground(quiet: true)
            ForEach(cards) { card in
                let leaving = cards.count > 1 && card.id == cards.last?.id
                let progress = leaving ? lift : 0
                DinoGameView(session: card.session, onExit: {}, onResult: { _ in }, previewTitle: card.scene.title,
                             previewWidthFraction: Self.isSearchResults ? 0.65 : 1,
                             previewHeightFraction: Self.isSearchResults ? card.scene.heightFraction : 0.90)
                    .overlayPreferenceValue(DinoPreviewAnswerBounds.self) { bounds in
                        GeometryReader { geometry in
                            if !leaving, let tapIndex, let anchor = bounds[tapIndex] {
                                let rect = geometry[anchor]
                                DinoPreviewTap()
                                    .position(x: rect.maxX - min(36, rect.width / 4),
                                              y: rect.maxY - min(30, rect.height / 4))
                            }
                        }.allowsHitTesting(false)
                    }
                    .frame(width: size.width, height: size.height)
                    .clipped()
                    .shadow(color: DinoStyle.ink.opacity(leaving ? 0.30 : 0), radius: 25, y: 12)
                    .rotationEffect(.degrees(Double(progress) * 7), anchor: .topTrailing)
                    .offset(x: size.width * 0.22 * progress, y: -size.height * 1.14 * progress)
            }
            if showsSlate {
                slate.ignoresSafeArea()
            }
        }
        .frame(width: size.width, height: size.height)
        .clipped()
    }

    private func liftCard(revealing next: DinoPreviewCard, clock: ContinuousClock,
                          settledAt: ContinuousClock.Instant) async throws {
        guard let top = cards.first else { return }
        let liftAt = settledAt - liftTime
        cards = [next, top]
        try await clock.sleep(until: liftAt, tolerance: timingTolerance)
        withAnimation(.timingCurve(0.33, 0.04, 0.43, 1, duration: seconds(liftTime))) { lift = 1 }
        try await clock.sleep(until: settledAt, tolerance: timingTolerance)
        cards = [next]
        lift = 0
    }

    private func makeCard(for scene: DinoAppPreviewScript.Scene) -> DinoPreviewCard {
        let question = scene.question
        let practice = DinoPracticeConfiguration(time: question.timeFamily)
        guard let correctIndex = question.responses.firstIndex(of: question.expectedAnswer),
              question.responses.contains(scene.wrongAnswer),
              !AnswerValidator.isCorrect(scene.wrongAnswer, for: question) else {
            preconditionFailure("Preview scene must select an available wrong answer.")
        }
        let active = DinoSession(level: practice.level, player: player, practice: practice,
                                 example: question, language: script.language.code,
                                 dayPartSchedule: script.language.defaultDayPartSchedule)
        return DinoPreviewCard(scene: scene, session: active, correctIndex: correctIndex)
    }

    private func play() async {
        LanguageManager.shared.override = script.language
        var theme = ClockTheme.standard
        theme.hourNotation = script.notation
        player.setTheme(theme)
        let clock = ContinuousClock()
        var tapTimes = [Double]()
        var feedbackTimes = [Double]()
        do {
            let directory = FileManager.default.temporaryDirectory
            let questions = script.scenes.map(makeCard(for:))
            let resetFirstCard = makeCard(for: questions[0].scene)

            // Mount every native question before the opening slate so a cold rendering
            // pass cannot consume part of a viewer's time to consider an answer.
            for question in questions {
                cards = [question]
                try await Task.sleep(for: .milliseconds(500))
            }
            cards = [questions[0]]
            try await Task.sleep(for: .milliseconds(500))
            showsSlate = true
            if ProcessInfo.processInfo.environment["DINO_APP_PREVIEW_WAIT_FOR_RECORDING"] == "1" {
                try Data().write(to: directory.appendingPathComponent("preview-ready"), options: .atomic)
                let startSignal = directory.appendingPathComponent("preview-start").path
                while !FileManager.default.fileExists(atPath: startSignal) {
                    try await Task.sleep(for: .milliseconds(80))
                }
            }
            try await Task.sleep(for: .milliseconds(750))
            let start = clock.now
            showsSlate = false

            for (index, card) in questions.enumerated() {
                // Use one clock for every question so rendering delays cannot accumulate across the clip.
                let questionStart = start + sceneDuration * index
                let feedbackAt = questionStart + thinkingTime
                let nextStart = questionStart + sceneDuration
                let settledAt = nextStart - settledTime
                try await clock.sleep(until: feedbackAt - tapLead, tolerance: timingTolerance)
                tapIndex = card.correctIndex
                tapTimes.append(seconds(start.duration(to: clock.now)))

                try await clock.sleep(until: feedbackAt, tolerance: timingTolerance)
                feedbackTimes.append(seconds(start.duration(to: clock.now)))
                withAnimation(.easeInOut(duration: 0.30)) { card.session.submit(card.scene.wrongAnswer) }
                try await clock.sleep(until: feedbackAt + .milliseconds(380), tolerance: timingTolerance)
                tapIndex = nil
                let nextIndex = index + 1
                try await clock.sleep(until: settledAt - liftTime - cardPreparationTime, tolerance: timingTolerance)
                try await liftCard(revealing: questions.indices.contains(nextIndex) ? questions[nextIndex] : resetFirstCard,
                                   clock: clock, settledAt: settledAt)
            }
            // End on the same settled, unanswered screen that opens the export.
            try await clock.sleep(until: start + sceneDuration * questions.count, tolerance: timingTolerance)
            let elapsed = seconds(start.duration(to: clock.now))
            showsSlate = true
            try DinoAnswerFeedback.previewSuccessSound.write(to: directory.appendingPathComponent("preview-success.wav"), options: .atomic)
            let cues = try JSONSerialization.data(withJSONObject: ["duration": elapsed, "tap": tapTimes, "feedback": feedbackTimes])
            try cues.write(to: directory.appendingPathComponent("preview-cues.json"), options: .atomic)
        } catch is CancellationError {
            return
        } catch {
            assertionFailure("Could not finish the App Store preview: \(error)")
        }
    }

    private func seconds(_ duration: Duration) -> Double {
        let parts = duration.components
        return Double(parts.seconds) + Double(parts.attoseconds) / 1e18
    }
}

private struct DinoPreviewTap: View {
    @State private var progress = 0.0

    var body: some View {
        Circle()
            .strokeBorder(.white.opacity(0.94), lineWidth: 3)
            .background(DinoStyle.ink.opacity(0.28), in: Circle())
            .frame(width: 38, height: 38)
            .scaleEffect(0.72 + progress * 0.64)
            .opacity(1 - progress)
            .onAppear { withAnimation(.easeOut(duration: 0.36)) { progress = 1 } }
    }
}

#endif
