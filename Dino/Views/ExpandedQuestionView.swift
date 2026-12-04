import SwiftUI

/// The session's missed-answer state drives the same expansion used by the train lesson.
/// Rebuilding the view after rotation therefore starts with the hint already open.
private struct DinoAfterNoonReadingClock: View {
    @Environment(\.dinoDemonstrationLayout) private var demonstrationLayout
    @Environment(\.dinoHighContrast) private var highContrast
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @ObservedObject private var deviceHourFormat = DeviceHourFormat.shared
    let time: ClockTime
    let theme: ClockTheme
    let width: CGFloat
    let showsHint: Bool
    let isDemonstration: Bool
    let readsFullHour: Bool
    let teaches24HourConversion: Bool

    private var notation: DigitalHourNotation? { readsFullHour || teaches24HourConversion ? .twentyFour : nil }
    private var explains: Bool {
        let displayedNotation = notation ?? theme.resolvedHourNotation(device: deviceHourFormat.notation)
        return !readsFullHour && showsHint && time.hour > 12 && displayedNotation == .twentyFour
    }
    private var prefix: String { isDemonstration ? "demo" : "question" }
    private var conversionFont: CGFloat { min(42, (width - 42) * 0.12) }

    var body: some View {
        HStack(alignment: .bottom, spacing: 0) {
            DigitalClock(time: time, theme: theme, fontSize: explains ? conversionFont : demonstrationLayout.spacious ? 54 : 38,
                         showHandHints: readsFullHour && showsHint, notation: notation)
                .accessibilityIdentifier("\(prefix).targetClock")
            DinoTrainExpansion(axis: .horizontal, fraction: explains ? 1 : 0) {
                HStack(spacing: 4) {
                    VStack(spacing: 3) {
                        Text(verbatim: "−12")
                            .font(.system(size: 11, weight: .heavy, design: .rounded))
                            .lineLimit(1)
                            .fixedSize()
                            .foregroundStyle(DinoTimeDirection.color(later: false, highContrast: highContrast))
                            .padding(.horizontal, 6).padding(.vertical, 2)
                            .background(DinoTimeDirection.background(later: false, highContrast: highContrast), in: Capsule())
                            .accessibilityIdentifier("\(prefix).afterNoon.subtractTwelve")
                        Image(systemName: "arrow.right")
                            .font(.system(size: 22, weight: .bold))
                            .foregroundStyle(DinoStyle.ink)
                            .accessibilityIdentifier("\(prefix).afterNoon.arrow")
                    }
                    .frame(width: 34)
                    DigitalClock(time: teaches24HourConversion ? time : time.adding(minutes: -720), theme: theme,
                                 fontSize: conversionFont, notation: teaches24HourConversion ? .twelve : .twentyFour,
                                 dashedOutline: true)
                        .accessibilityIdentifier("\(prefix).afterNoon.convertedClock")
                }
                .padding(.leading, 4)
                // The compact caption stays within the display height, so the
                // complete helper emerges from behind the original clock.
            }
            .clipped()
            .accessibilityHidden(!explains)
        }
        .fixedSize(horizontal: true, vertical: false)
        .frame(width: width, height: isDemonstration ? nil : 88, alignment: .bottom)
        .animation(reduceMotion ? nil : .easeInOut(duration: 0.6), value: explains)
        .environment(\.layoutDirection, .leftToRight)
        .environment(\.dinoClockReadingAssistance, false)
    }
}

private struct SequenceClockAnchors: PreferenceKey {
    static var defaultValue: [Int: Anchor<CGRect>] { [:] }

    static func reduce(value: inout [Int: Anchor<CGRect>], nextValue: () -> [Int: Anchor<CGRect>]) {
        value.merge(nextValue(), uniquingKeysWith: { _, new in new })
    }
}

struct DinoExpandedQuestionView: View {
    @Environment(\.dinoDemonstrationLayout) private var demonstrationLayout
    @Environment(\.dinoSearchResultsPreview) private var searchResultsPreview
    @Environment(\.dinoHighContrast) private var highContrast
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @ObservedObject var session: DinoSession
    @ObservedObject private var language = LanguageManager.shared
    @ObservedObject private var deviceHourFormat = DeviceHourFormat.shared
    let theme: ClockTheme
    let width: CGFloat
    let clockSize: CGFloat
    var isDemonstration = false
    var compactLayout = false
    var answerClockSize: CGFloat? = nil
    var wideLayout = false
    var availableHeight: CGFloat = 700
    var horizontalSequence = false
    var reminderAttempt = 0
    @State private var movingMinutes = false
    @State private var reminderProgress: CGFloat = 0
    private var q: ClockQuestion { session.question }
    private var code: String { language.effective.code }
    private var readsFullHour: Bool { q.kind == .read24Hour && language.effective.timeVocabulary.formalClockTime != nil }
    private var teaches24HourConversion: Bool { q.kind == .read24Hour && language.effective.teaches24HourConversion }
    private var duration: String { DinoTimeWords.duration(q.durationMinutes, language: code) }
    private var gameLayout: DinoGameLayout {
        DinoGameLayout(width: width, height: availableHeight, kind: q.kind, optionCount: q.responses.count)
    }
    private var lessonWidth: CGFloat { isDemonstration ? width : gameLayout.contextWidth }
    private var paired24HourExample: Bool { isDemonstration && q.kind == .read24Hour && demonstrationLayout.sideBySide }
    private var contextWidth: CGFloat {
        if paired24HourExample { return (width - gameLayout.spacing) / 2 }
        return isDemonstration ? lessonWidth : lessonWidth / gameLayout.contextMagnification
    }
    private var responseWidth: CGFloat { isDemonstration ? width : gameLayout.answerWidth }
    private var showsDayPartExplanation: Bool {
        q.kind == .dayPart && !isDemonstration && session.showsWorkedExplanation
    }
    private var hasContext: Bool {
        ![.advanceAnalog, .sayTime, .spokenTime].contains(q.kind) && (q.kind != .sortTimes || isDemonstration)
    }
    /// The lesson follows the player's chosen hour notation, including answer feedback.
    private func shownDigital(_ time: ClockTime) -> String {
        let _ = deviceHourFormat.notation
        return theme.digitalReading(time, languageCode: code, notation: readsFullHour || teaches24HourConversion ? .twentyFour : nil)
    }

    var body: some View {
        let _ = deviceHourFormat.notation
        DinoQuestionComposition(layout: gameLayout, hasContext: hasContext, fitsAvailableHeight: !isDemonstration,
                                sideBySide: paired24HourExample) { contextHeight in
            context(availableHeight: contextHeight)
        } answers: {
            switch q.kind {
            case .readDigital:
                if !isDemonstration { responses }
            case .spokenTime:
                if isDemonstration {
                    DinoTimeReadingClock(time: q.target, theme: theme, width: demonstrationLayout.spacious ? demonstrationLayout.readingWidth : min(440, width),
                                         faceSize: min(clockSize, width - 52), language: code, showsGuide: true)
                        .environment(\.dinoClockReadingAssistance, false)
                } else { responses }
            case .sortTimes: sorting
            case .sayTime:
                SpokenTimeQuestion(session: session, theme: theme, width: width, wordBankWidth: gameLayout.wordBankWidth,
                                   isDemonstration: isDemonstration, compact: compactLayout,
                                   wideLayout: wideLayout, availableHeight: availableHeight)
            case .advanceAnalog:
                if gameLayout.pairedClocks && !isDemonstration { pairedAnalogAdvance }
                else { analogAdvance }
            case .timeSequence:
                if !isDemonstration { responses }
            case .minutesBetween:
                if !isDemonstration { responses }
            case .flightArrival, .daySchedule:
                if !isDemonstration { responses }
            case .timeZone:
                if !isDemonstration { responses }
            case .dayPart:
                if isDemonstration {
                    demonstrationAnswer
                } else if gameLayout.spacious {
                    VStack(spacing: searchResultsPreview ? 26 : 16) {
                        responses
                        // Keep the answer buttons in place while the worked timeline appears.
                        dayPartExplanation
                            .opacity(showsDayPartExplanation ? 1 : 0)
                            .accessibilityHidden(!showsDayPartExplanation)
                            .allowsHitTesting(showsDayPartExplanation)
                    }
                } else {
                    responses
                }
            case .read24Hour:
                if isDemonstration {
                    if readsFullHour {
                        DigitalClock(time: q.target, theme: theme, fontSize: demonstrationLayout.spacious ? 52 : 38,
                                     showHandHints: true, notation: .twentyFour)
                            .accessibilityIdentifier("demo.24Hour.digital")
                    } else {
                        Dino24HourReadingClock(time: q.target, theme: theme,
                                               width: demonstrationLayout.spacious ? min(contextWidth, 440, max(280, availableHeight - 240)) : min(300, width))
                    }
                    Text(verbatim: responseText(q.expectedAnswer))
                        .font(.system(size: demonstrationLayout.spacious ? 28 : 20, weight: .bold, design: .rounded))
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityIdentifier("demo.answer")
                } else { responses }
            case .addTime, .subtractTime:
                if !isDemonstration { responses }
            case .trueFalse:
                responses
            default:
                if isDemonstration { demonstrationAnswer }
                else { responses }
            }
        }.frame(width: width).multilineTextAlignment(.center)
            // Reveal the worked timeline when the answer closes.
            .animation(reduceMotion ? nil : .easeInOut(duration: 0.45), value: showsDayPartExplanation)
    }

    @ViewBuilder private func context(availableHeight contextHeight: CGFloat?) -> some View {
        switch q.kind {
        case .readDigital:
                DinoTimeReadingClock(time: q.target, theme: theme,
                                     width: isDemonstration ? (demonstrationLayout.spacious ? demonstrationLayout.readingWidth : min(440, lessonWidth)) : lessonWidth,
                                     faceSize: min(clockSize, lessonWidth - 52), language: code,
                                     showsGuide: isDemonstration,
                                     showsSpokenHint: !isDemonstration && session.showsSpokenClockHints)
                    .environment(\.dinoClockReadingAssistance, false)
        case .read24Hour:
            DinoAfterNoonReadingClock(time: q.target, theme: theme, width: min(demonstrationLayout.spacious ? 600 : 420, contextWidth),
                                      showsHint: session.missedFirstAnswer && !isDemonstration,
                                      isDemonstration: isDemonstration, readsFullHour: readsFullHour,
                                      teaches24HourConversion: teaches24HourConversion)
        case .dayPart:
            VStack(spacing: 12) {
                DigitalClock(time: q.target, theme: theme, fontSize: gameLayout.spacious ? (searchResultsPreview ? 51 : 58) : 38)
                    .accessibilityIdentifier(isDemonstration ? "demo.targetClock" : "question.targetClock")
                if showsDayPartExplanation && !gameLayout.spacious {
                    dayPartExplanation
                        .transition(reduceMotion ? .identity : .opacity.combined(with: .offset(y: 8)))
                }
            }
            .padding(.vertical, searchResultsPreview ? 12 : 0)
        case .spokenTime:
            EmptyView()
        case .trueFalse:
            spokenReadingClock(q.target, identifier: isDemonstration ? "demo.targetClock" : "question.targetClock",
                               showsGuide: isDemonstration || session.showsSpokenClockHints)
        case .sortTimes:
            if isDemonstration {
                Text("dino.expanded.sameDay").font(.subheadline).multilineTextAlignment(.center)
                    .accessibilityIdentifier("demo.sort.hint")
            }
        case .timeSequence:
            timeSequence
        case .minutesBetween:
            if q.relatedTimes.count == 2 {
                DinoMinutesBetweenCard(start: q.relatedTimes[0], end: q.relatedTimes[1],
                                       minutes: q.durationMinutes, theme: theme, width: contextWidth,
                                       showsAnswer: isDemonstration || session.showsCorrectResponse,
                                       isDemonstration: isDemonstration, language: code,
                                       compact: compactLayout || (isDemonstration && width < 340),
                                       showsHint: isDemonstration || session.missedFirstAnswer)
            }
        case .timeZone:
            if let journey = q.timeZoneJourney, let referenceTime = q.relatedTimes.first {
                let mapWidth = min(contextWidth, 740)
                DinoTimeZoneLesson(journey: journey, referenceTime: referenceTime, answer: q.target,
                                   showsAnswer: isDemonstration || session.showsCorrectResponse,
                                   isDemonstration: isDemonstration, theme: theme,
                                   height: isDemonstration ? nil : gameLayout.timeZoneMapHeight(width: mapWidth, availableHeight: contextHeight),
                                   explainsLive: session.showsWorkedExplanation)
                    .frame(width: mapWidth)
            }
        case .addTime, .subtractTime:
            if let start = q.relatedTimes.first {
                DinoTimeArithmeticExplanation(
                    work: DinoClockArithmetic(start: start, durationMinutes: q.durationMinutes, adding: q.kind == .addTime),
                    theme: theme, language: code, width: contextWidth, clockFont: timeChangeClockFont,
                    prefix: isDemonstration ? "demo" : "question",
                    startIdentifier: isDemonstration ? "demo.targetClock" : "question.targetClock",
                    resultIdentifier: isDemonstration ? "demo.answer" : "question.timeArithmetic.result",
                    captionIdentifier: isDemonstration ? "demo.timeChange.difference" : "question.timeChange.difference",
                    explains: isDemonstration || session.missedFirstAnswer,
                    showsResult: isDemonstration || session.showsWorkedExplanation,
                    demonstrates: isDemonstration)
            }
        case .flightArrival:
            DinoFlightTicket(work: flightWork, showsWork: isDemonstration || session.showsWorkedExplanation,
                             showsTotal: isDemonstration || session.missedFirstAnswer,
                             language: code, width: contextWidth,
                             isDemonstration: isDemonstration, theme: theme, compactLayout: compactLayout)
        case .daySchedule:
            if let schedule = q.daySchedule {
                DinoTrainJourneyCard(schedule: schedule,
                                     showsAnswer: isDemonstration || session.showsCorrectResponse,
                                     countsTotal: isDemonstration || session.missedFirstAnswer,
                                     isDemonstration: isDemonstration, language: code, theme: theme,
                                     explainsLive: session.showsWorkedExplanation, width: contextWidth)
            }
        default:
            // SwiftUI can update an outgoing view after the shared session has advanced.
            EmptyView()
        }
    }

