import SwiftUI
import Combine

struct DinoRootView: View {
    @EnvironmentObject private var player: DinoPlayer
    @EnvironmentObject private var friends: FriendsManager
    @EnvironmentObject private var settings: DinoSettings
    @State private var session: DinoSession?
    @State private var result: DinoLevelResult?
    @State private var resultCelebrationStart: Date?
    @State private var showsSettings = false
    @State private var worldTransition: DinoWorldTransition?
    @State private var requestsReviewAfterWorldArrival = false
    @State private var startCard: LevelConfiguration?
    @State private var showsFriends = false
    @State private var showsPractice = false
    @State private var practiceEntry: DinoPracticeQuestion?
    @State private var mapHUDHeight: CGFloat = 103
    @State private var gameCompanionClip: DinoAnimation.Clip = .idle
    @State private var gameCompanionReactionID = 0
    @State private var hasShownMap = false

    var body: some View {
        ZStack {
            scene
                .transition(.opacity)
                .disabled(startCard != nil || showsPractice).accessibilityHidden(startCard != nil || showsPractice)
            if let startCard {
                LevelStartOverlay(level: startCard, hudHeight: mapHUDHeight, start: { start(startCard) },
                                  close: closeStartCard, openPractice: openPractice)
                    .zIndex(2)
            }
        }
        .overlayPreferenceValue(DinoCompanionPreference.self) { anchors in
            GeometryReader { geometry in
                let anchor = startCard != nil ? nil : result != nil ? anchors[.result] : anchors[.game]
                DinoCompanionLayer(destination: anchor.map { geometry[$0.bounds] },
                                   clip: companionClip, isResult: result != nil && startCard == nil,
                                   worldID: result?.level.worldID ?? session?.level.worldID ?? 1,
                                   compactPortrait: geometry.size.height < 430,
                                   constrainsJumpHeight: geometry.size.width > geometry.size.height,
                                   reactionID: gameCompanionReactionID,
                                   dimmingOpacity: anchor?.dimmingOpacity ?? 0,
                                   onCelebrationStart: { resultCelebrationStart = $0 })
            }.allowsHitTesting(false)
        }
            .sheet(isPresented: $showsFriends) {
                DinoFriendsView().environmentObject(friends).gameEnvironment()
            }
            .sheet(isPresented: $showsSettings) {
                DinoSettingsView().settingsPresentation().environmentObject(player).gameEnvironment()
                    .presentationDragIndicator(.visible)
            }
            .sheet(isPresented: $showsPractice) {
                DinoPracticeView(initialQuestion: practiceEntry).gameEnvironment()
                    .pagePresentation()
                    .presentationDetents([.large]).presentationDragIndicator(.visible)
            }
            .onReceive(Timer.publish(every: 60, on: .main, in: .common).autoconnect()) { _ in
                if friends.enabled { friends.refresh(); friends.scheduleSync() }
            }
            .onValueChange(of: player.profile.progressResetAt) { _ in showMap() }
            .onValueChange(of: result?.level.id) { id in
                if id == nil {
                    resultCelebrationStart = nil
                    DinoAnswerFeedback.shared.stopLevelOutcome()
                }
            }
#if DEBUG
            .task {
                let environment = ProcessInfo.processInfo.environment
                if environment["DINO_TEST_SUITE"] != nil,
                   let raw = environment["DINO_TEST_PRACTICE_TYPE"],
                   let type = DinoPracticeQuestion(rawValue: raw) {
                    let time = environment["DINO_TEST_PRACTICE_TIME"].flatMap(DinoPracticeTime.init(rawValue:)) ?? .minutes
                    let configuration = DinoPracticeConfiguration(time: time, order: .specific(type))
                    let seed = environment["DINO_TEST_SEED"].flatMap(UInt64.init) ?? 42
                    let language = LanguageManager.shared.effective
                    let schedule = settings.dayPartSchedule(for: language)
                    var generator = DinoPracticeGenerator(configuration: configuration, seed: seed,
                                                           language: language.code, dayPartSchedule: schedule)
                    let question = environment["DINO_TEST_PRACTICE_CHALLENGE"] == "1"
                        ? generator.next(index: 3, difficultyForKind: { _ in .challenge }) : nil
                    session = DinoSession(level: configuration.level, player: player, practice: configuration,
                                          example: question,
                                          language: language.code, dayPartSchedule: schedule)
                }
                if environment["DINO_TEST_SUITE"] != nil,
                   let raw = environment["DINO_TEST_RESULT_LEVEL"], let id = Int(raw),
                   let level = DinoLevelCatalog.level(id),
                   let rawCorrect = environment["DINO_TEST_RESULT_CORRECT"], let correct = Int(rawCorrect),
                   (0...level.questionCount).contains(correct) {
                    result = DinoLevelResult(level: level, correct: correct,
                        stars: StarCalculator.stars(correct: correct, questionCount: level.questionCount),
                        victory: level.isBoss ? BossVictory.evaluate(correct: correct,
                            normalLevelsComplete: player.profile.normalLevelsComplete(in: level.worldID)) : .none)
                }
            }
#endif
    }

