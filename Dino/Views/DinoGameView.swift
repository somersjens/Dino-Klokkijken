import SwiftUI
import UIKit

struct DinoGameView: View {
    @Environment(\.dinoSearchResultsPreview) private var searchResultsPreview
    @Environment(\.dinoHighContrast) private var highContrast
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @EnvironmentObject private var player: DinoPlayer
    @EnvironmentObject private var settings: DinoSettings
    @StateObject var session: DinoSession
    let onExit: () -> Void
    let onResult: (DinoLevelResult) -> Void
    var onCompanionReaction: (DinoAnimation.Clip) -> Void = { _ in }
    var previewTitle: String? = nil
    var previewWidthFraction: CGFloat = 1
    var previewHeightFraction: CGFloat = 1
    @State private var confirmExit = false
    @State private var personalizing = false
    @State private var showsDayPartSettings = false
    @State private var lessonHeadingHeight: CGFloat = 0
    @State private var answerFrame: CGRect?
    @State private var answerReminder: DinoAnswerRequirement?
    @State private var reminderAttempt = 0
    private static let modalDimmingOpacity = 0.28

    var body: some View {
        GeometryReader { g in
            // GeometryReader already excludes the container's safe areas.
            let landscape = g.size.width > g.size.height
            let sideHUD = previewTitle == nil && DinoGameLayout.usesSideHUD(in: g.size)
            let railScale = DinoGameLayout.sideHUDScale(in: g.size)
            let railSpacing: CGFloat = sideHUD ? 8 * railScale : 0
            let gameLayout = sideHUD
                ? AnyLayout(HStackLayout(spacing: railSpacing))
                : AnyLayout(VStackLayout(spacing: 0))
            let railWidth: CGFloat = sideHUD ? AdventureHeader.railWidth(showsPracticeSubtitle: session.practice != nil, scale: railScale) : 0
            let availableWidth = max(1, min(g.size.width * previewWidthFraction, g.size.width - railWidth - railSpacing - 32))
            let spacious = g.size.width >= 700 && g.size.height >= 550
            let compact = g.size.height < 500
            let stackedDayPart = session.question.kind == .dayPart && !compact && !(spacious && landscape)
            let gameFooterHeight: CGFloat = spacious ? (stackedDayPart ? 208 : 104) : stackedDayPart ? 146 : compact ? 64 : 74
            let footerHeight = previewTitle == nil ? gameFooterHeight : 0
            ZStack {
                JungleBackground(quiet: true)
                // Keep both children alive while the HUD moves between the top and left.
                // In-progress clock edits and matching gestures belong to this question.
                gameLayout {
                    if previewTitle == nil {
                        gameChrome(size: g.size, compact: sideHUD || compact, vertical: sideHUD)
                            .frame(width: sideHUD ? railWidth : g.size.width)
                    }
                    VStack(spacing: 0) {
                        GeometryReader { geometry in
                            let previewHeadingHeight: CGFloat = previewTitle == nil ? 0 : spacious ? 54 : 36
                            let panelHeight = geometry.size.height * previewHeightFraction
                            let playHeight = max(1, panelHeight - footerHeight - previewHeadingHeight)
                            let widthBudget = previewTitle == nil ? playHeight : geometry.size.height
                            let width = DinoGameLayout.contentWidth(availableWidth: availableWidth, playHeight: widthBudget, spacious: spacious)
                            let headingGap: CGFloat = spacious ? 20 : sideHUD ? 8 : 12
                            let headingSpace = previewTitle == nil ? lessonHeadingHeight + headingGap : 0
                            let kind = session.question.kind
                            let minimumLessonHeight: CGFloat = sideHUD && kind != .timeZone ? 360 : 1
                            let layout = DinoGameLayout(width: width, height: max(minimumLessonHeight, playHeight - headingSpace - 16),
                                                        kind: kind,
                                                        optionCount: max(session.question.options.count, session.question.responses.count))
                            let promptClockScale: CGFloat = searchResultsPreview && !session.hasFeedback ? 0.92 : 1
                            VStack(spacing: 0) {
                                if let previewTitle {
                                    Text(verbatim: previewTitle)
                                        .font(.system(size: spacious ? 38 : 23, weight: .heavy, design: .rounded))
                                        .lineLimit(1)
                                        .minimumScaleFactor(0.65)
                                        .frame(width: width, height: previewHeadingHeight)
                                }
                                ScrollViewReader { proxy in
                                    ScrollView {
                                        // Keep map labels and choices at their own sizes, with scrolling in very short windows.
                                        let lessonHeightLimit = landscape && !spacious && kind != .timeZone ? max(1, playHeight - 12) : nil
                                        DinoQuestionContext(maxHeight: lessonHeightLimit) {
                                            VStack(spacing: headingGap) {
                                                if previewTitle == nil {
                                                    lessonHeading(fontSize: layout.titleFont(compactViewport: compact, spaciousViewport: spacious))
                                                        .readGeometry(for: CGFloat.self) { ceil($0.size.height) } action: { lessonHeadingHeight = $0 }
                                                }
                                                QuestionRenderer(session: session, theme: player.profile.clockTheme,
                                                                 width: layout.width, clockSize: layout.clockSize * promptClockScale,
                                                                 wideLayout: layout.horizontal, compactLayout: layout.compact,
                                                                 answerClockSize: layout.answerClockSize,
                                                                 availableHeight: layout.height,
                                                                 horizontalSequence: layout.horizontalSequence,
                                                                 clockReminderAttempt: answerReminder == .connectClocks || answerReminder == .selectClocks ? reminderAttempt : 0)
                                                .environment(\.dinoSpaciousQuestion, layout.spacious)
                                            }
                                                .padding(.vertical, 8)
                                                .frame(width: width)
                                        }
                                            .id("question.top")
                                            .frame(minHeight: playHeight, alignment: .center)
                                            .frame(maxWidth: .infinity)
                                            .contentShape(Rectangle())
                                    }
                                    .centersShortContent()
                                    // SwiftUI can draw overflowing fixed-size children beyond a scroll view's bounds.
                                    // Keep every answer, outline and feedback animation above the reserved action row.
                                    .clipped()
                                    .coordinateSpace(name: "game.questionViewport")
                                    .onPreferenceChange(QuestionAnswerFrameKey.self) { answerFrame = $0 }
                                    .accessibilityIdentifier("game.questions")
                                    .onValueChange(of: session.hasFeedback) { visible in
                                        guard visible, !session.correctFeedback, let frame = answerFrame else { return }
                                        let anchor: UnitPoint?
                                        if frame.minY < 0 { anchor = .top }
                                        else if frame.maxY > playHeight { anchor = .bottom }
                                        else { anchor = nil }
                                        if let anchor {
                                            withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.3)) {
                                                proxy.scrollTo("question.answerFocus", anchor: anchor)
                                            }
                                        }
                                    }
                                    .task(id: session.missedFirstAnswer) {
                                        guard session.question.kind == .flightArrival, session.question.offsetMinutes != 0,
                                              session.missedFirstAnswer else { return }
                                        // The hint adds height after feedback. Recheck once its expansion has settled.
                                        do { try await Task.sleep(for: .milliseconds(reduceMotion ? 16 : 480)) }
                                        catch { return }
                                        guard let frame = answerFrame, frame.maxY > playHeight else { return }
                                        withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.3)) {
                                            proxy.scrollTo("question.answerFocus", anchor: .bottom)
                                        }
                                    }
                                    .onValueChange(of: session.hasFeedback) { showing in
                                        if showing && previewTitle == nil { DinoQuestionSpeech.shared.interrupt() }
                                    }
                                    .onValueChange(of: layout.horizontal) { _ in
                                        if session.question.kind == .timeZone { proxy.scrollTo("question.top", anchor: .top) }
                                    }
                                }
                                .frame(height: playHeight)
                                // Keep the question lifecycle while resizing the viewport and its footer together.
                                .id(session.question.id)
                                .transition(.identity)
                                if previewTitle == nil {
                                    let preferredActionWidth = kind.usesOptions || spacious ? layout.answerActionWidth : nil
                                    answerFooter(height: footerHeight, width: availableWidth,
                                                 answerWidth: preferredActionWidth, compact: compact,
                                                 spacious: spacious, stackedDayPart: stackedDayPart)
                                        .fixedSize(horizontal: false, vertical: true)
                                }
                            }
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                        }
                    }
                }.frame(maxWidth: .infinity, maxHeight: .infinity)
                    .animation(reduceMotion ? nil : .smooth(duration: 0.35), value: sideHUD)
                    .background(alignment: .bottom) {
                        if previewTitle == nil, session.answerCheck != nil || (session.hasFeedback && !session.shouldAutoAdvance) {
                            DinoLightMaterial()
                                .frame(height: footerHeight + g.safeAreaInsets.bottom)
                                .offset(y: g.safeAreaInsets.bottom)
                                .ignoresSafeArea(edges: .horizontal)
                        }
                    }
                    .disabled(confirmExit || session.demonstration != nil).accessibilityHidden(confirmExit || session.demonstration != nil)
                if let kind = session.demonstration {
                    let demonstrationLayout = DinoDemonstrationLayout.fitting(g.size)
                    Color.black.opacity(Self.modalDimmingOpacity).ignoresSafeArea()
                    InteractionDemonstration(kind: kind, theme: player.profile.clockTheme, minuteStep: session.minuteStep,
                                             practiceTime: session.practice?.time ?? session.question.timeFamily,
                                             worldMinutes: session.practice == nil ? session.question.timeFamily.minutes : nil,
                                             width: demonstrationLayout.width,
                                             height: demonstrationLayout.height,
                                             done: session.dismissDemonstration)
                        .transition(.scale.combined(with: .opacity))
                }
                if confirmExit {
                    Color.black.opacity(Self.modalDimmingOpacity).ignoresSafeArea()
                    ViewThatFits(in: .vertical) {
                        if spacious {
                            exitCard(compact: false, spacious: true)
                                .padding(16).fixedSize(horizontal: false, vertical: true)
                        }
                        ScrollView {
                            exitCard(compact: g.size.height < 430, spacious: spacious).padding(16)
                        }.bouncesOnlyWhenNeeded()
                    }
                    .frame(maxWidth: spacious ? 560 : 440, maxHeight: min(520, g.size.height - 16))
                        .transition(.scale(scale: 0.94).combined(with: .opacity))
                }
            }
            // Ordinary resizing follows the viewport; only a HUD layout change animates above.
            .animation(nil, value: g.size)
            .environment(\.dinoSpaciousQuestion, spacious)

        }.foregroundStyle(DinoStyle.ink)
            .task {
                if previewTitle == nil {
                    DinoAnswerFeedback.shared.prepare(sound: settings.soundEffectsEnabled, vibration: settings.hapticsEnabled)
                }
            }
            .transformPreference(DinoCompanionPreference.self) { anchors in
                if session.demonstration != nil { anchors = [:] }
                else { anchors[.game]?.dimmingOpacity = confirmExit ? Self.modalDimmingOpacity : 0 }
            }
            .task(id: session.shouldAutoAdvance && session.demonstration == nil && !confirmExit && !personalizing) {
                guard session.shouldAutoAdvance && session.demonstration == nil && !confirmExit && !personalizing else { return }
                do { try await Task.sleep(for: .seconds(DinoAnimation.correctAnswerDelay)) } catch { return }
                guard !Task.isCancelled else { return }
                session.advance()
            }
            .onValueChange(of: session.hasFeedback ? (session.correctFeedback ? DinoAnimation.Clip.thumbsUp : .wrongAnswer) : .idle, initial: true) { reaction in
                onCompanionReaction(reaction)
            }
            .onValueChange(of: session.rejectedResponses.count) { rejected in
                // Another wrong choice is a new reaction even though its clip
                // has the same name as the previous wrong-answer animation.
                if rejected > 1 { onCompanionReaction(.wrongAnswer) }
            }
            .onValueChange(of: session.result != nil) { hasResult in
                if hasResult, let result = session.result { onResult(result) }
            }
            .onValueChange(of: session.answerCheck?.requirement) { requirement in
                if requirement == nil { dismissAnswerReminder() }
            }
            .onValueChange(of: session.question.id) { _ in dismissAnswerReminder() }
            .task(id: reminderAttempt) {
                guard answerReminder != nil else { return }
                do { try await Task.sleep(for: .seconds(5)) } catch { return }
                dismissAnswerReminder()
            }
            .animation(.easeOut(duration: 0.18), value: confirmExit)
            .sheet(isPresented: $showsDayPartSettings) {
                DinoDayPartScheduleEditor(schedule: settings.dayPartSchedule(for: LanguageManager.shared.effective),
                                          returnsToGame: true) { schedule in
                    session.rejudgeDayPart(using: schedule)
                }
                .pagePresentation()
                .presentationDetents([.large])
                .presentationDragIndicator(.visible)
            }
    }

    @ViewBuilder private func gameChrome(size: CGSize, compact: Bool, vertical: Bool) -> some View {
        AdventureHeader(personalizerChanged: { personalizing = $0 }, sharedCompanion: true, level: session.level.id,
                        stars: player.profile.totalStars, worldID: session.level.worldID,
                        compact: compact, vertical: vertical, railScale: DinoGameLayout.sideHUDScale(in: size),
                        viewportHeight: size.height,
                        viewportWidth: size.width,
                        maximumScale: size.width >= 700 && size.height >= 550 ? 1.5 : 1.2,
                        questionCounter: session.practice == nil
                            ? "\(min(session.attempt.index + 1, session.level.questionCount))/\(session.level.questionCount)"
                            : DinoPracticeCounter(value: session.practiceQuestionNumber).digits,
                        practiceStreak: session.practice == nil ? nil : session.practiceStreak,
                        practiceRecord: session.practiceBestStreak,
                        practiceQuestionNumber: session.practice == nil ? nil : session.practiceQuestionNumber,
                        practiceConfiguration: session.practice,
                        help: showExample, action: pause)
    }

    private func lessonHeading(fontSize: CGFloat) -> some View {
        VStack(spacing: 8) {
            if session.level.isBoss { crystals }
            questionTitle(fontSize: fontSize)
                .frame(maxWidth: .infinity)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, 16)
        }
    }

    @ViewBuilder private func questionTitle(fontSize: CGFloat) -> some View {
        let announces = session.demonstration == nil && !confirmExit
        if session.question.kind == .trueFalse {
            DinoTrueFalseQuestionTitle(question: session.question, showsCorrection: session.missedFirstAnswer,
                                       announces: announces, fontSize: fontSize)
                .id(session.question.id)
        } else {
            DinoQuestionTitle(question: session.question, instructionKey: session.instructionKey, fontSize: fontSize, announces: announces)
                .accessibilityIdentifier("question.title")
        }
    }

    private func answerFooter(height: CGFloat, width: CGFloat, answerWidth: CGFloat?, compact: Bool, spacious: Bool, stackedDayPart: Bool) -> some View {
        // Reserve the same space before and after answering so the question stays still.
        // A day-part question also reserves the settings button, so closing the question does not move the choices.
        // This row sits outside the scroll view and above the bottom safe area.
        let showsNext = session.hasFeedback && !session.shouldAutoAdvance
        let check = showsNext ? nil : session.answerCheck
        let dayPart = session.question.kind == .dayPart
        let rowWidth = min(answerWidth ?? (spacious ? 730 : 420), width)
        let sideBySide = dayPart && !stackedDayPart
        let actionWidth = sideBySide && session.offersDayPartSettings
            ? max(1, (rowWidth - 12) / 2) : rowWidth
        return Color.clear.frame(height: height)
            .overlay(alignment: compact || stackedDayPart ? .bottom : .center) {
                let actions = sideBySide ? AnyLayout(HStackLayout(spacing: 12)) : AnyLayout(VStackLayout(spacing: 8))
                actions {
                    if showsNext && session.offersDayPartSettings {
                        Button { showsDayPartSettings = true } label: {
                            Label("dino.dayPart.changeSettings", systemImage: "gearshape.fill")
                        }
                        .buttonStyle(DinoDayPartSettingsButtonStyle(spacious: spacious))
                        .frame(width: actionWidth)
                        .accessibilityIdentifier("question.dayPart.settings")
                    }
                    if showsNext {
                        Button {
                            if session.canRetry { session.showAnswer() }
                            else { session.advance() }
                        } label: {
                            Label(LocalizedStringKey(session.canRetry ? "dino.showAnswer" : "dino.next"), systemImage: session.canRetry ? "eye" : "arrow.right")
                        }
                        .buttonStyle(DinoButtonStyle(compact: compact, customization: spacious, playsSelectSound: false))
                        .multilineTextAlignment(.center)
                        .frame(width: actionWidth)
                        .accessibilityIdentifier(session.canRetry ? "question.showAnswer" : "question.next")
                    } else if let check {
                        Button {
                            if let requirement = check.requirement {
                                withAnimation(reduceMotion ? .easeOut(duration: 0.18) : .spring(response: 0.36, dampingFraction: 0.8)) {
                                    answerReminder = requirement
                                }
                                reminderAttempt += 1
                                UIAccessibility.post(notification: .announcement, argument: L(key: requirement.rawValue))
                            } else {
                                session.submit(check.answer)
                            }
                        } label: {
                            Label(LocalizedStringKey(check.titleKey), systemImage: "checkmark")
                                .lineLimit(1).minimumScaleFactor(0.7)
                        }
                        .buttonStyle(DinoButtonStyle(compact: compact, customization: spacious, playsSelectSound: false))
                        .disabled(!check.enabled)
                        .frame(width: actionWidth)
                        .accessibilityIdentifier("question.confirm")
                    }
                }
                .environment(\.customizationTypeScale, spacious ? 1.55 : 1)
                .padding(.bottom, compact ? 6 : stackedDayPart && (showsNext || check != nil) ? 11 : 0)
                .frame(maxWidth: dayPart ? .infinity : nil)
            }
            .overlay {
                if let answerReminder {
                    DinoAnswerReminder(requirement: answerReminder, attempt: reminderAttempt, worldID: session.level.worldID, spacious: spacious)
                        // Include the button's one-point outer stroke so none of its green rim peeks through.
                        .frame(width: rowWidth + 2, height: spacious ? 92 : 60)
                        .transition(reduceMotion ? .opacity : .asymmetric(
                            insertion: .scale(scale: 0.94).combined(with: .opacity),
                            removal: .opacity))
                }
            }
            .zIndex(1)
    }

    private func dismissAnswerReminder() {
        withAnimation(.easeOut(duration: 0.18)) { answerReminder = nil }
    }

    private func exitCard(compact: Bool, spacious: Bool) -> some View {
        VStack(spacing: compact ? 12 : 20) {
            if compact {
                Label("dino.exitTitle", systemImage: "door.left.hand.open")
                    .font(.system(size: 22, weight: .heavy, design: .rounded)).multilineTextAlignment(.center)
            } else {
                Image(systemName: "door.left.hand.open").font(.system(size: 30, weight: .semibold))
                    .foregroundStyle(DinoStyle.deepGreen).frame(width: 68, height: 68)
                    .background(DinoStyle.green.opacity(0.18), in: RoundedRectangle(cornerRadius: 23))
                Text("dino.exitTitle").font(.system(size: spacious ? 32 : 25, weight: .heavy, design: .rounded))
                    .multilineTextAlignment(.center)
            }
            Text(LocalizedStringKey(session.practice == nil ? "dino.exitMessage" : "dino.practice.exitMessage")).font(.system(size: spacious ? 19 : 15, weight: .medium, design: .rounded))
                .foregroundStyle(highContrast ? DinoStyle.ink : DinoStyle.muted).multilineTextAlignment(.center)
            Button { confirmExit = false } label: { Label("dino.keepPlaying", systemImage: "play.fill") }
                .buttonStyle(DinoButtonStyle(compact: compact)).accessibilityIdentifier("game.exit.cancel")
            Button(role: .destructive, action: onExit) { Label("dino.exit", systemImage: "map.fill") }
                .buttonStyle(DinoButtonStyle(color: Color(dinoHex: 0xC74343), compact: true))
                .accessibilityIdentifier("game.exit.confirm")
        }.padding(4).dinoCard()
    }

    private func showExample() { session.demonstration = session.question.kind }

    private func pause() {
        if session.canExitWithoutConfirmation { onExit() }
        else { confirmExit = true }
    }

    private var crystals: some View {
        HStack(spacing: 8) {
            ForEach(0..<10, id: \.self) { index in
                let answered = index < session.attempt.answers.count
                let good = answered && session.attempt.answers[index]
                Image(systemName: "diamond.fill").font(.system(size: 21, weight: .bold))
                    .foregroundStyle(good ? DinoStyle.green : answered ? Color.gray.opacity(0.55) : DinoStyle.ink.opacity(0.12))
                    .scaleEffect(good ? 1.08 : 1)
            }
        }.environment(\.layoutDirection, .leftToRight)
    }


}