    private var timeChangeClockFont: CGFloat { isDemonstration ? (demonstrationLayout.spacious ? 48 : 32) : min(wideLayout ? 32 : 48, contextWidth * 0.14) }

    private func spokenReadingClock(_ time: ClockTime, identifier: String, showsGuide: Bool = true) -> some View {
        let envelope = clockSize * SpokenClockGuideLayout.extent(shape: theme.analogShape) * 2
        let size = min(showsGuide ? envelope : clockSize, lessonWidth - 24)
        return AnalogClock(time: time, theme: theme, size: size, spokenHintLanguage: showsGuide ? code : nil)
            .accessibilityIdentifier(identifier)
            .environment(\.dinoClockReadingAssistance, false)
    }

    private var flightWork: DinoFlightArrivalWork {
        DinoFlightArrivalWork(departure: q.relatedTimes[0], durationMinutes: q.durationMinutes,
                              offsetMinutes: q.offsetMinutes, arrival: q.target)
    }

    private var timeSequence: some View {
        let horizontal = horizontalSequence
        let layout = horizontal ? AnyLayout(HStackLayout(spacing: 12)) : AnyLayout(VStackLayout(spacing: isDemonstration ? 6 : 4))
        let cellWidth = (contextWidth - CGFloat(q.relatedTimes.count) * 48) / CGFloat(q.relatedTimes.count + 1)
        return layout {
            ForEach(Array(q.relatedTimes.enumerated()), id: \.offset) { index, time in
                DigitalClock(time: time, theme: theme, fontSize: sequenceClockFont)
                    .anchorPreference(key: SequenceClockAnchors.self, value: .bounds) { [index: $0] }
                    .frame(width: horizontal ? cellWidth : nil)
                    .accessibilityIdentifier("\(sequencePrefix).sequence.clock.\(index)")
                Image(systemName: horizontal ? "arrow.forward" : "arrow.down")
                    .font(.system(size: horizontal ? 22 : isDemonstration ? 17 : 15, weight: .bold))
                    .foregroundStyle(sequenceBlue)
                    .frame(width: horizontal ? 24 : nil)
                    .accessibilityIdentifier("\(sequencePrefix).sequence.arrow.\(index)")
            }
            Group {
                if isDemonstration {
                    DigitalClock(time: q.target, theme: theme, fontSize: sequenceClockFont)
                        .accessibilityIdentifier("demo.answer")
                } else {
                    Text("?").font(.system(size: sequenceClockFont, weight: .heavy, design: .rounded))
                        .accessibilityIdentifier("question.sequence.unknown")
                }
            }
            .anchorPreference(key: SequenceClockAnchors.self, value: .bounds) { [q.relatedTimes.count: $0] }
            .frame(width: horizontal ? cellWidth : nil)
        }
        .frame(maxWidth: .infinity)
        .overlayPreferenceValue(SequenceClockAnchors.self) { anchors in
            if showsSequenceHints {
                GeometryReader { geometry in
                    // Side jumps never shift the clocks. The question mark stays without an arc.
                    let count = isDemonstration ? q.relatedTimes.count + 1 : q.relatedTimes.count
                    SequencePatternArcs(frames: (0..<count).compactMap { anchors[$0].map { geometry[$0] } },
                                        label: "\(q.durationMinutes < 0 ? "−" : "+")\(DinoTimeWords.duration(abs(q.durationMinutes), language: code))",
                                        prefix: sequencePrefix, width: geometry.size.width,
                                        horizontal: horizontal, later: q.durationMinutes >= 0)
                        .environment(\.layoutDirection, .leftToRight)
                }.allowsHitTesting(false)
            }
        }
        .padding(.top, horizontal && showsSequenceHints ? 56 : 0)
    }

    private var showsSequenceHints: Bool { isDemonstration || session.missedFirstAnswer }
    private var sequenceBlue: Color { DinoStyle.ink }
    private var sequencePrefix: String { isDemonstration ? "demo" : "question" }
    private var sequenceClockFont: CGFloat {
        if horizontalSequence {
            let cell = (contextWidth - CGFloat(q.relatedTimes.count) * 48) / CGFloat(q.relatedTimes.count + 1)
            return min(48, cell / 4)
        }
        return isDemonstration ? 30 : min(compactLayout ? 27 : gameLayout.spacious ? 50 : width >= 600 ? 38 : 32, lessonWidth * 0.10)
    }

    private func timeCard(_ time: ClockTime, title: String) -> some View {
        VStack(spacing: 8) {
            Text(LocalizedStringKey(title)).font(.system(size: 13, weight: .bold, design: .rounded))
            DigitalClock(time: time, theme: theme, fontSize: width < 340 ? 25 : 30)
        }
    }

    private var demonstrationAnswer: some View {
        VStack(spacing: q.kind == .dayPart ? 10 : 14) {
            Image(systemName: "arrow.down").font(.system(size: 22, weight: .bold))
                .foregroundStyle(DinoTimeDirection.color(later: q.kind != .subtractTime, highContrast: highContrast)).accessibilityHidden(true)
            if q.kind == .dayPart {
                DinoDayPartLine(time: q.target, width: width, schedule: session.dayPartSchedule)
            } else {
                Group {
                    if q.kind == .spokenTime {
                        AnalogClock(time: q.target, theme: theme, size: min(170, width))
                    } else if case .time(let time) = q.expectedAnswer,
                              ![.readDigital, .read24Hour].contains(q.kind) {
                        DigitalClock(time: time, theme: theme, fontSize: timeChangeClockFont)
                            .accessibilityElement(children: .ignore)
                            .accessibilityLabel(Text(verbatim: shownDigital(time)))
                    } else {
                        Text(verbatim: responseText(q.expectedAnswer))
                            .font(.system(size: 24, weight: .bold, design: .rounded))
                            .multilineTextAlignment(.center)
                            .fixedSize(horizontal: false, vertical: true)
                            // Reserve four lines so refreshing a longer 24-hour answer
                            // cannot move the action buttons or recenter the example card.
                            .frame(height: q.kind == .read24Hour ? 120 : nil)
                    }
                }.accessibilityIdentifier("demo.answer")
            }
        }.frame(maxWidth: .infinity)
    }

    private var dayPartExplanation: some View {
        DinoDayPartLine(time: q.target, width: contextWidth, isDemonstration: false,
                        schedule: session.dayPartSchedule)
    }