    private var companionClip: DinoAnimation.Clip {
        if let result { return result.animationClip }
        return gameCompanionClip
    }

    @ViewBuilder private var scene: some View {
        Group {
            if !player.profile.onboardingComplete { OnboardingFlow() }
            else if let result {
                DinoResultView(result: result, retry: { start(result.level) }, next: {
                    if result.level.isBoss || result.hasPendingCharacterUnlock(in:player.profile) { advanceWorld(after: result.level.worldID) }
                    else if let next = DinoLevelCatalog.level(result.level.id + 1) { start(next) }
                }, map: {
                    if (result.level.isBoss && result.victory != .none) || result.hasPendingCharacterUnlock(in:player.profile) { advanceWorld(after: result.level.worldID) }
                    else { showMap() }
                }, sharedCompanion: true, celebrationStart: resultCelebrationStart)
            } else if let session {
                DinoGameView(session: session, onExit: showMap, onResult: { value in
                    withAnimation(.easeOut(duration: 0.24)) {
                        self.result = value; self.session = nil
                    }
                }, onCompanionReaction: {
                    gameCompanionClip = $0
                    gameCompanionReactionID += 1
                }).id(ObjectIdentifier(session))
            } else {
                WorldMap(openLevel: presentStartCard, openSettings: { showsSettings = true },
                         openPractice: { practiceEntry = nil; showsPractice = true },
                         openFriends: { showsFriends = true }, hudHeightChanged: { mapHUDHeight = $0 },
                         animatesOpening: !hasShownMap && worldTransition == nil,
                         openingFinished: { hasShownMap = true }, worldTransition: worldTransition,
                         requestsReviewAfterArrival: requestsReviewAfterWorldArrival,
                         allowsReviewRequest: startCard == nil && !showsSettings && !showsPractice && !showsFriends)
            }
        }
    }

    private func start(_ level: LevelConfiguration) {
        guard player.profile.isUnlocked(level.id) else { return }
        let nextSession = DinoSession(level: level, player: player, language: LanguageManager.shared.effective.code,
                                      dayPartSchedule: settings.dayPartSchedule(for: LanguageManager.shared.effective),
                                      answerFeedback: { [settings] correct in
            DinoAnswerFeedback.shared.play(correct: correct, sound: settings.soundEffectsEnabled,
                                           vibration: settings.hapticsEnabled)
        })
        withAnimation(.easeOut(duration: 0.24)) {
            startCard = nil; result = nil; worldTransition = nil
            requestsReviewAfterWorldArrival = false
            gameCompanionClip = .idle; session = nextSession
        }
    }
    private func advanceWorld(after worldID: Int) {
        let transition = DinoWorldTransition(after: worldID,
                                             terminalUnlock: player.profile.pendingCharacterUnlock?.worldID == worldID)
        if transition == nil { player.completeCharacterUnlock() }
        withAnimation(.easeOut(duration: 0.24)) {
            worldTransition = transition
            requestsReviewAfterWorldArrival = true
            hasShownMap = true
            result = nil; session = nil; startCard = nil
        }
    }
    private func presentStartCard(_ level: LevelConfiguration) {
        guard player.profile.isUnlocked(level.id) else { return }
        player.markLevelSelected()
        withAnimation(.easeOut(duration: 0.24)) { startCard = level }
    }
    private func closeStartCard() {
        withAnimation(.easeOut(duration: 0.24)) { startCard = nil }
    }
    private func openPractice(_ configuration: DinoPracticeConfiguration) {
        settings.practiceTime = configuration.time
        settings.practiceOrder = configuration.order
        if case .specific(let question) = configuration.order { practiceEntry = question }
        else { practiceEntry = nil }
        withAnimation(.easeOut(duration: 0.24)) {
            startCard = nil
            showsPractice = true
        }
    }
    private func showMap() {
        withAnimation(.easeOut(duration: 0.24)) {
            session = nil; result = nil; worldTransition = nil; startCard = nil
            requestsReviewAfterWorldArrival = false
        }
    }
}