private struct DinoAnswerReminder: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dinoHighContrast) private var highContrast
    let requirement: DinoAnswerRequirement
    let attempt: Int
    let worldID: Int
    let spacious: Bool
    private var palette: HUDPalette { HUDPalette(worldID: worldID) }

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: requirement == .chooseTile ? "hand.tap.fill" : "clock.arrow.circlepath")
                .font(.system(size: spacious ? 24 : 19, weight: .bold))
                .frame(width: spacious ? 48 : 34, height: spacious ? 48 : 34)
                .background {
                    Circle().fill(LinearGradient(colors: [palette.portraitLight, palette.paperTop],
                                                 startPoint: .topLeading, endPoint: .bottomTrailing))
                        .overlay(Circle().strokeBorder(palette.borderLight, lineWidth: 1.5))
                        .overlay(Circle().strokeBorder(.white.opacity(0.75), lineWidth: 1).padding(2.5))
                }
                .modifier(DinoReminderNudge(progress: reduceMotion ? 0 : CGFloat(attempt)))
                .animation(reduceMotion ? nil : .easeOut(duration: 0.42), value: attempt)
                .accessibilityHidden(true)
            Text(LocalizedStringKey(requirement.rawValue))
                .font(.system(size: spacious ? 23 : 17, weight: .heavy, design: .rounded))
                .multilineTextAlignment(.center)
                .lineLimit(2).minimumScaleFactor(0.9)
                .frame(maxWidth: .infinity)
        }
        .foregroundStyle(highContrast ? palette.contrastInk : palette.ink)
        .padding(.horizontal, 16).padding(.vertical, 6)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background {
            RoundedRectangle(cornerRadius: 20)
                .fill(LinearGradient(colors: [palette.borderLight, palette.accent, palette.outline],
                                     startPoint: .top, endPoint: .bottom))
                .overlay {
                    RoundedRectangle(cornerRadius: 17)
                        .fill(LinearGradient(colors: [palette.paperTop, palette.paperBottom],
                                             startPoint: .top, endPoint: .bottom))
                        .overlay(RoundedRectangle(cornerRadius: 17).strokeBorder(.white.opacity(0.9), lineWidth: 1.5))
                        .padding(3)
                }
                .overlay(RoundedRectangle(cornerRadius: 20)
                    .strokeBorder(highContrast ? palette.strongOutline : palette.outline, lineWidth: highContrast ? 3 : 1))
                .shadow(color: palette.outline.opacity(0.4), radius: 0, y: 5)
        }
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("question.inputReminder")
        .allowsHitTesting(false)
    }
}