    private var responses: some View {
        let columns = gameLayout.answerColumns()
        let spacing = gameLayout.spacing
        let cellWidth = (responseWidth - CGFloat(columns - 1) * spacing) / CGFloat(columns)
        let sequence = q.kind == .timeSequence
        let readsTimeInWords = [.readDigital, .read24Hour].contains(q.kind)
        let fontSize: CGFloat = gameLayout.spacious ? (readsTimeInWords && !searchResultsPreview ? 27 : 32) : 17
        let sideInset: CGFloat = searchResultsPreview && q.kind == .readDigital ? 18 : 12
        let layout = DinoAnswerTextLayout(titles: q.responses.map(responseTitle), width: cellWidth - 2 * sideInset,
                                         fontSize: fontSize)
        let titleLines = layout.titles.map { $0.components(separatedBy: "\n").count }.max() ?? 1
        let minimumHeight: CGFloat = q.kind == .timeZone && !isDemonstration ? gameLayout.timeZoneAnswerHeight
            : gameLayout.spacious ? 106 : sequence ? 80 : q.kind == .minutesBetween && compactLayout ? 62 : 74
        return LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: spacing), count: columns), spacing: spacing) {
            ForEach(Array(q.responses.enumerated()), id: \.offset) { index, response in
                let correct = (isDemonstration || session.showsCorrectResponse) && response == q.expectedAnswer
                let wrong = session.hasFeedback && session.rejectedResponses.contains(response)
                let verdict = correct ? L(key: "dino.expanded.true") : wrong ? L(key: "dino.expanded.false") : ""
                let reading: String = {
                    if q.kind == .spokenTime, session.showsSpokenClockHints, case .time(let time) = response {
                        return DinoTimeWords.time(time, language: code)
                    }
                    return ""
                }()
                Button {
                    withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.3)) {
                        session.submit(response)
                    }
                } label: {
                    Group {
                        if q.kind == .spokenTime, case .time(let time) = response {
                            DinoSpokenAnswerClock(time: time, theme: theme, language: code,
                                                  faceSize: min(answerClockSize ?? (width >= 600 ? 184 : 125), cellWidth - 24),
                                                  width: cellWidth - 24, showsGuide: session.showsSpokenClockHints)
                                .allowsHitTesting(false)
                                .accessibilityElement(children: .ignore)
                                .accessibilityLabel(Text(verbatim: wrong ? DinoTimeWords.time(time, language: code) : shownDigital(time)))
                        } else if [.readDigital, .read24Hour].contains(q.kind), case .time(let time) = response {
                            timeReadingResponse(time, wrong: wrong, title: layout.titles[index], fontSize: layout.fontSize,
                                                titleLines: titleLines)
                        } else {
                            Text(verbatim: layout.titles[index])
                                .font(.system(size: layout.fontSize, weight: .bold, design: .rounded)).multilineTextAlignment(.center)
                                .fixedSize(horizontal: false, vertical: true)
                                .accessibilityLabel(Text(verbatim: responseText(response)))
                        }
                    }.padding(.horizontal, sideInset)
                        .padding(.vertical, 12)
                        .frame(maxWidth: .infinity, minHeight: minimumHeight)
                        .modifier(ClockAnswerOutline(visible: correct || wrong, correct: correct))
                        .background(.white, in: RoundedRectangle(cornerRadius: 22))
                        .modifier(AnswerCornerVerdict(correct: q.kind != .readDigital && (correct || wrong) ? correct : nil,
                                                      cardWidth: cellWidth))
                }.buttonStyle(DinoAnswerButtonStyle(playsSelectSound: false)).disabled(isDemonstration || !session.responseIsEnabled(response))
                    .appPreviewAnswerTarget(index)
                    .accessibilityIdentifier("\(isDemonstration ? "demo" : "question").option.\(index)")
                    .accessibilityValue(Text(verbatim: [verdict, reading].filter { !$0.isEmpty }.joined(separator: ", ")))
            }
        }.frame(width: responseWidth).id("question.answers").questionAnswerFocus()
            .environment(\.dinoClockReadingAssistance, false)
    }

    private func responseTitle(_ response: ClockAnswer) -> String {
        if q.kind == .read24Hour && readsFullHour { return responseText(response) }
        if [.readDigital, .read24Hour].contains(q.kind), case .time(let time) = response {
            return DinoTimeWords.time(time, language: code)
        }
        return responseText(response)
    }

    @ViewBuilder private func timeReadingResponse(_ time: ClockTime, wrong: Bool, title: String, fontSize: CGFloat, titleLines: Int) -> some View {
        let description = responseText(.time(time))
        let content = VStack(spacing: 4) {
            Text(verbatim: title)
                .font(.system(size: fontSize, weight: .bold, design: .rounded))
                .multilineTextAlignment(.center)
                .lineLimit(nil)
                .fixedSize(horizontal: false, vertical: true)
                .frame(minHeight: fontSize * 1.25 * CGFloat(titleLines), alignment: .bottom)
            if q.kind == .read24Hour && !readsFullHour { dayPartDescription(time).frame(height: 38) }
        }
        if q.kind == .readDigital {
            content.foregroundStyle(DinoStyle.ink)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(Text(verbatim: description))
        } else {
            AnswerTimeExplanation(time: time, theme: theme, visible: wrong,
                                  fontSize: gameLayout.spacious ? gameLayout.answerReadoutFont : min(24, width * 0.065),
                                  notation: readsFullHour ? .twentyFour : nil, content: content)
            .foregroundStyle(DinoStyle.ink)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(Text(verbatim: wrong && q.kind == .read24Hour ? "\(description), \(shownDigital(time))" : description))
        }
    }

    private func dayPartDescription(_ time: ClockTime) -> some View {
        Label {
            Text(verbatim: DinoTimeWords.dayPartSuffix(time, language: code, schedule: session.dayPartSchedule))
                .fixedSize(horizontal: false, vertical: true)
        } icon: {
            Image(systemName: DinoDayPart(hour: time.hour, schedule: session.dayPartSchedule).symbol)
        }
            .font(.system(size: gameLayout.spacious ? 18 : 13, weight: .semibold, design: .rounded))
            .foregroundStyle(highContrast ? DinoStyle.ink : DinoStyle.muted)
            .multilineTextAlignment(.center)
            .padding(.horizontal, 10).padding(.vertical, 5)
            .background(DinoStyle.paper, in: RoundedRectangle(cornerRadius: 12))
    }

    private func responseText(_ response: ClockAnswer) -> String {
        switch response {
        case .time(let time):
            if [.readDigital, .read24Hour].contains(q.kind) {
                return q.kind == .read24Hour
                    ? DinoTimeWords.digitalTimeInWords(time, language: code, dayPart: true, schedule: session.dayPartSchedule)
                    : DinoTimeWords.time(time, language: code)
            }
            return shownDigital(time)
        case .duration(let minutes):
            return q.kind == .minutesBetween ? DinoTimeWords.minutes(minutes, language: code)
                : DinoTimeWords.duration(minutes, language: code)
        case .truth(let value): return L(key: value ? "dino.expanded.true" : "dino.expanded.false")
        case .dayPart(let part): return L(key: part.titleKey)
        case .ordering(let times), .pairs(let times): return times.map(shownDigital).joined(separator: " → ")
        case .spoken(let spoken): return q.spokenPrompt?.phrase(for: spoken) ?? ""
        }
    }

    private var sorting: some View {
        let columns = gameLayout.answerColumns()
        let spacing = gameLayout.spacing
        let cellWidth = (width - CGFloat(columns - 1) * spacing) / CGFloat(columns)
        let highlightsMissingClocks = reminderAttempt > 0 && !session.hasFeedback && !isDemonstration
        return VStack(spacing: 12) {
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: spacing), count: columns), spacing: spacing) {
                ForEach(Array(q.options.enumerated()), id: \.offset) { index, time in
                    let position = session.selectedOrder.firstIndex(of: time)
                    let wrongPosition = session.hasFeedback && position.map { !sortPositionIsCorrect($0, time: time) } == true
                    Button {
                        if let position { session.selectedOrder.remove(at: position) }
                        else { session.selectedOrder.append(time) }
                    } label: {
                        let clockSize = min(answerClockSize ?? (width >= 600 ? 164 : 96), cellWidth - 24)
                        let badge: CGFloat = 26
                        // Center the number in the open corner beside a round face.
                        let badgeInset = clockSize * 0.105 - badge / 2
                        VStack(spacing: 8) {
                            AnalogClock(time: time, theme: theme, size: clockSize).allowsHitTesting(false)
                                .overlay(alignment: .topLeading) {
                                    if let position {
                                        Text(position + 1, format: .number)
                                            .font(.system(size: 14, weight: .heavy, design: .rounded))
                                            .foregroundStyle(DinoStyle.ink)
                                            .frame(width: badge, height: badge)
                                            .background(wrongPosition ? DinoStyle.orange : DinoStyle.green, in: Circle())
                                            .overlay(Circle().strokeBorder(.white, lineWidth: 2))
                                            .offset(x: badgeInset, y: badgeInset)
                                            .accessibilityHidden(true)
                                    }
                                }
                            Text(verbatim: shownDigital(time)).font(.system(size: gameLayout.spacious ? gameLayout.answerReadoutFont : 17, weight: .bold, design: .rounded)).monospacedDigit()
                        }.padding(12).frame(maxWidth: .infinity).background(.white, in: RoundedRectangle(cornerRadius: 22))
                            .overlay(RoundedRectangle(cornerRadius: 22).stroke(position == nil ? .clear : wrongPosition ? DinoStyle.deepOrange : DinoStyle.deepGreen, lineWidth: 3))
                            .modifier(MissingClockReminder(visible: highlightsMissingClocks && position == nil,
                                                           progress: position == nil ? reminderProgress : 0, cornerRadius: 22))
                    }.buttonStyle(DinoAnswerButtonStyle()).disabled(session.hasFeedback || isDemonstration)
                        .accessibilityIdentifier("\(isDemonstration ? "demo" : "question").sort.\(index)")
                        .accessibilityValue(Text(verbatim: position.map {
                            let number = String($0 + 1)
                            return session.hasFeedback ? "\(number), \(L(key: wrongPosition ? "dino.expanded.false" : "dino.expanded.true"))" : number
                        } ?? (highlightsMissingClocks ? L(key: DinoAnswerRequirement.selectClocks.rawValue) : "")))
                }
            }.id("question.answers")
                .environment(\.dinoClockReadingAssistance, false)
            let slots = gameLayout.horizontal ? AnyLayout(HStackLayout(spacing: 12)) : AnyLayout(VStackLayout(spacing: 12))
            slots {
                sortAnswerSlot(correct: false)
                if !isDemonstration { sortAnswerSlot(correct: true) }
            }
            .questionAnswerFocus()
        }
        .task(id: reminderAttempt) {
            guard highlightsMissingClocks else { return }
            withAnimation(reduceMotion ? nil : .easeOut(duration: 0.55)) {
                reminderProgress += 1
            }
        }
    }

    private func sortPositionIsCorrect(_ position: Int, time: ClockTime) -> Bool {
        guard case .ordering(let order) = q.expectedAnswer, order.indices.contains(position) else { return false }
        return order[position] == time
    }

    /// Measure a complete sequence before the first tap, including wrapped lines.
    /// The draft and correction then fill their own slots without moving Confirm.
    private func sortAnswerSlot(correct: Bool) -> some View {
        let revealed = correct ? session.hasFeedback && !session.correctFeedback : !session.selectedOrder.isEmpty
        let text = correct ? responseText(q.expectedAnswer) : session.selectedOrder.map(shownDigital).joined(separator: " → ")
        return Text(verbatim: responseText(q.expectedAnswer))
            .hidden()
            .overlay {
                Text(verbatim: text)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .opacity(revealed ? 1 : 0)
                    .accessibilityHidden(!revealed)
                    .accessibilityIdentifier(correct ? "question.sort.correct" : isDemonstration ? "demo.answer" : "question.sort.selection")
            }
            .font(.system(size: 15, weight: .bold, design: .rounded))
            .monospacedDigit().multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity)
            .padding(gameLayout.horizontal ? 8 : 12)
            .modifier(ClockAnswerOutline(visible: revealed && (correct || session.hasFeedback), correct: correct || session.correctFeedback))
    }

    private var advanceComparing: Bool { session.hasFeedback && !session.correctFeedback }
    private var analogHandStep: Int { DinoPracticeTime.analogHandStep(session.minuteStep) }

    private var playFace: CGFloat { min(clockSize, width - 16) }
    private var advanceWidth: CGFloat { width }

    private var pairedAnalogAdvance: some View {
        let face = min(clockSize, width * 0.38 - 24)
        let start = DinoAnalogAdvanceExample.face(q.relatedTimes[0])
        let target = DinoAnalogAdvanceExample.face(q.target)
        return VStack(spacing: 12) {
        DinoClockSettingColumns(width: width, stageHeight: face + 20) {
            VStack(spacing: 8) {
                DinoFeedbackReplacement(revealed: advanceComparing) {
                    AnalogClock(time: start, theme: theme, size: face)
                        .accessibilityIdentifier("question.startClock")
                } correction: {
                    AnalogClock(time: target, theme: theme, size: face).padding(10)
                        .modifier(ClockAnswerOutline(visible: true, correct: true))
                        .accessibilityIdentifier("question.correctClock")
                }
                Text(verbatim: "+\(duration)")
                    .font(.system(size: 15, weight: .bold, design: .rounded))
                    .foregroundStyle(session.hasFeedback ? DinoTimeDirection.color(later: true, highContrast: highContrast) : DinoStyle.ink)
                    .padding(.horizontal, 10).padding(.vertical, 5)
                    .background(session.hasFeedback ? DinoTimeDirection.background(later: true, highContrast: highContrast) : DinoStyle.ink.opacity(0.08), in: Capsule())
                    .accessibilityIdentifier("question.advance.difference")
                if advanceComparing {
                    HStack(spacing: 8) {
                        DigitalClock(time: start, theme: theme, fontSize: 18)
                        Image(systemName: "arrow.right")
                        DigitalClock(time: target, theme: theme, fontSize: 18)
                    }
                }
            }
        } input: {
                AnalogClock(time: session.attempt.submittedAnswer ?? session.inputTime, theme: theme, size: face,
                            onHourChange: session.hasFeedback ? nil : { session.inputHour = $0 },
                            onMinuteChange: session.hasFeedback || !session.allowsMinutes ? nil : { session.setInputTime($0) },
                            minuteStep: analogHandStep, adjustingMinutes: movingMinutes,
                            onHandSelection: session.hasFeedback ? nil : { movingMinutes = $0 })
                    .padding(10)
                    .modifier(ClockAnswerOutline(visible: session.hasFeedback, correct: session.correctFeedback))
                    .accessibilityIdentifier("question.analogControl")
        }
        DinoAnalogClockControls(adjustingMinutes: $movingMinutes, allowsMinutes: session.allowsMinutes,
                                minuteStep: analogHandStep, horizontalLayout: gameLayout.horizontalControls, adjust: adjust)
            .frame(width: min(width, gameLayout.horizontalControls ? 520 : 280))
            .modifier(AnswerControlVisibility(session: session, reduceMotion: reduceMotion))
        }
        .id("question.answers").questionAnswerFocus()
        .animation(reduceMotion ? nil : .easeInOut(duration: 0.25), value: advanceComparing)
    }

    private var analogAdvance: some View {
        let hourChange: ((Int) -> Void)? = session.hasFeedback ? nil : { session.inputHour = $0 }
        let minuteChange: ((ClockTime) -> Void)? = session.hasFeedback || !session.allowsMinutes ? nil : { session.setInputTime($0) }
        let shown = session.attempt.submittedAnswer ?? session.inputTime
        let arrangement = AnyLayout(VStackLayout(spacing: 12))
        return arrangement {
            DinoAnalogAdvanceLayout(start: DinoAnalogAdvanceExample.face(q.relatedTimes[0]), theme: theme,
                                    durationMinutes: q.durationMinutes, language: code, playSize: playFace,
                                    showsAnswer: session.hasFeedback,
                                    resultOffset: advanceComparing ? advanceResultOffset : 0,
                                    resultTopInset: advanceComparing ? (advanceStageHeight - (playFace + 8) * advanceComparisonScale) / 2 : 0,
                                    enteredMinutes: advanceComparing ? DinoAnalogAdvanceExample.enteredMinutes(from: q.relatedTimes[0], to: shown) : nil) {
                ZStack {
                    AnalogClock(time: shown, theme: theme, size: playFace,
                                onHourChange: hourChange, onMinuteChange: minuteChange, minuteStep: analogHandStep,
                                adjustingMinutes: movingMinutes,
                                onHandSelection: session.hasFeedback ? nil : { movingMinutes = $0 })
                        .padding(4)
                        .modifier(ClockAnswerOutline(visible: session.hasFeedback, correct: session.correctFeedback))
                        .modifier(AnswerCornerVerdict(correct: advanceComparing ? false : nil,
                                                      cardWidth: playFace + 8, compactRim: 0))
                        .scaleEffect(advanceComparing ? advanceComparisonScale : 1)
                        .offset(x: advanceComparing ? -advanceResultOffset : 0)
                        .accessibilityElement(children: .ignore)
                        .accessibilityLabel(Text(verbatim: DinoTimeWords.digitalDuration(shown.minutesOfDay, language: code)))
                        .accessibilityIdentifier("question.analogControl")
                    AnalogClock(time: DinoAnalogAdvanceExample.face(q.target), theme: theme, size: playFace)
                        .padding(4)
                        .modifier(ClockAnswerOutline(visible: true, correct: true))
                        .modifier(AnswerCornerVerdict(correct: true, cardWidth: playFace + 8, compactRim: 0))
                        .accessibilityElement(children: .ignore)
                        .accessibilityLabel(DinoTimeWords.digitalDuration(DinoAnalogAdvanceExample.face(q.target).minutesOfDay, language: code))
                        .scaleEffect(advanceComparisonScale * (advanceComparing || reduceMotion ? 1 : 0.94))
                        .offset(x: advanceResultOffset)
                        .opacity(advanceComparing ? 1 : 0)
                        .accessibilityHidden(!advanceComparing).allowsHitTesting(false)
                        .accessibilityIdentifier("question.correctClock")
                        .animation(reduceMotion ? nil : .easeOut(duration: 0.16).delay(0.2), value: advanceComparing)
                }
                .frame(width: advanceWidth, height: advanceStageHeight)
            }
            .frame(width: advanceWidth)
            .animation(reduceMotion ? nil : .easeInOut(duration: 0.3), value: advanceComparing)
            .questionAnswerFocus()
            let horizontalControls = gameLayout.spacious && wideLayout && session.allowsMinutes
            DinoAnalogClockControls(adjustingMinutes: $movingMinutes, allowsMinutes: session.allowsMinutes,
                                    minuteStep: analogHandStep, horizontalLayout: horizontalControls, adjust: adjust)
                .frame(width: min(horizontalControls ? 520 : 320, width))
                .modifier(AnswerControlVisibility(session: session, reduceMotion: reduceMotion))
        }.id("question.answers")
    }

    /// The player's clock slides left and the correct face appears on the right, below their matching arrows.
    private var advanceComparisonScale: CGFloat {
        let slot = max(0, (advanceWidth - advanceClockGap - 12) / 2)
        return min(1, slot / (playFace + 8))
    }
    private var advanceClockGap: CGFloat { 20 }
    private var advanceResultOffset: CGFloat {
        ((playFace + 8) * advanceComparisonScale + advanceClockGap) / 2
    }
    private var advanceStageHeight: CGFloat { playFace + 8 }

    private func adjust(_ direction: Int) {
        guard !session.hasFeedback else { return }
        if movingMinutes { session.adjustInputMinutes(by: direction * analogHandStep) }
        else { session.inputHour = ClockTime.shiftedHour(session.inputHour, by: direction) }
    }
}

/// Start clock above the clock the player turns, at half its size, joined by the duration.
struct DinoAnalogAdvanceLayout<Play: View>: View {
    let start: ClockTime
    let theme: ClockTheme
    let durationMinutes: Int
    let language: String
    let playSize: CGFloat
    var showsAnswer = false
    var resultOffset: CGFloat = 0
    var resultTopInset: CGFloat = 0
    var enteredMinutes: Int? = nil
    var prefix = "question"
    var startIdentifier = "question.startClock"
    @ViewBuilder var play: () -> Play

