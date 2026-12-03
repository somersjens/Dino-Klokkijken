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
        var thinking = 2.45
        var feedback = 2.55
        var heightFraction: CGFloat = 0.88
    }

    let language: AppLanguage
    let notation: DigitalHourNotation
    let scenes: [Scene]

    static let english: Self = {
        let quarterPastEleven = ClockTime(hour: 11, minute: 15)
        let quarterPastTwelve = ClockTime(hour: 12, minute: 15)
        let tenToTwo = ClockTime(hour: 1, minute: 50)
        let tenToThree = ClockTime(hour: 2, minute: 50)
        let quarterPastFour = ClockTime(hour: 4, minute: 15)
        let halfPastFour = ClockTime(hour: 4, minute: 30)
        let start = ClockTime(hour: 15, minute: 40)
        let end = ClockTime(hour: 17)
        return Self(language: .english, notation: .twentyFour, scenes: [
            .init(title: "How do you say this time?", question: .init(id: 0, kind: .readDigital, target: quarterPastEleven,
                                  options: [quarterPastEleven, quarterPastTwelve],
                                  activity: nil, companionClocks: [], timeFamily: .quarter),
                  wrongAnswer: .time(quarterPastTwelve), feedback: 2.85),
            .init(title: "Which part of the day?", question: .init(id: 1, kind: .dayPart, target: ClockTime(hour: 16, minute: 25),
                                  options: [], activity: nil, companionClocks: [],
                                  answerChoices: [.dayPart(.afternoon), .dayPart(.evening)],
                                  answer: .dayPart(.afternoon), timeFamily: .fiveMinutes),
                  wrongAnswer: .dayPart(.evening), heightFraction: 0.60),
            .init(title: "What time is it?", question: .init(id: 2, kind: .chooseDigital, target: tenToThree,
                                  options: [tenToTwo, tenToThree],
                                  activity: nil, companionClocks: [], timeFamily: .tenMinutes), wrongAnswer: .time(tenToTwo)),
            .init(title: "Which clock shows this time?", question: .init(id: 3, kind: .chooseAnalog, target: quarterPastFour,
                                  options: [quarterPastFour, halfPastFour],
                                  activity: nil, companionClocks: [], timeFamily: .quarter),
                  wrongAnswer: .time(halfPastFour), heightFraction: 0.82),
            .init(title: "How many minutes in between?", question: .init(id: 4, kind: .minutesBetween, target: end, options: [],
                                  activity: nil, companionClocks: [], relatedTimes: [start, end],
                                  durationMinutes: end.minutesOfDay - start.minutesOfDay,
                                  answerChoices: [.duration(80), .duration(100)],
                                  answer: .duration(end.minutesOfDay - start.minutesOfDay),
                                  timeFamily: .tenMinutes), wrongAnswer: .duration(100), thinking: 2.85, feedback: 3.75,
                  heightFraction: 0.65),
        ])
    }()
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
        switch ProcessInfo.processInfo.environment["DINO_APP_PREVIEW"] {
        case "en": return .english
        default: return nil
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
    private let tapLead = 0.13
    private let liftTime = 0.52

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

    private func liftCard(revealing next: DinoPreviewCard) async throws {
        guard let top = cards.first else { return }
        cards = [next, top]
        try await Task.sleep(for: .milliseconds(36))
        withAnimation(.timingCurve(0.33, 0.04, 0.43, 1, duration: liftTime - 0.036)) { lift = 1 }
        try await Task.sleep(for: .seconds(liftTime - 0.036))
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
                                 example: question, language: script.language.code)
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
                let scene = card.scene
                try await Task.sleep(for: .seconds(scene.thinking - tapLead))
                tapIndex = card.correctIndex
                tapTimes.append(seconds(start.duration(to: clock.now)))

                try await Task.sleep(for: .seconds(tapLead))
                feedbackTimes.append(seconds(start.duration(to: clock.now)))
                withAnimation(.easeInOut(duration: 0.30)) { card.session.submit(scene.wrongAnswer) }
                try await Task.sleep(for: .milliseconds(380))
                tapIndex = nil
                let nextIndex = index + 1
                try await Task.sleep(for: .seconds(scene.feedback - 0.38 - liftTime))
                try await liftCard(revealing: questions.indices.contains(nextIndex) ? questions[nextIndex] : resetFirstCard)
            }
            // End on the same settled, unanswered screen that opens the export.
            try await Task.sleep(for: .milliseconds(150))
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