struct DinoReminderNudge: GeometryEffect {
    var progress: CGFloat
    var animatableData: CGFloat {
        get { progress }
        set { progress = newValue }
    }

    func effectValue(size: CGSize) -> ProjectionTransform {
        ProjectionTransform(CGAffineTransform(translationX: sin(progress * .pi * 4) * 5, y: 0))
    }
}

private struct DinoDayPartSettingsButtonStyle: ButtonStyle {
    @Environment(\.dinoHighContrast) private var highContrast

    let spacious: Bool

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .dinoSelectSound(pressed: configuration.isPressed)
            .font(.system(size: spacious ? 25 : 20, weight: .bold, design: .rounded))
            .foregroundStyle(DinoStyle.ink)
            .padding(.horizontal, 24)
            .frame(minHeight: spacious ? 90 : 58)
            .frame(maxWidth: .infinity)
            .background(Color(dinoHex: configuration.isPressed ? 0xDCE4E9 : 0xE8EDF1),
                        in: RoundedRectangle(cornerRadius: 20))
            .overlay {
                RoundedRectangle(cornerRadius: 20)
                    .strokeBorder(DinoStyle.ink.opacity(highContrast ? 1 : 0.12),
                                  lineWidth: highContrast ? 3 : 1)
            }
    }
}