    var body: some View {
        VStack(spacing: 0) {
            AnalogClock(time: start, theme: theme, size: playSize * 0.5)
                .accessibilityIdentifier(startIdentifier)
            DinoAdvanceDifference(minutes: durationMinutes, language: language, prefix: prefix,
                                  showsAnswer: showsAnswer,
                                  resultOffset: resultOffset, resultTopInset: resultTopInset,
                                  enteredMinutes: enteredMinutes)
            play()
        }
        .frame(maxWidth: .infinity)
    }
}

struct DinoAdvanceDifference: View {
    @Environment(\.dinoHighContrast) private var highContrast
    let minutes: Int
    let language: String
    var prefix = "question"
    var showsAnswer = false
    /// Added time sits to the right of the centered arrow. Removed time sits to the left.
    var subtracting = false
    var resultOffset: CGFloat = 0
    var resultTopInset: CGFloat = 0
    var enteredMinutes: Int? = nil

    private var labelRise: CGFloat { resultOffset == 0 ? 0 : max(0, 30 - resultTopInset) }

    var body: some View {
        let combined = minutes / 60 > 0 && minutes % 60 > 0
        let ink = showsAnswer ? DinoTimeDirection.color(later: !subtracting, highContrast: highContrast) : DinoStyle.ink
        let fill = showsAnswer ? DinoTimeDirection.tint(later: !subtracting) : DinoStyle.ink
        let duration = "\(subtracting ? "−" : "+")\(DinoTimeWords.duration(minutes, language: language))"
        // Both branches start below the prompt clock. Their mirrored labels stay above the shafts.
        HStack(spacing: 8) {
            Color.clear.frame(maxWidth: .infinity)
                .overlay(alignment: .trailing) {
                    if let enteredMinutes {
                        let entered = "\(enteredMinutes < 0 ? "−" : "+")\(DinoTimeWords.duration(abs(enteredMinutes), language: language))"
                        durationLabel(entered, combined: abs(enteredMinutes) >= 60 && !enteredMinutes.isMultiple(of: 60),
                                      ink: DinoStyle.wrong(highContrast), fill: DinoStyle.orange)
                            .padding(.trailing, resultOffset / 2)
                            .offset(y: -labelRise)
                            .accessibilityLabel(Text(verbatim: entered))
                            .accessibilityIdentifier("\(prefix).advance.entered")
                    } else if subtracting {
                        durationLabel(duration, combined: combined, ink: ink, fill: fill)
                            .accessibilityIdentifier("\(prefix).advance.difference")
                    }
                }
            Color.clear.frame(width: 18, height: 24)
            Color.clear.frame(maxWidth: .infinity)
                .overlay(alignment: .leading) {
                    if !subtracting {
                        durationLabel(duration, combined: combined, ink: ink, fill: fill)
                            .padding(.leading, resultOffset / 2)
                            .offset(y: -labelRise)
                            .accessibilityIdentifier("\(prefix).advance.difference")
                    }
                }
        }
        .padding(.vertical, 2)
        .background {
            DinoAdvanceArrow(horizontalOffset: resultOffset, extraHeight: resultTopInset)
                .stroke(ink,
                        style: StrokeStyle(lineWidth: 2.25, lineCap: .round, lineJoin: .round))
                .accessibilityHidden(true)
            DinoAdvanceArrow(horizontalOffset: -resultOffset, extraHeight: resultTopInset)
                .stroke(DinoStyle.wrong(highContrast), style: StrokeStyle(lineWidth: 2.25, lineCap: .round, lineJoin: .round))
                .opacity(enteredMinutes == nil ? 0 : 1)
                .accessibilityHidden(true)
        }
    }

    private func durationLabel(_ duration: String, combined: Bool, ink: Color, fill: Color) -> some View {
        Text(verbatim: duration)
            .font(.system(size: combined ? 13 : 15, weight: .heavy, design: .rounded))
            .lineLimit(1)
            .minimumScaleFactor(0.65)
            .foregroundStyle(ink)
            .padding(.horizontal, 9)
            .padding(.vertical, 3)
            .background(fill.opacity(highContrast ? 0.45 : 0.28), in: Capsule())
            .overlay(Capsule().strokeBorder(ink.opacity(highContrast ? 1 : 0.4), lineWidth: highContrast ? 2 : 1.25))
            .fixedSize(horizontal: resultOffset == 0, vertical: true)
    }
}

/// Extend and turn the existing connector along with the clock it points to.
private struct DinoAdvanceArrow: Shape {
    var horizontalOffset: CGFloat
    var extraHeight: CGFloat

    var animatableData: AnimatablePair<CGFloat, CGFloat> {
        get { AnimatablePair(horizontalOffset, extraHeight) }
        set { horizontalOffset = newValue.first; extraHeight = newValue.second }
    }

    func path(in rect: CGRect) -> Path {
        let start = CGPoint(x: rect.midX, y: 4)
        let end = CGPoint(x: rect.midX + horizontalOffset, y: rect.maxY - 4 + extraHeight)
        let dx = end.x - start.x
        let dy = end.y - start.y
        let length = max(1, hypot(dx, dy))
        let ux = dx / length
        let uy = dy / length
        return Path { path in
            path.move(to: start)
            path.addLine(to: end)
            path.move(to: CGPoint(x: end.x - ux * 7 - uy * 5, y: end.y - uy * 7 + ux * 5))
            path.addLine(to: end)
            path.addLine(to: CGPoint(x: end.x - ux * 7 + uy * 5, y: end.y - uy * 7 - ux * 5))
        }
    }
}

/// Keep clock-setting buttons in place; their styles supply opaque disabled colors.
struct AnswerControlVisibility: ViewModifier {
    @ObservedObject var session: DinoSession
    var reduceMotion: Bool

    func body(content: Content) -> some View {
        content
            .disabled(session.hasFeedback)
            .animation(reduceMotion ? nil : .easeOut(duration: 0.18), value: session.hasFeedback)
    }
}

/// Jumps sit beside the clocks. Only the last curve ends in a triangle on its endpoint.
private struct SequencePatternArcs: View {
    @Environment(\.dinoHighContrast) private var highContrast
    let frames: [CGRect]
    let label: String
    let prefix: String
    let width: CGFloat
    var horizontal = false
    var later = true

    private var blue: Color { DinoStyle.ink }
    private var differenceInk: Color { DinoTimeDirection.color(later: later, highContrast: highContrast) }

    var body: some View {
        let points = frames.map { horizontal ? CGPoint(x: $0.midX, y: $0.minY - 1) : CGPoint(x: $0.maxX + 1, y: $0.midY) }
        ZStack(alignment: .topLeading) {
            ForEach(0..<max(points.count - 1, 0), id: \.self) { index in
                if horizontal {
                    horizontalArc(from: points[index], to: points[index + 1],
                                  pointed: index == points.count - 2, index: index)
                } else {
                    arc(from: points[index], to: points[index + 1],
                        pointed: index == points.count - 2, index: index)
                }
            }
        }
    }

    private func horizontalArc(from start: CGPoint, to end: CGPoint, pointed: Bool, index: Int) -> some View {
        let outerY = min(start.y, end.y) - 26
        let baseY = end.y - (pointed ? 9 : 0)
        return ZStack(alignment: .topLeading) {
            Path { path in
                path.move(to: start)
                path.addCurve(to: CGPoint(x: end.x, y: baseY),
                              control1: CGPoint(x: start.x, y: outerY),
                              control2: CGPoint(x: end.x, y: outerY))
            }
            .stroke(blue, style: StrokeStyle(lineWidth: 2.25, lineCap: pointed ? .butt : .round))
            if pointed {
                Path { path in
                    path.move(to: end)
                    path.addLine(to: CGPoint(x: end.x - 4.5, y: baseY))
                    path.addLine(to: CGPoint(x: end.x + 4.5, y: baseY))
                    path.closeSubpath()
                }.fill(blue)
            }
            Text(verbatim: label)
                .font(.system(size: 15, weight: .heavy, design: .rounded))
                .foregroundStyle(differenceInk)
                .lineLimit(1)
                .padding(.horizontal, 7).padding(.vertical, 3)
                .background(DinoTimeDirection.background(later: later, highContrast: highContrast), in: Capsule())
                .overlay(Capsule().stroke(differenceInk.opacity(highContrast ? 1 : 0.35), lineWidth: highContrast ? 2 : 1))
                .fixedSize()
                .position(x: (start.x + end.x) / 2, y: outerY - 12)
                .accessibilityHidden(prefix == "demo")
                .accessibilityIdentifier("\(prefix).sequence.step.\(index)")
        }
    }

    private func arc(from start: CGPoint, to end: CGPoint, pointed: Bool, index: Int) -> some View {
        // Fit the guide into the right margin; the clock column stays on the centerline.
        let clockEdge = max(start.x, end.x)
        let outerX = clockEdge + min(22, max(10, (width - clockEdge) * 0.2))
        let labelX = outerX + 4
        let labelWidth = max(1, width - labelX - 16)
        let labelPadding: CGFloat = 8
        let baseX = end.x + (pointed ? 9 : 0)
        let lineEnd = CGPoint(x: baseX, y: end.y)
        return ZStack(alignment: .topLeading) {
            Path { path in
                path.move(to: start)
                path.addCurve(to: lineEnd,
                              control1: CGPoint(x: outerX, y: start.y),
                              control2: CGPoint(x: outerX, y: lineEnd.y))
            }
            .stroke(blue, style: StrokeStyle(lineWidth: 2.25, lineCap: pointed ? .butt : .round))
            if pointed {
                Path { path in
                    path.move(to: end)
                    path.addLine(to: CGPoint(x: baseX, y: end.y - 4.5))
                    path.addLine(to: CGPoint(x: baseX, y: end.y + 4.5))
                    path.closeSubpath()
                }.fill(blue)
            }
            Text(verbatim: label)
                .font(.system(size: min(12, max(9, (labelWidth - 2 * labelPadding) * 0.15)), weight: .heavy, design: .rounded))
                .foregroundStyle(differenceInk)
                .lineLimit(1)
                .minimumScaleFactor(0.5)
                .padding(.horizontal, labelPadding)
                .padding(.vertical, 3)
                .background(DinoTimeDirection.background(later: later, highContrast: highContrast), in: Capsule())
                .overlay(Capsule().stroke(differenceInk.opacity(highContrast ? 1 : 0.35), lineWidth: highContrast ? 2 : 1))
                .fixedSize(horizontal: false, vertical: true)
                .frame(width: labelWidth, alignment: .leading)
                .offset(x: labelX, y: (start.y + end.y) / 2 - 12)
                .accessibilityHidden(prefix == "demo")
                .accessibilityIdentifier("\(prefix).sequence.step.\(index)")
        }
    }
}

/// Vertical journey: departure, two trains, the transfer between them, and the arrival to find.
private struct DinoTrainJourneyCard: View {
    @Environment(\.dinoDemonstrationLayout) private var demonstrationLayout
    @Environment(\.dinoHighContrast) private var highContrast
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let schedule: DinoDaySchedule
    let showsAnswer: Bool
    let countsTotal: Bool
    let isDemonstration: Bool
    let language: String
    let theme: ClockTheme
    let explainsLive: Bool
    let width: CGFloat
    /// Examples are born with the total already open, so refreshing one does not replay the reveal.
    @State private var showsTotal: Bool
    @State private var appliedMinutes = 0
    @State private var replayCount = 0
    @State private var arrivalCompletion = 0
    private var prefix: String { isDemonstration ? "demo" : "question" }
    private var playsArrival: Bool { isDemonstration || explainsLive }
    private var compactColumns: Bool { width < 340 || (twelveHourClock && width < 384) }
    private var twelveHourClock: Bool { theme.resolvedHourNotation() == .twelve }
    private var stackedRows: Bool { width < 300 || (twelveHourClock && width < 340) }
    private var durationFont: CGFloat { demonstrationLayout.spacious ? 20 : compactColumns ? 12 : 14 }
    private var titleFont: CGFloat { demonstrationLayout.spacious ? 22 : compactColumns ? 12 : 15 }
    private var columnScale: CGFloat { durationFont / 14 }
    private var valueSpacing: CGFloat { demonstrationLayout.spacious ? 14 : compactColumns ? 6 : 8 }
    private var clockColumnWidth: CGFloat { (twelveHourClock ? (compactColumns ? 78 : 90) : (compactColumns ? 56 : 64)) * (demonstrationLayout.spacious ? 1.45 : 1) }
    private var showsHoursColumn: Bool { schedule.totalMinutes >= 60 }

    private let ride = Color(dinoHex: 0x6A4300)
    private let rideFill = Color(dinoHex: 0xFFF4C8)
    private let rideChip = Color(dinoHex: 0xFFD56A)
    private let transferInk = Color(dinoHex: 0x154A86)
    private let transferFill = Color(dinoHex: 0xE7F1FB)
    private let transferChip = Color(dinoHex: 0xD3E6F8)

    init(schedule: DinoDaySchedule, showsAnswer: Bool, countsTotal: Bool, isDemonstration: Bool, language: String, theme: ClockTheme,
         explainsLive: Bool, width: CGFloat) {
        self.schedule = schedule
        self.showsAnswer = showsAnswer
        self.countsTotal = countsTotal
        self.isDemonstration = isDemonstration
        self.language = language
        self.theme = theme
        self.explainsLive = explainsLive
        self.width = width
        _showsTotal = State(initialValue: isDemonstration && countsTotal)
    }
    private let arrivalFill = Color(dinoHex: 0xE7F7DC)
    private let arrivalChip = Color(dinoHex: 0xD5F0C2)
    private let totalInk = Color(dinoHex: 0x5E6A70)

    var body: some View {
        VStack(spacing: 2) {
            leg(symbol: "building.columns.fill", title: "dino.train.departure",
                value: theme.digitalReading(schedule.start, languageCode: language), ink: DinoStyle.deepGreen, fill: arrivalFill, chip: arrivalChip,
                identifier: "\(prefix).schedule.start")
                .padding(.horizontal, 6)
            connector
            durationGroup
            connector
            arrival
                .padding(.horizontal, 6)
        }
        .padding(8)
        .frame(maxWidth: .infinity)
        .background(.white, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 24, style: .continuous)
            .stroke(highContrast ? DinoStyle.ink : DinoStyle.deepGreen.opacity(0.16), lineWidth: highContrast ? 2 : 1.5))
        .shadow(color: DinoStyle.deepGreen.opacity(0.08), radius: 16, y: 6)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("\(prefix).schedule.card")
        .task(id: arrivalWalkIdentity) { await playArrival() }
        .onValueChange(of: countsTotal) { show in
            guard show, !isDemonstration else { return }
            withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.65)) {
                showsTotal = true
            }
        }
    }

    /// Keep the journey rows alive while their arrows close and the sum opens inside the border.
    private var durationGroup: some View {
        VStack(spacing: 0) {
            trainOne
            closingConnector
            transfer.padding(.top, showsTotal ? 4 : 0)
            closingConnector
            trainTwo.padding(.top, showsTotal ? 4 : 0)
            DinoTrainExpansion(axis: .vertical, fraction: showsTotal ? 1 : 0) {
                VStack(spacing: 3) {
                    HStack(spacing: 6) {
                        Rectangle().frame(height: highContrast ? 2 : 1.5)
                        Image(systemName: "plus")
                            .font(.system(size: 11, weight: .heavy))
                            .foregroundStyle(DinoTimeDirection.color(later: true, highContrast: highContrast))
                    }
                    .foregroundStyle(highContrast ? DinoStyle.ink : totalInk)
                    .frame(height: 8)
                    .padding(.horizontal, 10)
                    .accessibilityHidden(true)
                    totalRow
                }
                .padding(.top, 4)
                .opacity(showsTotal ? 1 : 0)
                .animation(reduceMotion ? nil : .easeIn(duration: 0.25).delay(0.4), value: showsTotal)
            }
            .clipped()
            .accessibilityHidden(!showsTotal)
        }
        .padding(.horizontal, 6)
        .padding(.vertical, showsTotal ? 6 : 0)
        // Reserve the completed sum's height so revealing it keeps the answers in place.
        .frame(minHeight: stackedRows ? 272 : 176)
        .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous)
            .strokeBorder(highContrast ? DinoStyle.ink : DinoStyle.ink.opacity(0.45),
                          style: StrokeStyle(lineWidth: highContrast ? 2 : 1.5, dash: [5, 4]))
            .opacity(showsTotal ? 1 : 0))
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("\(prefix).schedule.group")
    }

    private var trainOne: some View {
        leg(symbol: "train.side.front.car", title: "dino.train.one",
            value: DinoTimeWords.duration(schedule.firstMinutes, language: language),
            ink: ride, fill: rideFill, chip: rideChip,
            identifier: "\(prefix).schedule.activity.1", durationMinutes: schedule.firstMinutes)
    }

    private var transfer: some View {
        leg(symbol: "figure.walk", title: "dino.train.transfer",
            value: DinoTimeWords.duration(schedule.breakMinutes, language: language),
            ink: transferInk, fill: transferFill, chip: transferChip,
            identifier: "\(prefix).schedule.break", durationMinutes: schedule.breakMinutes)
    }

    private var trainTwo: some View {
        leg(symbol: "train.side.front.car", title: "dino.train.two",
            value: DinoTimeWords.duration(schedule.secondMinutes, language: language),
            ink: ride, fill: rideFill, chip: rideChip,
            identifier: "\(prefix).schedule.activity.2", durationMinutes: schedule.secondMinutes)
    }

    private var connector: some View {
        Image(systemName: "arrow.down")
            .font(.system(size: 11, weight: .bold))
            .foregroundStyle(highContrast ? DinoStyle.ink : DinoStyle.muted)
            .accessibilityHidden(true)
    }

    private var closingConnector: some View {
        DinoTrainExpansion(axis: .vertical, fraction: showsTotal ? 0 : 1) {
            connector.padding(.vertical, 4)
                .opacity(showsTotal ? 0 : 1)
                .animation(reduceMotion ? nil : .easeOut(duration: 0.2), value: showsTotal)
        }
        .clipped()
        .accessibilityHidden(true)
    }

    /// The finished sum of the two trains and the transfer. It opens once; it does not count up.
    private var totalRow: some View {
        journeyRow {
            Text("dino.expanded.flightTotalAdded")
                .font(.system(size: durationFont, weight: .heavy, design: .rounded))
                .lineLimit(1).minimumScaleFactor(0.7)
        } values: {
            HStack(spacing: valueSpacing) {
                durationColumns(hours: schedule.writtenDuration.hours, minutes: schedule.writtenDuration.minutes,
                                label: schedule.summedDurationText(language: language))
                clockChip(DinoTimeWords.digitalDuration(schedule.totalMinutes, language: language),
                          fill: (highContrast ? DinoStyle.ink : totalInk).opacity(0.12))
            }
        }
        .foregroundStyle(highContrast ? DinoStyle.ink : totalInk)
        .padding(.horizontal, 10).padding(.vertical, 2)
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier(showsTotal ? "\(prefix).schedule.total" : "")
    }

    private var arrival: some View {
        journeyRow {
            HStack(spacing: 8) {
                if playsArrival {
                    Button {
                        appliedMinutes = reduceMotion ? schedule.totalMinutes : 0
                        replayCount += 1
                    } label: {
                        Image(systemName: "arrow.counterclockwise")
                            .font(.system(size: 17, weight: .bold))
                            .replayCompletionTurn(arrivalCompletion)
                            .frame(width: 26, height: 26)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(DinoPlainButtonStyle())
                    .accessibilityLabel(Text("dino.timeZone.replay"))
                    .accessibilityIdentifier("\(prefix).schedule.replay")
                } else {
                    Image(systemName: "mappin.circle.fill")
                        .font(.system(size: 22, weight: .semibold))
                        .frame(width: 26, height: 26)
                        .accessibilityHidden(true)
                }
                Text("dino.train.arrival")
                    .font(.system(size: titleFont, weight: .heavy, design: .rounded))
                    .lineLimit(1).minimumScaleFactor(0.7)
            }
        } values: {
            HStack(spacing: valueSpacing) {
                let minutes = playsArrival ? appliedMinutes : schedule.totalMinutes
                durationColumns(hours: minutes / 60, minutes: minutes % 60, plus: true, label: addedDuration)
                    .foregroundStyle(DinoTimeDirection.color(later: true, highContrast: highContrast))
                    .opacity(playsArrival ? 1 : 0)
                    .accessibilityHidden(!playsArrival)
                    .accessibilityIdentifier("\(prefix).schedule.added")
                arrivalValue
            }
        }
        .foregroundStyle(DinoStyle.deepGreen)
        .padding(.horizontal, 10).padding(.vertical, 5)
        .background(arrivalFill, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous)
            .stroke(highContrast ? DinoStyle.deepGreen : .clear, lineWidth: 1.5))
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("\(prefix).schedule.arrival")
    }

    private var arrivalValue: some View {
        let time = playsArrival ? schedule.start.adding(minutes: appliedMinutes) : schedule.end
        let text = showsAnswer ? theme.digitalReading(time, languageCode: language) : "?"
        return Text(verbatim: text)
            .font(.system(size: showsAnswer ? durationFont : 18, weight: .heavy, design: .rounded))
            .numericTextTransition()
            .monospacedDigit()
            .lineLimit(1).minimumScaleFactor(0.6)
            .padding(.horizontal, compactColumns ? 6 : 10).padding(.vertical, 4)
            .frame(width: clockColumnWidth, height: 32)
            .background(arrivalChip, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous)
                .strokeBorder(DinoStyle.deepGreen.opacity(showsAnswer ? 0 : (highContrast ? 1 : 0.75)),
                              style: StrokeStyle(lineWidth: 1.5, dash: showsAnswer ? [] : [5, 4])))
            .animation(reduceMotion ? nil : .easeInOut(duration: 0.3), value: showsAnswer)
            .accessibilityIdentifier(isDemonstration ? "demo.answer" : "\(prefix).schedule.finish")
    }

    private var addedDuration: String {
        let minutes = playsArrival ? appliedMinutes : schedule.totalMinutes
        return schedule.addedDurationText(minutes, language: language)
    }

    private var arrivalWalkIdentity: String {
        "\(schedule.start.digitalText)-\(schedule.totalMinutes)-\(playsArrival)-\(reduceMotion)-\(replayCount)"
    }

    @MainActor private func playArrival() async {
        guard playsArrival else {
            appliedMinutes = 0
            return
        }
        if reduceMotion {
            appliedMinutes = schedule.totalMinutes
            return
        }
        appliedMinutes = 0
        do {
            try await Task.sleep(for: DinoTimeWalkTiming.openingPause)
            let steps = schedule.walkMinutes()
            for (index, step) in steps.enumerated() {
                try Task.checkCancellation()
                withAnimation(.easeInOut(duration: DinoTimeWalkTiming.digitDuration)) { appliedMinutes = step }
                if index < steps.count - 1 {
                    try await Task.sleep(for: DinoTimeWalkTiming.stepInterval)
                }
            }
            try await Task.sleep(for: DinoTimeWalkTiming.settlingPause)
            try Task.checkCancellation()
            if !steps.isEmpty { arrivalCompletion += 1 }
        } catch { /* A new question, example or replay cancels the previous walk. */ }
    }

    private func leg(symbol: String, title: LocalizedStringKey, value: String,
                     ink: Color, fill: Color, chip: Color, identifier: String, durationMinutes: Int? = nil) -> some View {
        journeyRow {
            HStack(spacing: 8) {
                Image(systemName: symbol)
                    .font(.system(size: 16, weight: .semibold))
                    .frame(width: 26, height: 26)
                    .accessibilityHidden(true)
                Text(title)
                    .font(.system(size: titleFont, weight: .heavy, design: .rounded))
                    .lineLimit(1).minimumScaleFactor(0.7)
            }
        } values: {
            if let durationMinutes {
                HStack(spacing: 0) {
                    DinoTrainExpansion(axis: .horizontal, fraction: showsTotal ? 1 : 0) {
                        durationColumns(hours: durationMinutes / 60, minutes: durationMinutes % 60,
                                        label: DinoTimeWords.compactDuration(hours: durationMinutes / 60,
                                            minutes: durationMinutes % 60, language: language, padMinutes: schedule.hasMinuteTerms))
                            .padding(.trailing, valueSpacing)
                            .opacity(showsTotal ? 1 : 0)
                            .animation(reduceMotion ? nil : .easeIn(duration: 0.25).delay(0.4), value: showsTotal)
                    }
                    .clipped()
                    .accessibilityHidden(!showsTotal)
                    // The same capsule changes width while its two readings crossfade in place.
                    DinoTrainDurationChip(fraction: showsTotal ? 1 : 0, clockWidth: clockColumnWidth) {
                        Text(verbatim: value)
                            .fixedSize(horizontal: true, vertical: false)
                            .padding(.horizontal, compactColumns ? 8 : 10).padding(.vertical, 4)
                            .opacity(showsTotal ? 0 : 1)
                            .animation(reduceMotion ? nil : .easeOut(duration: 0.2), value: showsTotal)
                        Text(verbatim: DinoTimeWords.digitalDuration(durationMinutes, language: language))
                            .fixedSize(horizontal: true, vertical: false)
                            .padding(.vertical, 4)
                            .opacity(showsTotal ? 1 : 0)
                            .animation(reduceMotion ? nil : .easeIn(duration: 0.3).delay(0.2), value: showsTotal)
                    }
                    .font(.system(size: durationFont, weight: .heavy, design: .rounded))
                    .monospacedDigit()
                    .background(chip, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel(Text(verbatim: showsTotal ? DinoTimeWords.digitalDuration(durationMinutes, language: language) : value))
                }
            } else {
                clockChip(value, fill: chip)
            }
        }
        .foregroundStyle(ink)
        .padding(.horizontal, 10).padding(.vertical, 5)
        .background(fill, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous)
            .stroke(highContrast ? ink : .clear, lineWidth: 1.5))
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier(identifier)
    }

    /// Only the worked sum uses shared columns; a minute column includes its zeroes on every row.
    private func durationColumns(hours: Int, minutes: Int, plus: Bool = false, label: String) -> some View {
        HStack(spacing: 0) {
            Text(verbatim: plus ? "+" : "")
                .frame(width: 14 * columnScale, alignment: .trailing)
            if showsHoursColumn {
                let hourText = hours > 0 || plus
                    ? DinoTimeWords.compactHours(hours, language: language) : ""
                let columnWidth = AppLanguage.resolved(language).timeVocabulary.shortHoursColumnWidth
                Text(verbatim: hourText)
                    .numericTextTransition()
                    .fixedSize(horizontal: true, vertical: false)
                    .frame(width: columnWidth * columnScale, alignment: .trailing)
                    .padding(.trailing, schedule.hasMinuteTerms ? 10 * columnScale : 0)
            }
            if schedule.hasMinuteTerms {
                Text(verbatim: DinoTimeWords.compactMinutes(minutes, language: language, padded: true))
                    .numericTextTransition()
                    .fixedSize(horizontal: true, vertical: false)
                    .frame(width: 66 * columnScale, alignment: .trailing)
            }
        }
        .font(.system(size: durationFont, weight: .heavy, design: .rounded))
        .lineLimit(1)
        .monospacedDigit()
        .fixedSize(horizontal: true, vertical: false)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(verbatim: label))
    }

    private func clockChip(_ value: String, fill: Color) -> some View {
        Text(verbatim: value)
            .font(.system(size: durationFont, weight: .heavy, design: .rounded))
            .monospacedDigit().lineLimit(1).minimumScaleFactor(0.55)
            .padding(.horizontal, compactColumns ? 6 : 10).padding(.vertical, 4)
            .frame(width: clockColumnWidth)
            .background(fill, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
    }

    private func journeyRow<Title: View, Values: View>(@ViewBuilder title: () -> Title,
                                                      @ViewBuilder values: () -> Values) -> some View {
        let layout = stackedRows
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 4))
            : AnyLayout(HStackLayout(spacing: 0))
        return layout {
            title()
            if !stackedRows { Spacer(minLength: 0) }
            values().frame(maxWidth: stackedRows ? .infinity : nil, alignment: .trailing)
        }
    }
}