struct InteractionDemonstration: View {
    let kind: ClockQuestionKind
    let theme: ClockTheme
    var minuteStep = 60
    var practiceTime: DinoPracticeTime = .whole
    var worldMinutes: [Int]? = nil
    var width: CGFloat = 280
    var height: CGFloat = 700
    var done: () -> Void
    @State private var exampleHour = 3
    @State private var exampleMinute = 0
    @State private var exampleIndex = 0
    @State private var matchingSelections: [Int: ClockTime] = [:]
    private var minutes: [Int] { worldMinutes ?? practiceTime.minutes }
    private var layout: DinoDemonstrationLayout { .init(width: width, height: height) }
    private var exampleTime: ClockTime { ClockTime(hour: exampleHour, minute: exampleMinute) }
    /// The example shows one pair, so the title names that time without counting answer clocks.
    private var examplePrompt: ClockQuestion {
        ClockQuestion(id: exampleIndex, kind: kind, target: exampleTime, options: [],
                      activity: kind == .activity ? DinoDemonstrationExamples.activity(index: exampleIndex) : nil,
                      companionClocks: [])
    }
    private var matchingQuestion: ClockQuestion {
        let times = (0..<3).map { DinoDemonstrationExamples.time(index: exampleIndex + $0 + 1, minutes: minutes) }
        return ClockQuestion(id: exampleIndex, kind: .match, target: times[0], options: [times[2], times[0], times[1]],
                             activity: nil, companionClocks: Array(times.dropFirst()), relatedTimes: times, answer: .pairs(times))
    }
    var body: some View {
        if kind == .setAnalog {
            DinoAnalogSettingDemonstration(theme: theme, minuteStep: minuteStep, minutes: minutes, width: width, height: height, done: done)
        } else if kind == .advanceAnalog {
            DinoAnalogAdvanceDemonstration(theme: theme, minuteStep: minuteStep, minutes: minutes, width: width, height: height, done: done)
        } else if kind.isExpanded {
            DinoExpandedDemonstration(kind: kind, time: practiceTime, worldMinutes: worldMinutes,
                                      minuteStep: minuteStep, width: width, height: height, theme: theme, done: done)
        } else { originalExample }
    }
    private var exampleAnalogSize: CGFloat {
        if layout.spacious {
            let bounds = ClockHandHintGeometry.demonstrationBounds(shape: theme.analogShape)
            let envelope = layout.sideBySide ? width * 0.52 : min(width, layout.lessonHeight * 0.66)
            return min(layout.faceSize, envelope / (kind.clockHelpStyle == .numberedHands ? max(bounds.width, bounds.height) : 1))
        }
        guard kind.clockHelpStyle == .numberedHands else { return min(width > 380 ? 220 : 170, width) }
        let bounds = ClockHandHintGeometry.demonstrationBounds(shape: theme.analogShape)
        let preferred: CGFloat = kind == .setDigital ? 140 : 170
        return min(preferred * (width > 380 ? 1.25 : 1), width / bounds.width)
    }

    private var originalExample: some View {
        DinoDemonstrationCard(width: width, height: height) {
            VStack(spacing: layout.spacing) {
                if kind == .chooseAnalog || kind == .activity {
                    DinoQuestionTitle(question: examplePrompt, fontSize: layout.titleFont, speechScope: "demo")
                        .frame(minHeight: layout.spacious ? 74 : 60)
                        .accessibilityIdentifier("demo.title")
                } else {
                    Text(LocalizedStringKey(minuteStep < 60 && kind == .setDigital ? "dino.practice.\(kind.rawValue)" : kind.instructionKey))
                        .font(.system(size: layout.titleFont, weight: .heavy, design: .rounded)).multilineTextAlignment(.center)
                        .speakQuestionTitle(L(key: minuteStep < 60 && kind == .setDigital ? "dino.practice.\(kind.rawValue)" : kind.instructionKey),
                                            identity: "demo-\(kind.rawValue)-\(exampleIndex)")
                        .accessibilityIdentifier("demo.title")
                }
                if kind == .activity {
                    let activity = DinoDemonstrationExamples.activity(index: exampleIndex)
                    Label(LocalizedStringKey(activity.titleKey), systemImage: activity.symbol)
                        .font(.system(size: layout.spacious ? 25 : 18, weight: .bold, design: .rounded))
                }
                if kind == .match {
                    ClockMatchingBoard(times: matchingQuestion.relatedTimes, options: matchingQuestion.options,
                                       selections: $matchingSelections, theme: theme, width: width, isDemonstration: true,
                                       availableHeight: layout.spacious ? layout.lessonHeight - 100 : nil,
                                       horizontalLayout: layout.sideBySide)
                        .id(exampleIndex)
                } else if layout.sideBySide {
                    HStack(spacing: 28) {
                        exampleAnalog
                        VStack(spacing: layout.spacing) { exampleDigital }
                            .frame(maxWidth: width * 0.42)
                    }
                } else {
                    exampleAnalog
                    exampleDigital
                }
            }
        } actions: {
            DinoDemonstrationActions(done: done, another: nextExample)
        }
        .onAppear { resetExample() }
    }

    private var exampleAnalog: some View {
        AnalogClock(time: exampleTime, theme: theme,
                    size: exampleAnalogSize, showHandHints: kind.clockHelpStyle == .numberedHands,
                    readingHintBounds: kind.clockHelpStyle == .numberedHands
                        ? ClockHandHintGeometry.demonstrationBounds(shape: theme.analogShape) : nil)
            .accessibilityIdentifier("demo.analog")
    }

    @ViewBuilder private var exampleDigital: some View {
        if kind == .setDigital {
            DigitalClockControl(hour: $exampleHour, theme: theme, minute: exampleMinute,
                                fontSize: layout.spacious ? layout.digitalFont : min(30, width * 0.1),
                                onMinuteChange: { exampleMinute = $0 }, minuteStep: minuteStep,
                                valueIdentifier: "demo.digital", showHandHints: kind.clockHelpStyle == .numberedHands)
            Text("dino.clock.arrowControls")
                .font(.system(size: layout.spacious ? 19 : 14, weight: .semibold, design: .rounded))
                .multilineTextAlignment(.center)
        } else {
            DigitalClock(time: exampleTime, theme: theme, fontSize: layout.digitalFont,
                         showHandHints: kind.clockHelpStyle == .numberedHands)
                .accessibilityIdentifier("demo.digital")
        }
    }

    private func nextExample() {
        exampleIndex = (exampleIndex + 1) % (kind == .activity ? 5 * minutes.count : 12 * minutes.count)
        resetExample()
    }

    private func resetExample() {
        let time = DinoDemonstrationExamples.time(index: exampleIndex, minutes: minutes)
        exampleHour = kind == .activity ? DinoDemonstrationExamples.activity(index: exampleIndex).hour : time.hour
        exampleMinute = time.minute
        matchingSelections = [:]
    }
}