/// Preserve child identity while the sum's columns open and the journey arrows close.
private struct DinoTrainExpansion: Layout {
    let axis: Axis
    var fraction: CGFloat

    var animatableData: CGFloat {
        get { fraction }
        set { fraction = newValue }
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        guard let view = subviews.first else { return .zero }
        let size = view.sizeThatFits(axis == .horizontal ? .unspecified : ProposedViewSize(width: proposal.width, height: nil))
        let progress = min(1, max(0, fraction))
        return CGSize(width: size.width * (axis == .horizontal ? progress : 1),
                      height: size.height * (axis == .vertical ? progress : 1))
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        guard let view = subviews.first else { return }
        let size = view.sizeThatFits(axis == .horizontal ? .unspecified : ProposedViewSize(width: bounds.width, height: nil))
        let x = axis == .horizontal ? bounds.maxX - size.width : bounds.minX
        view.place(at: CGPoint(x: x, y: bounds.minY), anchor: .topLeading,
                   proposal: ProposedViewSize(size))
    }
}

/// Natural duration widths become equal HH:MM widths without replacing the capsule.
private struct DinoTrainDurationChip: Layout {
    var fraction: CGFloat
    let clockWidth: CGFloat

    var animatableData: CGFloat {
        get { fraction }
        set { fraction = newValue }
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        guard let original = subviews.first else { return .zero }
        let size = original.sizeThatFits(.unspecified)
        return CGSize(width: size.width + (clockWidth - size.width) * min(1, max(0, fraction)), height: size.height)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        for view in subviews {
            view.place(at: CGPoint(x: bounds.midX, y: bounds.midY), anchor: .center, proposal: .unspecified)
        }
    }
}

/// Shared inks so each number on the ticket stays distinct from the gray total.
private enum DinoFlightInk {
    static let departure = Color(dinoHex: 0x154A86)
    static let arrival = DinoStyle.deepGreen
    static let total = Color(dinoHex: 0x5E6A70)
    static let totalFill = Color(dinoHex: 0xE6EAEC)
}

private struct DinoFlightTicket: View {
    @Environment(\.dinoDemonstrationLayout) private var demonstrationLayout
    @Environment(\.dinoHighContrast) private var highContrast
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let work: DinoFlightArrivalWork
    let showsWork: Bool
    let showsTotal: Bool
    let language: String
    let width: CGFloat
    let isDemonstration: Bool
    let theme: ClockTheme
    var compactLayout = false
    @State private var appliedMinutes = 0
    @State private var walking = false
    @State private var replayCount = 0
    @State private var walkCompletion = 0

    private var prefix: String { isDemonstration ? "demo" : "question" }
    private var secondaryInk: Color { highContrast ? DinoStyle.ink : DinoStyle.muted }
    private var pathWidth: CGFloat { min(88, max(36, width * 0.16)) }
    private var compactTicket: Bool { width < 430 || (isDemonstration && !demonstrationLayout.spacious) || compactLayout }
    private var timeSize: CGFloat { demonstrationLayout.spacious ? 36 : compactTicket ? 22 : 26 }
    private var totalInk: Color { highContrast ? DinoStyle.ink : DinoFlightInk.total }
    private var factIcon: CGFloat { demonstrationLayout.spacious ? 36 : compactTicket ? 24 : 28 }
    private var headerIcon: CGFloat { demonstrationLayout.spacious ? 48 : compactTicket ? 34 : 36 }
    private var rowPadding: CGFloat { demonstrationLayout.spacious ? 12 : compactTicket ? 5 : 7 }
    private var rowInset: CGFloat { demonstrationLayout.spacious ? 18 : compactTicket ? 10 : 12 }
    private var shownArrival: ClockTime { work.departure.adding(minutes: appliedMinutes) }
    private var totalExpanded: Bool { showsTotal && work.offsetMinutes != 0 }

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 10) {
                Image(systemName: "airplane")
                    .font(.system(size: compactTicket ? 20 : 21, weight: .bold))
                    .frame(width: headerIcon, height: headerIcon)
                    .background(.white.opacity(0.65), in: RoundedRectangle(cornerRadius: 12))
                    .accessibilityHidden(true)
                Text("dino.expanded.flightTicket")
                    .font(.system(size: compactTicket ? 18 : 19, weight: .heavy, design: .rounded))
                Spacer(minLength: 0)
                if showsWork {
                    Button {
                        appliedMinutes = reduceMotion ? work.combinedMinutes : 0
                        replayCount += 1
                    } label: {
                        Image(systemName: "arrow.counterclockwise")
                            .font(.system(size: 17, weight: .bold))
                            .replayCompletionTurn(walkCompletion)
                            .foregroundStyle(DinoStyle.deepGreen)
                            .frame(width: headerIcon, height: headerIcon)
                            .background(.white.opacity(0.85), in: Circle())
                            .overlay(Circle().strokeBorder(DinoStyle.deepGreen.opacity(highContrast ? 1 : 0.3),
                                                          lineWidth: highContrast ? 2 : 1))
                            .frame(width: 44, height: 44)
                            .contentShape(Circle())
                    }
                    .buttonStyle(DinoPlainButtonStyle())
                    .accessibilityLabel(Text("dino.timeZone.replay"))
                    .accessibilityIdentifier("\(prefix).flight.replay")
                } else if width >= 300 {
                    Text(verbatim: "DINO AIR")
                        .font(.system(size: 10, weight: .heavy, design: .rounded)).tracking(1.5)
                        .accessibilityHidden(true)
                }
            }
            .padding(.horizontal, compactTicket ? 14 : 16).frame(height: compactTicket ? 50 : 54)
            .background(DinoStyle.green.opacity(highContrast ? 0.5 : 0.25))

            Rectangle().strokeBorder(DinoStyle.deepGreen.opacity(highContrast ? 0.7 : 0.25),
                                     style: StrokeStyle(lineWidth: 1, dash: [4, 5]))
                .frame(height: 1).padding(.horizontal, 16).accessibilityHidden(true)

            VStack(spacing: compactTicket ? 8 : 12) {
                HStack(alignment: .center, spacing: 6) {
                    VStack(spacing: 4) {
                        fieldLabel("dino.expanded.departure", color: DinoFlightInk.departure)
                        timeChip(theme.digitalReading(work.departure, languageCode: language), color: DinoFlightInk.departure,
                                 identifier: "\(prefix).targetClock")
                    }.frame(minWidth: 0, maxWidth: .infinity)

                    Group {
                        if showsWork && walking { difference }
                        else { flightPath.frame(width: pathWidth) }
                    }
                    .padding(.top, 20)
                    .fixedSize(horizontal: true, vertical: false)
                    .layoutPriority(1)

                    VStack(spacing: 4) {
                        fieldLabel("dino.expanded.arrival", color: showsWork && walking ? DinoFlightInk.arrival : secondaryInk)
                        if showsWork && walking {
                            timeChip(theme.digitalReading(shownArrival, languageCode: language), color: DinoFlightInk.arrival,
                                     identifier: isDemonstration ? "demo.answer" : "\(prefix).flight.arrival")
                                .numericTextTransition()
                        } else {
                            Text(verbatim: "?")
                                .font(.system(size: timeSize, weight: .heavy, design: .rounded))
                                .foregroundStyle(secondaryInk)
                                .lineLimit(1).minimumScaleFactor(0.45)
                                .padding(.horizontal, 6).padding(.vertical, 5)
                                .frame(minWidth: 0, maxWidth: .infinity, minHeight: timeSize + 12)
                                .background(DinoStyle.paper, in: RoundedRectangle(cornerRadius: 12))
                                .overlay(RoundedRectangle(cornerRadius: 12)
                                    .strokeBorder(secondaryInk.opacity(0.45),
                                                  style: StrokeStyle(lineWidth: 1.5, dash: [4, 3])))
                                .accessibilityLabel(Text("dino.expanded.unknownArrival"))
                                .accessibilityIdentifier(isDemonstration ? "demo.answer" : "\(prefix).flight.unknown")
                        }
                    }.frame(minWidth: 0, maxWidth: .infinity)
                }

                VStack(spacing: 0) {
                    VStack(spacing: compactTicket ? 6 : 8) {
                        factRow(title: "dino.expanded.flightDuration", systemImage: "clock",
                                value: work.durationText(language), color: DinoTimeDirection.color(later: true, highContrast: highContrast), fill: DinoTimeDirection.positive,
                                identifier: "\(prefix).flight.duration")
                        if work.offsetMinutes != 0 {
                            factRow(title: "dino.expanded.flightZoneDifference", systemImage: "globe",
                                    value: DinoTimeWords.zoneDifference(work.offsetMinutes, language: language),
                                    color: DinoTimeDirection.color(later: work.offsetMinutes >= 0, highContrast: highContrast),
                                    fill: DinoTimeDirection.tint(later: work.offsetMinutes >= 0),
                                    identifier: "\(prefix).flight.zone")
                        }
                    }
                    if totalExpanded {
                        totalReveal.padding(.top, compactTicket ? 6 : 8)
                            .transition(.modifier(active: DinoFlightTotalUnfold(fraction: 0),
                                                  identity: DinoFlightTotalUnfold(fraction: 1)))
                    }
                }

                if work.offsetMinutes == 0 {
                    Text("dino.expanded.flightZone")
                        .font(.system(size: 12, weight: .medium, design: .rounded))
                        .foregroundStyle(secondaryInk)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityIdentifier("\(prefix).flight.sameZone")
                }

            }
            .padding(.horizontal, compactTicket ? 12 : 16)
            .padding(.vertical, compactTicket ? 10 : 14)
        }
        .foregroundStyle(DinoStyle.ink)
        .background(.white)
        .clipShape(DinoFlightTicketShape())
        .overlay(DinoFlightTicketShape().stroke(highContrast ? DinoStyle.ink : DinoStyle.deepGreen.opacity(0.15),
                                               lineWidth: highContrast ? 3 : 1.5))
        .shadow(color: DinoStyle.deepGreen.opacity(0.08), radius: 18, y: 8)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("\(prefix).flight.ticket")
        .animation(reduceMotion ? nil : .easeInOut(duration: 0.3), value: showsWork)
        .animation(reduceMotion ? nil : .easeInOut(duration: 0.45), value: totalExpanded)
        .task(id: walkIdentity) { await play() }
    }

    /// The expansion clips this full-size row within its own space, below the existing values.
    private var totalReveal: some View {
        VStack(spacing: compactTicket ? 5 : 8) {
            Capsule()
                .fill(totalInk.opacity(highContrast ? 0.55 : 0.35))
                .frame(height: 1)
                .accessibilityHidden(true)
            totalShift
        }
        .padding(.top, compactTicket ? 2 : 4)
        .clipped()
    }

    /// Light gray field, a slightly darker circle, and a small dark equals, like the icons above.
    private var totalShift: some View {
        HStack(spacing: 12) {
            HStack(spacing: 8) {
                equalsBadge
                Text("dino.expanded.flightTotalAdded")
                    .font(.system(size: 15, weight: .bold, design: .rounded))
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 8)
            Text(verbatim: work.combinedText(language))
                .foregroundStyle(totalInk)
                .font(.system(size: 17, weight: .heavy, design: .rounded))
                .monospacedDigit().lineLimit(1).minimumScaleFactor(0.6)
                .fixedSize(horizontal: true, vertical: false)
        }
        .foregroundStyle(totalInk)
        .padding(.horizontal, rowInset).padding(.vertical, rowPadding)
        .frame(maxWidth: .infinity)
        .background(totalInk.opacity(highContrast ? 0.14 : 0.10), in: RoundedRectangle(cornerRadius: 16))
        .accessibilityElement(children: .combine)
        .accessibilityLabel(Text(verbatim: "\(L(key: "dino.expanded.flightTotalAdded")) \(work.combinedText(language))"))
        .accessibilityIdentifier("\(prefix).flight.total")
    }

    /// Two short bars, sized like the clock and globe glyphs, centered in the circle.
    private var equalsBadge: some View {
        ZStack {
            Circle().fill(totalInk.opacity(highContrast ? 0.22 : 0.16))
            VStack(spacing: 2.5) {
                Capsule().frame(width: 10, height: 1.6)
                Capsule().frame(width: 10, height: 1.6)
            }
        }
        .foregroundStyle(totalInk)
        .frame(width: factIcon, height: factIcon)
        .accessibilityHidden(true)
    }

    /// Same capsule as the time-zone walk: the icon carries the sign, the text is the amount so far.
    private var difference: some View {
        let negative = appliedMinutes < 0
        let ink = DinoTimeDirection.color(later: !negative, highContrast: highContrast)
        let fill = DinoTimeDirection.tint(later: !negative)
        return HStack(spacing: 4) {
            Image(systemName: negative ? "minus.circle.fill" : "plus.circle.fill")
                .font(.system(size: 15, weight: .bold))
            Text(verbatim: chipNumber)
                .font(.system(size: width < 380 ? 13 : 14, weight: .heavy, design: .rounded))
                .monospacedDigit().lineLimit(1).minimumScaleFactor(0.45)
                .numericTextTransition()
        }
        .foregroundStyle(ink)
        .padding(.horizontal, 10).padding(.vertical, 7)
        .fixedSize(horizontal: true, vertical: false)
        .layoutPriority(1)
        .background(fill.opacity(highContrast ? 0.45 : 0.28), in: Capsule())
        .overlay(Capsule().strokeBorder(ink.opacity(highContrast ? 1 : 0.35), lineWidth: 1))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(verbatim: chipCaption))
        .accessibilityIdentifier("\(prefix).flight.difference")
    }

    private var chipNumber: String {
        appliedMinutes == 0 ? "0" : DinoTimeWords.duration(abs(appliedMinutes), language: language)
    }

    private var chipCaption: String {
        if appliedMinutes == 0 { return "+0" }
        let sign = appliedMinutes > 0 ? "+" : "−"
        return "\(sign)\(DinoTimeWords.duration(abs(appliedMinutes), language: language))"
    }

    private var walkIdentity: String {
        "\(showsWork)-\(work.departure.digitalText)-\(work.combinedMinutes)-\(reduceMotion)-\(replayCount)"
    }

    @MainActor private func play() async {
        guard showsWork else {
            appliedMinutes = 0
            walking = false
            return
        }
        let steps = work.walkMinutes()
        walking = true
        appliedMinutes = reduceMotion || steps.isEmpty ? work.combinedMinutes : 0
        if reduceMotion || steps.isEmpty {
            return
        }
        do {
            try await Task.sleep(for: DinoTimeWalkTiming.openingPause)
            for (index, step) in steps.enumerated() {
                try Task.checkCancellation()
                withAnimation(.easeInOut(duration: DinoTimeWalkTiming.digitDuration)) { appliedMinutes = step }
                if index < steps.count - 1 { try await Task.sleep(for: DinoTimeWalkTiming.stepInterval) }
            }
            try await Task.sleep(for: DinoTimeWalkTiming.settlingPause)
            try Task.checkCancellation()
            walkCompletion += 1
        } catch { /* A new example, question or replay cancels the previous walk. */ }
    }

    private func fieldLabel(_ key: String, color: Color) -> some View {
        Text(LocalizedStringKey(key))
            .font(.system(size: 13, weight: .bold, design: .rounded))
            .foregroundStyle(color)
            .frame(maxWidth: .infinity)
    }

    private func timeChip(_ text: String, color: Color, identifier: String) -> some View {
        Text(verbatim: text)
            .font(.system(size: timeSize, weight: .heavy, design: .rounded))
            .monospacedDigit().lineLimit(1).minimumScaleFactor(0.4)
            .foregroundStyle(color)
            .padding(.horizontal, 6).padding(.vertical, 5)
            .frame(minWidth: 0, maxWidth: .infinity, minHeight: timeSize + 12)
            .background(color.opacity(highContrast ? 0.16 : 0.12), in: RoundedRectangle(cornerRadius: 12))
            .accessibilityIdentifier(identifier)
    }

    private func factRow(title: LocalizedStringKey, systemImage: String, value: String,
                         color: Color, fill: Color, identifier: String) -> some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 12) {
                factLabel(title, systemImage: systemImage, color: color).fixedSize()
                Spacer(minLength: 0)
                factValue(value, color: color).fixedSize()
            }
            VStack(spacing: 6) {
                factLabel(title, systemImage: systemImage, color: color)
                factValue(value, color: color)
            }
        }
        .padding(.horizontal, rowInset).padding(.vertical, rowPadding)
        .frame(maxWidth: .infinity)
        .background(fill.opacity(highContrast ? 0.45 : 0.28), in: RoundedRectangle(cornerRadius: 16))
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier(identifier)
    }

    private func factLabel(_ title: LocalizedStringKey, systemImage: String, color: Color) -> some View {
        HStack(spacing: 8) {
            Image(systemName: systemImage)
                .font(.system(size: 13, weight: .bold))
                .frame(width: factIcon, height: factIcon)
                .background(color.opacity(highContrast ? 0.22 : 0.14), in: Circle())
            Text(title)
                .font(.system(size: 15, weight: .bold, design: .rounded))
        }
        .foregroundStyle(color)
    }

    private func factValue(_ value: String, color: Color) -> some View {
        Text(verbatim: value)
            .font(.system(size: 17, weight: .heavy, design: .rounded))
            .foregroundStyle(color)
            .fixedSize(horizontal: false, vertical: true)
    }

    /// The route shares the time row, so the dashes cross the middle of the digits.
    private var flightPath: some View {
        ZStack {
            DinoFlightRoute()
                .stroke(DinoStyle.ink.opacity(highContrast ? 0.85 : 0.45),
                        style: StrokeStyle(lineWidth: 2, lineCap: .round, dash: [2, 5]))
            Image(systemName: "airplane")
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(DinoStyle.ink)
                .padding(.horizontal, 5).background(.white)
        }
        .frame(height: timeSize + 8)
        .accessibilityHidden(true)
    }
}