struct DinoAnalogSettingDemonstration: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let theme: ClockTheme
    let minuteStep: Int
    let minutes: [Int]
    let width: CGFloat
    let height: CGFloat
    let done: () -> Void
    @State private var exampleIndex = 0
    @State private var time = ClockTime(hour: 9)
    @State private var adjustingMinutes = false
    @State private var demonstratedAction: DinoAnalogSettingExample.Action? = nil
    @State private var manuallyAdjusting = false
    @State private var hourAngle = 270.0
    @State private var minuteAngle = 0.0

    private var handStep: Int { DinoPracticeTime.analogHandStep(minuteStep) }
    private var layout: DinoDemonstrationLayout { .init(width: width, height: height) }
    private var script: DinoAnalogSettingExample {
        DinoAnalogSettingExample(target: DinoDemonstrationExamples.time(index: exampleIndex, minutes: minutes),
                                 minuteStep: handStep, clockwise: exampleIndex.isMultiple(of: 2))
    }

    var body: some View {
        DinoDemonstrationCard(width: width, height: height) {
            VStack(spacing: layout.spacious ? 20 : 12) {
                Text("dino.question.setAnalog")
                    .font(.system(size: layout.spacious ? 30 : 21, weight: .heavy, design: .rounded)).multilineTextAlignment(.center)
                    .speakQuestionTitle(L(key: "dino.question.setAnalog"), identity: "demo-setAnalog-\(exampleIndex)")
                    .accessibilityIdentifier("demo.title")
                DigitalClock(time: script.target, theme: theme, fontSize: layout.spacious ? layout.digitalFont : min(32, width * 0.1))
                    .accessibilityIdentifier("demo.digital")
                let arrangement = layout.sideBySide ? AnyLayout(HStackLayout(spacing: 32)) : AnyLayout(VStackLayout(spacing: layout.spacious ? 20 : 12))
                arrangement {
                    AnalogClock(time: time, theme: theme, size: layout.spacious ? layout.faceSize : min(180, width * 0.57),
                                onHourChange: { hour in
                                    stopDemonstration()
                                    time = ClockTime(hour: hour, minute: time.minute)
                                },
                                onMinuteChange: minuteStep < 60 ? { next in stopDemonstration(); time = next } : nil,
                                minuteStep: handStep, adjustingMinutes: adjustingMinutes,
                                onHandSelection: { stopDemonstration(); adjustingMinutes = $0 },
                                displayedHourAngle: manuallyAdjusting ? nil : hourAngle,
                                displayedMinuteAngle: manuallyAdjusting ? nil : minuteAngle)
                        .padding(6)
                        .accessibilityIdentifier("demo.analog")
                    DinoAnalogClockControls(adjustingMinutes: Binding(get: { adjustingMinutes }, set: {
                        stopDemonstration()
                        adjustingMinutes = $0
                    }), allowsMinutes: minuteStep < 60, minuteStep: handStep, prefix: "demo",
                                            demonstratedAction: demonstratedAction) { direction in
                        stopDemonstration()
                        time = script.applying(.adjust(direction), to: time, adjustingMinutes: adjustingMinutes)
                    }
                    .frame(maxWidth: layout.spacious ? layout.controlWidth : nil)
                }
            }
        } actions: {
            DinoDemonstrationActions(done: done) {
                // Reset synchronously so the next frame never shows the previous answer.
                exampleIndex = (exampleIndex + 1) % (12 * minutes.count)
                reset()
            }
        }
        .onAppear { reset() }
        .task(id: exampleIndex) { await demonstrate() }
    }

    private func reset() {
        var transaction = Transaction()
        transaction.disablesAnimations = true
        withTransaction(transaction) {
            time = script.initialTime
            adjustingMinutes = false
            demonstratedAction = nil
            manuallyAdjusting = false
            hourAngle = script.initialHourAngle
            minuteAngle = script.initialMinuteAngle
        }
    }

    private func stopDemonstration() {
        manuallyAdjusting = true
        demonstratedAction = nil
    }

    @MainActor private func demonstrate() async {
        let example = script
        do {
            try await Task.sleep(for: .seconds(2))
            for action in example.actions {
                try Task.checkCancellation()
                guard action != .confirm else { break }
                guard !manuallyAdjusting else { return }
                demonstratedAction = action
                try await Task.sleep(for: .seconds(0.3))
                try Task.checkCancellation()
                guard !manuallyAdjusting else { return }
                withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.22)) {
                    switch action {
                    case .selectMinutes(let minutes): adjustingMinutes = minutes
                    case .adjust(let direction):
                        time = example.applying(action, to: time, adjustingMinutes: adjustingMinutes)
                        hourAngle = DinoAnalogSettingExample.continuingAngle(time.hourAngle, from: hourAngle, direction: direction)
                        minuteAngle = DinoAnalogSettingExample.continuingAngle(time.minuteAngle, from: minuteAngle, direction: direction)
                    case .confirm: break
                    }
                }
                try await Task.sleep(for: .seconds(action == .confirm ? 0.8 : 0.3))
                demonstratedAction = nil
                try await Task.sleep(for: .seconds(0.2))
            }
        } catch { /* Dismissal and another example cancel the previous script. */ }
    }
}

struct DinoAnalogAdvanceDemonstration: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @ObservedObject private var language = LanguageManager.shared
    let theme: ClockTheme
    let minuteStep: Int
    let minutes: [Int]
    let width: CGFloat
    let height: CGFloat
    let done: () -> Void
    @State private var exampleIndex = 0
    @State private var previousTarget: ClockTime?
    @State private var question = DinoDemonstrationExamples.question(kind: .advanceAnalog, minutes: [0], minuteStep: 60,
                                                                    index: 0, previousTarget: nil)
    @State private var time = ClockTime(hour: 12)
    @State private var adjustingMinutes = false
    @State private var demonstratedAction: DinoAnalogSettingExample.Action? = nil
    @State private var confirmed = false
    @State private var manuallyAdjusting = false
    @State private var hourAngle = 0.0
    @State private var minuteAngle = 0.0

    private var handStep: Int { DinoPracticeTime.analogHandStep(minuteStep) }
    private var script: DinoAnalogAdvanceExample { DinoAnalogAdvanceExample(question: question, minuteStep: handStep) }
    private var layout: DinoDemonstrationLayout { .init(width: width, height: height) }
    private var playFace: CGFloat { layout.spacious ? min(260, layout.lessonHeight * 0.4) : min(160, max(120, width - 24)) }

    var body: some View {
        DinoDemonstrationCard(width: width, height: height) {
            VStack(spacing: layout.spacious ? 20 : 12) {
                DinoQuestionTitle(question: question, fontSize: layout.titleFont, speechScope: "demo")
                    .accessibilityIdentifier("demo.title")
                let arrangement = layout.sideBySide ? AnyLayout(HStackLayout(spacing: 28)) : AnyLayout(VStackLayout(spacing: layout.spacious ? 20 : 12))
                arrangement {
                    DinoAnalogAdvanceLayout(start: script.start, theme: theme, durationMinutes: question.durationMinutes,
                                            language: language.effective.code, playSize: playFace,
                                            showsAnswer: confirmed,
                                            prefix: "demo", startIdentifier: "demo.startClock") {
                        AnalogClock(time: time, theme: theme, size: playFace,
                                    onHourChange: { hour in
                                        stopDemonstration()
                                        time = ClockTime(hour: hour, minute: time.minute)
                                    },
                                    onMinuteChange: minuteStep < 60 ? { next in stopDemonstration(); time = next } : nil,
                                    minuteStep: handStep, adjustingMinutes: adjustingMinutes,
                                    onHandSelection: { stopDemonstration(); adjustingMinutes = $0 },
                                    displayedHourAngle: manuallyAdjusting ? nil : hourAngle,
                                    displayedMinuteAngle: manuallyAdjusting ? nil : minuteAngle)
                            .padding(4)
                            .modifier(ClockAnswerOutline(visible: confirmed, correct: true))
                            .accessibilityIdentifier("demo.analog")
                    }
                    VStack(spacing: layout.spacious ? layout.spacing : 12) {
                        DinoAnalogClockControls(adjustingMinutes: Binding(get: { adjustingMinutes }, set: {
                            stopDemonstration()
                            adjustingMinutes = $0
                        }), allowsMinutes: minuteStep < 60, minuteStep: handStep, prefix: "demo",
                                                demonstratedAction: demonstratedAction) { direction in
                            stopDemonstration()
                            time = script.applying(.adjust(direction), to: time, adjustingMinutes: adjustingMinutes)
                        }
                        Button {
                            stopDemonstration()
                            confirmed = time == script.target
                        } label: {
                            Label("dino.clock.check", systemImage: "checkmark")
                                .lineLimit(1).minimumScaleFactor(0.75)
                        }.buttonStyle(DinoClockControlButtonStyle())
                            .accessibilityIdentifier("demo.confirm")
                            .overlay(alignment: .bottomTrailing) { if demonstratedAction == .confirm { DinoClockTapCue() } }
                    }.frame(maxWidth: layout.spacious ? layout.controlWidth : nil)
                }
            }
        } actions: {
            DinoDemonstrationActions(done: done) {
                exampleIndex = (exampleIndex + 1) % 10_000
                previousTarget = question.target
                reset()
            }
        }
        .onAppear { reset() }
        .task(id: exampleIndex) { await demonstrate() }
    }

    private func reset() {
        question = DinoDemonstrationExamples.question(kind: .advanceAnalog, minutes: minutes, minuteStep: minuteStep,
                                                      index: exampleIndex, previousTarget: previousTarget)
        let example = DinoAnalogAdvanceExample(question: question, minuteStep: handStep)
        var transaction = Transaction()
        transaction.disablesAnimations = true
        withTransaction(transaction) {
            time = example.start
            adjustingMinutes = false
            demonstratedAction = nil
            confirmed = false
            manuallyAdjusting = false
            hourAngle = example.start.hourAngle
            minuteAngle = example.start.minuteAngle
        }
    }

    private func stopDemonstration() {
        manuallyAdjusting = true
        demonstratedAction = nil
        confirmed = false
    }

    @MainActor private func demonstrate() async {
        let example = DinoAnalogAdvanceExample(question: question, minuteStep: handStep)
        do {
            try await Task.sleep(for: .seconds(1.2))
            var movingMinutes = false
            for action in example.actions {
                try Task.checkCancellation()
                guard !manuallyAdjusting else { return }
                demonstratedAction = action
                try await Task.sleep(for: .seconds(0.25))
                try Task.checkCancellation()
                guard !manuallyAdjusting else { return }
                withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.22)) {
                    switch action {
                    case .selectMinutes(let minutes):
                        adjustingMinutes = minutes
                        movingMinutes = minutes
                    case .adjust(let direction):
                        time = example.applying(action, to: time, adjustingMinutes: movingMinutes)
                        hourAngle = DinoAnalogSettingExample.continuingAngle(time.hourAngle, from: hourAngle, direction: direction)
                        minuteAngle = DinoAnalogSettingExample.continuingAngle(time.minuteAngle, from: minuteAngle, direction: direction)
                    case .confirm: confirmed = time == example.target
                    }
                }
                try await Task.sleep(for: .seconds(action == .confirm ? 0.6 : 0.2))
                demonstratedAction = nil
                try await Task.sleep(for: .seconds(0.12))
            }
        } catch { /* Dismissal and another example cancel the previous script. */ }
    }
}

/// Reserve the correction before answering so the clock and choices stay in place.
struct DinoTrueFalseQuestionTitle: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @ObservedObject private var language = LanguageManager.shared
    let question: ClockQuestion
    let showsCorrection: Bool
    let announces: Bool
    var fontSize: CGFloat = 21
    var prefix = "question"
    @State private var strikeProgress: CGFloat = 0
    @State private var correctionVisible = false

    private var strikesStatement: Bool {
        showsCorrection && question.expectedAnswer == .truth(false)
    }

    private var correctionText: String {
        String(format: L(key: "dino.question.trueFalse.correction"),
               DinoTimeWords.time(question.target, language: language.effective.code))
    }

    var body: some View {
        VStack(spacing: 10) {
            DinoQuestionTitle(question: question, fontSize: fontSize, announces: announces,
                              speechScope: prefix == "demo" ? "demo" : "play",
                              statementStrikeProgress: strikeProgress)
                .accessibilityIdentifier("\(prefix).title")

            Label {
                Text(verbatim: correctionText)
                    .fixedSize(horizontal: false, vertical: true)
            } icon: {
                Image(systemName: "checkmark.circle.fill")
            }
            .font(.system(size: min(27, fontSize), weight: .heavy, design: .rounded))
            .foregroundStyle(DinoStyle.deepGreen)
            .multilineTextAlignment(.center)
            .opacity(correctionVisible ? 1 : 0)
            .offset(y: correctionVisible || reduceMotion ? 0 : 7)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(correctionText)
            .accessibilityIdentifier("\(prefix).correctStatement")
            .accessibilityHidden(!correctionVisible)
        }
        .task(id: "\(showsCorrection)-\(reduceMotion)") {
            strikeProgress = 0
            correctionVisible = false
            guard showsCorrection else { return }
            if reduceMotion {
                strikeProgress = strikesStatement ? 1 : 0
                correctionVisible = true
            } else {
                if strikesStatement {
                    withAnimation(.easeInOut(duration: 0.4)) { strikeProgress = 1 }
                    do { try await Task.sleep(for: .seconds(0.4)) } catch { return }
                }
                guard !Task.isCancelled else { return }
                withAnimation(.spring(response: 0.4, dampingFraction: 0.86)) { correctionVisible = true }
            }
            if UIAccessibility.isVoiceOverRunning {
                UIAccessibility.post(notification: .announcement, argument: correctionText)
            }
        }
    }
}

struct DinoQuestionTitle: View {
    @Environment(\.dinoHighContrast) private var highContrast
    @ObservedObject private var language = LanguageManager.shared
    let question: ClockQuestion
    var instructionKey: String? = nil
    var fontSize: CGFloat = 21
    /// False while a demonstration or exit card covers this title, so only the visible title is read.
    var announces = true
    var speechScope = "play"
    var statementStrikeProgress: CGFloat = 0

    var body: some View {
        let segments = prompt.segments { L(key: $0) }
        Group {
            if [.spokenTime, .trueFalse].contains(question.kind),
               segments.count == 2, case .literal(let heading) = segments[0], heading.hasSuffix("\n"),
               case .argument(let time) = segments[1] {
                timePromptTitle(heading: heading.trimmingCharacters(in: .whitespacesAndNewlines), time: time.text)
            } else {
                title(segments)
            }
        }
            .font(.system(size: fontSize, weight: .heavy, design: .rounded))
            .foregroundColor(DinoStyle.ink)
            .multilineTextAlignment(.center).frame(maxWidth: .infinity)
            .speakQuestionTitle(spokenText, identity: "\(speechScope)-\(question.id)", active: announces)
    }