/// Reveal the row by increasing its layout height, without moving or fading its contents.
private struct DinoFlightTotalUnfold: Animatable, ViewModifier {
    var fraction: CGFloat

    var animatableData: CGFloat {
        get { fraction }
        set { fraction = newValue }
    }

    func body(content: Content) -> some View {
        DinoFlightTotalExpansion(fraction: fraction) { content }
            .clipped()
    }
}

private struct DinoFlightTotalExpansion: Layout {
    var fraction: CGFloat

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        guard let row = subviews.first else { return .zero }
        let size = row.sizeThatFits(ProposedViewSize(width: proposal.width, height: nil))
        return CGSize(width: size.width, height: size.height * min(1, max(0, fraction)))
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        guard let row = subviews.first else { return }
        let size = row.sizeThatFits(ProposedViewSize(width: bounds.width, height: nil))
        row.place(at: bounds.origin, anchor: .topLeading,
                  proposal: ProposedViewSize(width: bounds.width, height: size.height))
    }
}

/// Horizontal dashes through the vertical middle of the time row.
private struct DinoFlightRoute: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.midY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.midY))
        return path
    }
}

/// Rounded paper with a small tear notch at either end of the perforation.
private struct DinoFlightTicketShape: Shape {
    func path(in rect: CGRect) -> Path {
        let corner: CGFloat = 28
        let seam = rect.minY + 64.5
        return Path { path in
            path.move(to: CGPoint(x: rect.minX + corner, y: rect.minY))
            path.addLine(to: CGPoint(x: rect.maxX - corner, y: rect.minY))
            path.addQuadCurve(to: CGPoint(x: rect.maxX, y: rect.minY + corner), control: CGPoint(x: rect.maxX, y: rect.minY))
            path.addLine(to: CGPoint(x: rect.maxX, y: seam - 8))
            path.addQuadCurve(to: CGPoint(x: rect.maxX, y: seam + 8), control: CGPoint(x: rect.maxX - 16, y: seam))
            path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY - corner))
            path.addQuadCurve(to: CGPoint(x: rect.maxX - corner, y: rect.maxY), control: CGPoint(x: rect.maxX, y: rect.maxY))
            path.addLine(to: CGPoint(x: rect.minX + corner, y: rect.maxY))
            path.addQuadCurve(to: CGPoint(x: rect.minX, y: rect.maxY - corner), control: CGPoint(x: rect.minX, y: rect.maxY))
            path.addLine(to: CGPoint(x: rect.minX, y: seam + 8))
            path.addQuadCurve(to: CGPoint(x: rect.minX, y: seam - 8), control: CGPoint(x: rect.minX + 16, y: seam))
            path.addLine(to: CGPoint(x: rect.minX, y: rect.minY + corner))
            path.addQuadCurve(to: CGPoint(x: rect.minX + corner, y: rect.minY), control: CGPoint(x: rect.minX, y: rect.minY))
            path.closeSubpath()
        }
    }
}

/// A 24-hour ruler for the day-part example. Each stretch keeps its name, and the clock time marks the answer.
struct DinoDayPartLine: View {
    @Environment(\.dinoDemonstrationLayout) private var demonstrationLayout
    @Environment(\.dinoSearchResultsPreview) private var searchResultsPreview
    @Environment(\.dinoHighContrast) private var highContrast
    @ObservedObject private var language = LanguageManager.shared
    let time: ClockTime
    let width: CGFloat
    var isDemonstration = true
    var schedule: DinoDayPartSchedule = .standard
    /// The question marks one moment. The settings overview only shows the stretches.
    var showsSelection = true

    private var prefix: String { isDemonstration ? "demo" : "question" }
    private var active: DinoDayPart { schedule.part(at: time.hour) }
    private var segments: [DinoDayPartSchedule.Segment] { schedule.timeline() }
    private var fraction: CGFloat { CGFloat(time.minutesOfDay) / (24 * 60) }
    private var roomy: Bool { demonstrationLayout.spacious || searchResultsPreview }
    private var barHeight: CGFloat { roomy ? 52 : 36 }
    private var markerHeadroom: CGFloat { 12 }
    private var markerFootroom: CGFloat { 2 }
    private var edgeInset: CGFloat { barHeight / 2 }
    private var nameGap: CGFloat { 4 }

    var body: some View {
        let _ = language.effective.code
        VStack(spacing: 5) {
            names
            ZStack(alignment: .topLeading) {
                bar
                    .padding(.top, showsSelection ? markerHeadroom : 0)
                    .padding(.bottom, showsSelection ? markerFootroom : 0)
                if showsSelection {
                    DinoDayPartMarker()
                        .fill(DinoStyle.ink)
                        .frame(width: 16, height: markerHeadroom + barHeight + markerFootroom)
                        .shadow(color: DinoStyle.ink.opacity(0.18), radius: 1, y: 1)
                        .offset(x: timePosition(fraction) - 8)
                        .accessibilityHidden(true)
                }
            }
            hours
        }
        .frame(width: width)
        .environment(\.layoutDirection, .leftToRight)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier(showsSelection ? "\(prefix).dayPart.line" : "settings.dayParts.line")
    }