    private func timePromptTitle(heading: String, time: String) -> some View {
        VStack(spacing: 10) {
            Text(verbatim: heading)
            Text(verbatim: time)
                .font(.system(size: fontSize + 2, weight: .heavy, design: .rounded))
                .fixedSize(horizontal: false, vertical: true)
                .opacity(statementStrikeProgress > 0 ? (highContrast ? 0.75 : 0.55) : 1)
                .overlay {
                    Text(verbatim: time)
                        .font(.system(size: fontSize + 2, weight: .heavy, design: .rounded))
                        .foregroundColor(.clear)
                        .strikethrough(true, color: DinoStyle.wrong(highContrast))
                        .mask(alignment: .leading) {
                            Rectangle().scaleEffect(x: statementStrikeProgress, y: 1, anchor: .leading)
                        }
                        .allowsHitTesting(false)
                        .accessibilityHidden(true)
                }
                .padding(.horizontal, 18)
                .padding(.vertical, 9)
                .background(DinoStyle.ink.opacity(highContrast ? 0.10 : 0.06),
                            in: RoundedRectangle(cornerRadius: 16))
                .overlay {
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(DinoStyle.ink.opacity(highContrast ? 0.7 : 0.16), lineWidth: highContrast ? 2 : 1)
                }
        }
        .accessibilityRepresentation {
            Text(verbatim: spokenText)
        }
    }

    private var prompt: DinoQuestionPrompt {
        DinoQuestionPrompt.make(question: question, language: language.effective.code,
                                instructionKey: instructionKey ?? question.kind.instructionKey)
    }

    private var spokenText: String {
        prompt.spoken { L(key: $0) }
    }

    private func title(_ segments: [DinoQuestionPrompt.Segment]) -> Text {
        segments.reduce(Text(verbatim: "")) { result, segment in
            switch segment {
            case .literal(let text):
                return result + Text(verbatim: text)
            case .argument(let argument):
                return result + Text(verbatim: argument.text).foregroundColor(emphasisColor(argument.emphasis))
            }
        }
    }

    private func emphasisColor(_ emphasis: DinoQuestionPrompt.Emphasis) -> Color {
        switch emphasis {
        case .plain:
            return DinoStyle.ink
        case .forward:
            return DinoTimeDirection.color(later: true, highContrast: highContrast)
        case .backward:
            return DinoTimeDirection.color(later: false, highContrast: highContrast)
        }
    }
}

extension View {
    /// Reads this title aloud while it is the visible question, and stops when another title takes over.
    func speakQuestionTitle(_ text: String, identity: String, active: Bool = true) -> some View {
        modifier(SpokenQuestionTitle(text: text, identity: identity, active: active))
    }
}

private struct SpokenQuestionTitle: ViewModifier {
    @EnvironmentObject private var settings: DinoSettings
    @ObservedObject private var language = LanguageManager.shared
    var text: String
    var identity: String
    var active: Bool
    private static let owner = "question-title"

    func body(content: Content) -> some View {
        let enabled = active && settings.speakQuestionTitles
        return content.task(id: enabled ? "\(identity)|\(language.effective.code)|\(text)" : "off|\(identity)") {
            guard enabled else { return }
            let token = DinoQuestionSpeech.shared.claim(owner: Self.owner, text: text,
                                                       languageCode: language.effective.code)
            defer { DinoQuestionSpeech.shared.release(owner: Self.owner, token: token) }
            while !Task.isCancelled {
                do { try await Task.sleep(for: .seconds(3600)) }
                catch { break }
            }
        }
    }
}

private struct DinoDemonstrationLayoutKey: EnvironmentKey {
    static let defaultValue = DinoDemonstrationLayout(width: 280, height: 700)
}

extension EnvironmentValues {
    var dinoDemonstrationLayout: DinoDemonstrationLayout {
        get { self[DinoDemonstrationLayoutKey.self] }
        set { self[DinoDemonstrationLayoutKey.self] = newValue }
    }
}

/// Keep the modal's geometry independent of its current example. Only the lesson
/// scrolls when a title, guide or worked answer needs more than the reserved space.
struct DinoDemonstrationCard<Content: View, Actions: View>: View {
    let width: CGFloat
    let height: CGFloat
    @ViewBuilder var content: () -> Content
    @ViewBuilder var actions: () -> Actions
    // Outlines extend two points beyond a stone; verdict badges extend up to five.
    private let contentMargin: CGFloat = 8
    private var layout: DinoDemonstrationLayout { .init(width: width, height: height) }

    var body: some View {
        VStack(spacing: layout.spacing) {
            Text("dino.example")
                .underline()
                .font(.system(size: layout.spacious ? 18 : 13, weight: .heavy, design: .rounded))
                .foregroundStyle(DinoStyle.ink)
                .frame(maxWidth: .infinity)
                .accessibilityIdentifier("demo.heading")
            ScrollView {
                content()
                    .frame(width: width)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(contentMargin)
            }
            .bouncesOnlyWhenNeeded()
            .centersShortContent()
            .frame(width: width + contentMargin * 2)
            .clipped()
            .accessibilityIdentifier("demo.content")
            actions().fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: layout.spacious ? 640 : nil)
        }
        .environment(\.dinoDemonstrationLayout, layout)
        .environment(\.dinoSpaciousQuestion, layout.spacious)
        .frame(width: width, height: height - layout.padding * 2)
        .padding(layout.padding)
        .background {
            JungleBackground(quiet: true)
                .overlay(Color.white.opacity(0.2))
        }
        .clipShape(RoundedRectangle(cornerRadius: layout.spacious ? 36 : 28))
        .shadow(color: DinoStyle.ink.opacity(0.12), radius: 20, y: 8)
        .foregroundStyle(DinoStyle.ink)
    }
}

struct DinoDemonstrationActions: View {
    @Environment(\.dinoDemonstrationLayout) private var layout
    var showsReady = true
    let done: () -> Void
    let another: () -> Void

    var body: some View {
        VStack(spacing: layout.spacious ? 14 : 10) {
            Button {
                var transaction = Transaction(animation: nil)
                transaction.disablesAnimations = true
                withTransaction(transaction, another)
            } label: { Label("dino.example.another", systemImage: "arrow.clockwise") }
                .multilineTextAlignment(.center).buttonStyle(DinoSecondaryButtonStyle(outlined: true, spacious: layout.spacious))
                .accessibilityIdentifier("demo.nextExample")
            if showsReady {
                Button(action: done) { Label("dino.ready", systemImage: "checkmark") }
                    .buttonStyle(DinoButtonStyle()).accessibilityIdentifier("demo.ready")
            }
        }
    }
}