    private var names: some View {
        HStack(alignment: .top, spacing: nameGap) {
            ForEach(Array(segments.enumerated()), id: \.offset) { _, segment in
                let part = segment.part
                let chosen = showsSelection && part == active
                ViewThatFits(in: .horizontal) {
                    nameLabel(part, chosen: chosen, showsName: true)
                    nameLabel(part, chosen: chosen, showsName: false)
                }
                .frame(width: nameWidth(segment))
                .padding(.vertical, searchResultsPreview ? 6 : 4)
                .background {
                    if chosen {
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .fill(DinoStyle.green.opacity(highContrast ? 0.55 : 0.32))
                    }
                }
                .overlay {
                    if chosen {
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .strokeBorder(DinoStyle.deepGreen, lineWidth: highContrast ? 2 : 1.5)
                    }
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("\(L(key: part.titleKey)), \(hourText(schedule.start(of: part)))–\(hourText(schedule.endClock(of: part)))")
                .accessibilityIdentifier(accessibilityID(segment))
                .accessibilityAddTraits(showsSelection && segment.contains(time) ? .isSelected : [])
                .accessibilityHidden(!exposes(segment))
            }
        }
        .frame(height: searchResultsPreview ? 66 : roomy ? 62 : 44)
    }

    private var bar: some View {
        HStack(spacing: 0) {
            ForEach(Array(segments.enumerated()), id: \.offset) { index, segment in
                segment.part.lineGradient
                    .frame(width: width * CGFloat(segment.end - segment.start) / 24)
                    .overlay(alignment: .trailing) {
                        if index < segments.count - 1 {
                            Rectangle().fill(.white.opacity(highContrast ? 1 : 0.92)).frame(width: 2)
                        }
                    }
            }
        }
        .frame(height: barHeight)
        .clipShape(Capsule())
        .overlay(Capsule().strokeBorder(highContrast ? DinoStyle.ink : .white.opacity(0.55), lineWidth: highContrast ? 2.5 : 2))
        .shadow(color: DinoStyle.ink.opacity(0.16), radius: 0, y: 3)
        .accessibilityHidden(true)
    }

    private func nameLabel(_ part: DinoDayPart, chosen: Bool, showsName: Bool) -> some View {
        VStack(spacing: 1) {
            Image(systemName: part.symbol)
                .font(.system(size: roomy ? 20 : 13, weight: .bold))
                .foregroundStyle(part.symbolInk)
                .frame(height: roomy ? 24 : 16)
            if showsName {
                Text(verbatim: L(key: part.titleKey))
                    .font(.system(size: roomy ? 21 : width < 280 ? 12 : 14, weight: .heavy, design: .rounded))
                    .foregroundStyle(chosen ? DinoStyle.deepGreen : DinoStyle.ink)
                    .lineLimit(1)
                    .fixedSize(horizontal: true, vertical: false)
            }
        }
    }

    private var hours: some View {
        ZStack {
            ForEach(hourPositions, id: \.hour) { mark in
                Text(verbatim: hourText(mark.hour))
                    .font(.system(size: roomy ? 18 : 12, weight: .heavy, design: .rounded))
                    .monospacedDigit()
                    .foregroundStyle(hourInk(mark.hour))
                    .position(x: mark.x, y: roomy ? 12 : 8)
            }
        }
        .frame(width: width, height: roomy ? 24 : 16)
        .accessibilityHidden(true)
    }

    /// The marker and endpoint labels share the centers of the rounded caps.
    private func timePosition(_ fraction: CGFloat) -> CGFloat {
        min(width - edgeInset, max(edgeInset, width * fraction))
    }

    /// Keeps neighboring hours apart. A tight pair moves left so the right edge stays readable.
    private var hourPositions: [(hour: Int, x: CGFloat)] {
        let marks = hourMarks
        guard !marks.isEmpty else { return [] }
        let inset = edgeInset
        let gap: CGFloat = 30
        var xs = marks.map { timePosition(CGFloat($0) / 24) }
        if xs.count > 1 {
            for index in stride(from: xs.count - 2, through: 0, by: -1) {
                xs[index] = min(xs[index], xs[index + 1] - gap)
            }
            if xs[0] < inset {
                xs[0] = inset
                for index in 1..<xs.count {
                    xs[index] = max(xs[index], xs[index - 1] + gap)
                }
                xs[xs.count - 1] = min(xs[xs.count - 1], width - inset)
            }
        }
        return zip(marks, xs).map { (hour: $0.0, x: $0.1) }
    }

    private var hourMarks: [Int] {
        var marks: Set<Int> = [0, 24]
        for part in DinoDayPart.allCases {
            marks.insert(schedule.start(of: part))
            marks.insert(schedule.endClock(of: part))
        }
        return marks.sorted()
    }

    private func accessibilityID(_ segment: DinoDayPartSchedule.Segment) -> String {
        if !showsSelection {
            return exposes(segment) ? "settings.dayParts.line.\(segment.part.rawValue)" : "settings.dayParts.line.\(segment.part.rawValue).continued"
        }
        if segment.contains(time) { return isDemonstration ? "demo.answer" : "question.dayPart.answer" }
        if exposes(segment) { return "\(prefix).dayPart.\(segment.part.rawValue)" }
        return "\(prefix).dayPart.\(segment.part.rawValue).continued"
    }

    /// One VoiceOver element per part. The piece under the clock carries the answer.
    private func exposes(_ segment: DinoDayPartSchedule.Segment) -> Bool {
        let primary = segment.start == schedule.start(of: segment.part)
        if !showsSelection { return primary }
        if segment.contains(time) { return true }
        return primary && segment.part != active
    }

    private func nameWidth(_ segment: DinoDayPartSchedule.Segment) -> CGFloat {
        let gaps = nameGap * CGFloat(max(0, segments.count - 1))
        return max(0, (width - gaps) * CGFloat(segment.end - segment.start) / 24)
    }

    private func hourInk(_ hour: Int) -> Color {
        let marksAnswer = showsSelection && (hour == schedule.start(of: active) || hour == schedule.endClock(of: active))
        if marksAnswer { return DinoStyle.deepGreen }
        return highContrast ? DinoStyle.ink : DinoStyle.muted
    }

    private func hourText(_ hour: Int) -> String {
        DinoTimeWords.number(hour, language: language.effective.code, minimumDigits: 2)
    }
}

/// A soft pointer cap joins a rounded stem that passes through the full ruler.
private struct DinoDayPartMarker: Shape {
    func path(in rect: CGRect) -> Path {
        let center = rect.midX
        let halfStem: CGFloat = 2
        return Path { path in
            path.move(to: CGPoint(x: rect.minX + 3, y: rect.minY))
            path.addLine(to: CGPoint(x: rect.maxX - 3, y: rect.minY))
            path.addQuadCurve(to: CGPoint(x: rect.maxX - 0.5, y: rect.minY + 4),
                              control: CGPoint(x: rect.maxX + 1, y: rect.minY))
            path.addLine(to: CGPoint(x: center + halfStem + 1, y: rect.minY + 10))
            path.addQuadCurve(to: CGPoint(x: center + halfStem, y: rect.minY + 13),
                              control: CGPoint(x: center + halfStem, y: rect.minY + 11.5))
            path.addLine(to: CGPoint(x: center + halfStem, y: rect.maxY - halfStem))
            path.addQuadCurve(to: CGPoint(x: center, y: rect.maxY),
                              control: CGPoint(x: center + halfStem, y: rect.maxY))
            path.addQuadCurve(to: CGPoint(x: center - halfStem, y: rect.maxY - halfStem),
                              control: CGPoint(x: center - halfStem, y: rect.maxY))
            path.addLine(to: CGPoint(x: center - halfStem, y: rect.minY + 13))
            path.addQuadCurve(to: CGPoint(x: center - halfStem - 1, y: rect.minY + 10),
                              control: CGPoint(x: center - halfStem, y: rect.minY + 11.5))
            path.addLine(to: CGPoint(x: rect.minX + 0.5, y: rect.minY + 4))
            path.addQuadCurve(to: CGPoint(x: rect.minX + 3, y: rect.minY),
                              control: CGPoint(x: rect.minX - 1, y: rect.minY))
            path.closeSubpath()
        }
    }
}

extension DinoDayPart {
    /// Shared by the timeline and the corresponding settings rows.
    var lineGradient: LinearGradient {
        let colors = lineColors
        return LinearGradient(colors: [colors.top, colors.bottom], startPoint: .top, endPoint: .bottom)
    }

    private var lineColors: (top: Color, bottom: Color) {
        switch self {
        case .night: return (Color(dinoHex: 0x9AB6DA), Color(dinoHex: 0x83A5CE))
        case .morning: return (Color(dinoHex: 0xFFE7B0), Color(dinoHex: 0xF5C15A))
        case .afternoon: return (Color(dinoHex: 0xC8EE8C), Color(dinoHex: 0x74C83E))
        case .evening: return (Color(dinoHex: 0xFFC98A), Color(dinoHex: 0xF08A2C))
        }
    }
    fileprivate var symbolInk: Color {
        switch self {
        case .night: return Color(dinoHex: 0x1C3654)
        case .morning: return Color(dinoHex: 0xC47A12)
        case .afternoon: return DinoStyle.deepGreen
        case .evening: return DinoStyle.deepOrange
        }
    }
}

struct DinoExpandedDemonstration: View {
    @Environment(\.dinoHighContrast) private var highContrast
    @EnvironmentObject private var player: DinoPlayer
    @EnvironmentObject private var settings: DinoSettings
    @ObservedObject private var deviceHourFormat = DeviceHourFormat.shared
    let kind: ClockQuestionKind
    let time: DinoPracticeTime
    var worldMinutes: [Int]? = nil
    var minuteStep = 60
    let width: CGFloat
    let height: CGFloat
    let theme: ClockTheme
    let done: () -> Void
    @State private var sample: DinoSession?
    @State private var exampleIndex = 0
    private var layout: DinoDemonstrationLayout { .init(width: width, height: height) }

    var body: some View {
        DinoDemonstrationCard(width: width, height: height) {
            VStack(spacing: layout.spacious ? 26 : 18) {
                if let sample {
                    if kind == .trueFalse {
                        DinoTrueFalseQuestionTitle(question: sample.question,
                                                  showsCorrection: sample.question.expectedAnswer == .truth(false),
                                                  announces: true, fontSize: layout.spacious ? 30 : 22, prefix: "demo")
                            .id(sample.question.id)
                    } else {
                        DinoQuestionTitle(question: sample.question, fontSize: layout.spacious ? 30 : 22, speechScope: "demo")
                            .accessibilityIdentifier("demo.title")
                    }
                    DinoExpandedQuestionView(session: sample, theme: theme, width: width,
                                             clockSize: layout.spacious ? layout.faceSize : 150, isDemonstration: true,
                                             availableHeight: layout.lessonHeight, horizontalSequence: layout.spacious)
                        // Reading clocks retain their revealed scale between examples.
                        // Scripted lessons still restart their local animation state.
                        .id([.readDigital, .spokenTime, .trueFalse, .read24Hour].contains(kind) ? 0 : sample.question.id)
                    if kind == .read24Hour && LanguageManager.shared.effective.teaches24HourConversion {
                        Text("dino.example.rule.read24Hour")
                            .font(.system(size: layout.spacious ? 21 : 15, weight: .medium, design: .rounded))
                            .fixedSize(horizontal: false, vertical: true)
                            .multilineTextAlignment(.center)
                            .accessibilityIdentifier("demo.24Hour.conversion")
                    }
                    if !kind.usesOptions && ![.sortTimes, .advanceAnalog, .sayTime].contains(kind) {
                        Text(verbatim: answer(sample.question)).font(.system(size: layout.spacious ? 23 : 15, weight: .medium, design: .rounded))
                            .multilineTextAlignment(.center).accessibilityIdentifier("demo.answer")
                    }
                    if kind == .daySchedule, let schedule = sample.question.daySchedule {
                        scheduleCalculation(schedule)
                            .font(.system(size: layout.spacious ? 21 : 14, weight: .semibold, design: .rounded))
                            .fixedSize(horizontal: false, vertical: true).multilineTextAlignment(.center)
                            .accessibilityIdentifier("demo.schedule.calculation")
                    }
                }
            }
        } actions: {
            DinoDemonstrationActions(done: done) {
                var transaction = Transaction(animation: nil)
                transaction.disablesAnimations = true
                withTransaction(transaction) {
                    exampleIndex += 1
                    loadExample()
                }
            }
        }
        .onAppear { loadExample() }
    }

    private func scheduleCalculation(_ schedule: DinoDaySchedule) -> Text {
        let code = LanguageManager.shared.effective.code
        let parts = [schedule.firstMinutes, schedule.breakMinutes, schedule.secondMinutes]
            .map { DinoTimeWords.duration($0, language: code) }
        var text = AttributedString(clockText(schedule.start, kind: kind))
        for duration in parts {
            var addition = AttributedString(" + \(duration)")
            addition.foregroundColor = DinoTimeDirection.color(later: true, highContrast: highContrast)
            text.append(addition)
        }
        text.append(AttributedString(" = \(clockText(schedule.end, kind: kind))"))
        return Text(text)
    }

    private func loadExample() {
        let configuration = DinoPracticeConfiguration(time: time, order: .specific(DinoPracticeQuestion(rawValue: kind.rawValue)!))
        let language = LanguageManager.shared.effective
        let schedule = settings.dayPartSchedule(for: language)
        let question = DinoDemonstrationExamples.question(kind: kind, minutes: worldMinutes ?? time.minutes,
                                                        minuteStep: worldMinutes == nil ? time.minuteStep : minuteStep,
                                                        index: exampleIndex, previousTarget: sample?.question.target,
                                                        language: language.code,
                                                        dayPartSchedule: schedule)
        let next = DinoSession(level: configuration.level, player: player, practice: configuration,
                               example: question, exampleMinuteStep: worldMinutes == nil ? nil : minuteStep,
                               language: language.code, dayPartSchedule: schedule)
        if case .ordering(let times) = question.expectedAnswer { next.selectedOrder = times }
        sample = next
    }

    private func clockText(_ time: ClockTime, kind: ClockQuestionKind) -> String {
        let _ = deviceHourFormat.notation
        let language = LanguageManager.shared.effective
        let uses24Hours = kind == .read24Hour && (language.timeVocabulary.formalClockTime != nil || language.teaches24HourConversion)
        return theme.digitalReading(time, languageCode: language.code, notation: uses24Hours ? .twentyFour : nil)
    }

    private func answer(_ q: ClockQuestion) -> String {
        let language = LanguageManager.shared.effective
        let code = language.code
        let schedule = settings.dayPartSchedule(for: language)
        let duration = DinoTimeWords.duration(q.durationMinutes, language: code)
        let answer: String
        switch q.expectedAnswer {
        case .time(let time):
            switch q.kind {
            case .read24Hour:
                answer = "\(clockText(time, kind: q.kind)) = \(DinoTimeWords.digitalTimeInWords(time, language: code, dayPart: true, schedule: schedule))"
            case .readDigital, .spokenTime:
                answer = "\(clockText(time, kind: q.kind)) = \(DinoTimeWords.time(time, language: code))"
            case .addTime, .advanceAnalog: answer = "\(clockText(q.relatedTimes[0], kind: q.kind)) + \(duration) = \(clockText(time, kind: q.kind))"
            case .flightArrival:
                let work = DinoFlightArrivalWork(departure: q.relatedTimes[0], durationMinutes: q.durationMinutes,
                                                 offsetMinutes: q.offsetMinutes, arrival: time)
                let shift = q.offsetMinutes == 0 ? work.durationText(code) : work.combinedText(code)
                let sum = "\(clockText(work.departure, kind: q.kind)) + \(shift) = \(clockText(work.arrival, kind: q.kind))"
                answer = q.offsetMinutes == 0 ? sum : "\(work.differenceLine(language: code))\n\(sum)"
            case .subtractTime: answer = "\(clockText(q.relatedTimes[0], kind: q.kind)) − \(duration) = \(clockText(time, kind: q.kind))"
            case .timeSequence: answer = "\(clockText(q.relatedTimes.last!, kind: q.kind)) + \(duration) = \(clockText(time, kind: q.kind))"
            case .timeZone: answer = "\(clockText(q.relatedTimes[0], kind: q.kind)) \(DinoTimeWords.zoneDifference(q.offsetMinutes, language: code)) = \(clockText(time, kind: q.kind))"
            default: answer = clockText(time, kind: q.kind)
            }
        case .truth(let correct): answer = "\(DinoTimeWords.time(q.target, language: code)) → \(L(key: correct ? "dino.expanded.true" : "dino.expanded.false"))"
        case .duration(let minutes): answer = "\(clockText(q.relatedTimes[0], kind: q.kind)) → \(clockText(q.relatedTimes[1], kind: q.kind)) = \(DinoTimeWords.duration(minutes, language: code))"
        case .dayPart(let part): answer = "\(clockText(q.target, kind: q.kind)) → \(L(key: part.titleKey))"
        case .ordering(let times): answer = times.map { clockText($0, kind: q.kind) }.joined(separator: " → ")
        case .pairs(let times): answer = times.map { "\(DinoTimeWords.time($0, language: code, dayPart: true, schedule: schedule)) = \(clockText($0, kind: q.kind))" }.joined(separator: "\n")
        case .spoken(let spoken): answer = q.spokenPrompt?.phrase(for: spoken) ?? ""
        }
        return answer
    }
}
