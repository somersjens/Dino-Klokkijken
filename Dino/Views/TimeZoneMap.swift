import SwiftUI

/// Offline atlas: Natural Earth country outlines and simplified time-zone
/// geometry. The task's two offsets always come from Foundation's IANA zones.
struct DinoTimeZoneMap: View {
    @Environment(\.dinoDemonstrationLayout) private var demonstrationLayout
    @ObservedObject private var language = LanguageManager.shared
    @ObservedObject private var deviceHourFormat = DeviceHourFormat.shared
    @Environment(\.dinoHighContrast) private var highContrast
    let journey: DinoTimeZoneJourney
    let referenceTime: ClockTime
    let answer: ClockTime
    let showsAnswer: Bool
    var isDemonstration = false
    var theme = ClockTheme.standard
    var height: CGFloat? = nil
    var animatedOffset: Int? = nil
    var replay: (() -> Void)? = nil
    var replayCompletion = 0

    private let originColor = Color(dinoHex: 0x25674C)
    private var destinationColor: Color {
        DinoTimeDirection.color(later: journey.offsetMinutes > 0, highContrast: highContrast)
    }
    private var code: String { language.effective.code }
    private var prefix: String { isDemonstration ? "demo" : "question" }

    var body: some View {
        let _ = deviceHourFormat.notation
        GeometryReader { geometry in
                let size = geometry.size
                let viewport = DinoTimeZoneViewport(journey: journey, size: size)
                let origin = viewport.point(journey.origin, size: size)
                let destination = viewport.point(journey.destination, size: size)
                let labelScale = min(1.35, max(1, size.width / 440), max(1, size.height / 190))
                let preferredLabelSize = demonstrationLayout.spacious ? CGSize(width: 200, height: 108)
                    : CGSize(width: 132 * labelScale, height: 80 * labelScale)
                let labels = DinoTimeZoneLabelLayout(origin: origin, destination: destination, size: size,
                                                      offsetMinutes: journey.offsetMinutes, cardSize: preferredLabelSize)
                let labelSize = CGSize(width: labels.width, height: preferredLabelSize.height)
                let originLabel = labels.origin
                let destinationLabel = labels.destination
                ZStack(alignment: .topLeading) {
                    LinearGradient(colors: [Color(dinoHex: 0xD6EBEF), Color(dinoHex: 0xEEF7F5)],
                                   startPoint: .topLeading, endPoint: .bottomTrailing)
                    Canvas { context, canvasSize in
                        drawAtlas(context: &context, size: canvasSize, viewport: viewport)
                        drawLeader(context: &context, from: origin, to: originLabel, labelSize: labelSize, color: originColor)
                        drawLeader(context: &context, from: destination, to: destinationLabel, labelSize: labelSize, color: destinationColor)
                    }.accessibilityHidden(true).allowsHitTesting(false)

                    cityLabel(journey.origin, time: theme.digitalReading(referenceTime, languageCode: code),
                              isOrigin: true, size: labelSize, scale: labelScale)
                        .position(originLabel)
                        .accessibilityIdentifier("\(prefix).timeZone.origin")
                    cityLabel(journey.destination, time: showsAnswer ? theme.digitalReading(answer, languageCode: code) : L("?"),
                              isOrigin: false, size: labelSize, scale: labelScale)
                        .position(destinationLabel)
                        .accessibilityIdentifier("\(prefix).timeZone.destination")
                    marker(color: originColor, target: false).position(origin)
                    destinationMarker.position(destination)
                }
                .environment(\.layoutDirection, .leftToRight)
                .clipShape(RoundedRectangle(cornerRadius: 22))
                .overlay(RoundedRectangle(cornerRadius: 22)
                    .stroke(highContrast ? DinoStyle.ink : Color(dinoHex: 0x83ADB4).opacity(0.65), lineWidth: highContrast ? 2 : 1)
                    .allowsHitTesting(false))
            }
            .frame(height: height ?? (demonstrationLayout.spacious ? min(400, demonstrationLayout.lessonHeight - 110) : 224))
            .accessibilityElement(children: .contain)
            .accessibilityIdentifier("\(prefix).timeZone.map")
    }

    private func marker(color: Color, target: Bool) -> some View {
        ZStack {
            Circle().fill(.white.opacity(0.8)).frame(width: 23, height: 23)
            Circle().fill(color).frame(width: 12, height: 12)
            if target { Circle().stroke(color, lineWidth: 1.5).frame(width: 22, height: 22) }
            Circle().fill(.white).frame(width: 3, height: 3)
        }.accessibilityHidden(true).allowsHitTesting(false)
    }

    @ViewBuilder private var destinationMarker: some View {
        if let replay {
            Button(action: replay) {
                Image(systemName: "arrow.counterclockwise")
                    .font(.system(size: 14, weight: .bold))
                    .replayCompletionTurn(replayCompletion)
                    .foregroundStyle(destinationColor)
                    .frame(width: 26, height: 26)
                    .background(.white.opacity(0.95), in: Circle())
                    .overlay(Circle().strokeBorder(destinationColor, lineWidth: 1.5))
                    .frame(width: 44, height: 44)
                    .contentShape(Circle())
            }
            .buttonStyle(DinoPlainButtonStyle())
            .accessibilityLabel(Text("dino.timeZone.replay"))
            .accessibilityIdentifier("\(prefix).timeZone.replay")
        } else {
            marker(color: destinationColor, target: true)
        }
    }

    private func cityLabel(_ capital: DinoCapital, time: String, isOrigin: Bool, size: CGSize, scale: CGFloat) -> some View {
        let color = isOrigin ? originColor : destinationColor
        let later = journey.offsetMinutes > 0
        let direction = DinoTimeDirection.color(later: later, highContrast: highContrast)
        let difference = animatedOffset ?? journey.offsetMinutes
        let offset = isOrigin ? L(key: "dino.timeZone.reference") : differenceText(difference)
        let name = capital.name(language: code) { L(key: $0) }
        return VStack(spacing: 2) {
            Text(verbatim: name)
                .font(.system(size: demonstrationLayout.spacious ? 20 : 13 * scale, weight: .heavy, design: .rounded))
                .lineLimit(1).minimumScaleFactor(0.7)
                .frame(maxWidth: .infinity)
                .frame(height: demonstrationLayout.spacious ? 26 : 18 * scale)
                .foregroundStyle(isOrigin ? color : direction)
                .accessibilityIdentifier("\(prefix).timeZone.\(isOrigin ? "originName" : "destinationName")")
            Text(verbatim: time)
                .font(.system(size: demonstrationLayout.spacious ? 32 : 23 * scale, weight: .heavy, design: .rounded)).monospacedDigit()
                .lineLimit(1).minimumScaleFactor(0.55)
                .foregroundStyle(isOrigin ? color : direction)
                .numericTextTransition()
                .accessibilityIdentifier("\(prefix).timeZone.\(isOrigin ? "referenceTime" : "targetTime")")
            Text(verbatim: offset)
                .font(.system(size: demonstrationLayout.spacious ? 15 : 10 * scale, weight: .bold, design: .rounded))
                .lineLimit(1).minimumScaleFactor(0.75)
                .foregroundStyle(isOrigin ? color : direction)
                .padding(.horizontal, isOrigin ? 0 : 6)
                .padding(.vertical, 3)
                .background(isOrigin ? Color.clear : DinoTimeDirection.background(later: later, highContrast: highContrast), in: Capsule())
                .monospacedDigit()
                .numericTextTransition()
                .accessibilityIdentifier("\(prefix).timeZone.\(isOrigin ? "referenceCaption" : "difference")")
        }
        .padding(.horizontal, 6)
        .padding(.vertical, 6)
        .frame(width: size.width, height: size.height)
        .background(.white.opacity(0.96), in: RoundedRectangle(cornerRadius: 13))
        .overlay(RoundedRectangle(cornerRadius: 13).stroke(color.opacity(0.5), lineWidth: 1).allowsHitTesting(false))
        .accessibilityElement(children: .contain)
        .accessibilityLabel(Text(verbatim: [name, time, offset].joined(separator: L(", "))))
    }

    private func differenceText(_ difference: Int) -> String {
        let later = difference == 0 ? journey.offsetMinutes > 0 : difference > 0
        if !difference.isMultiple(of: 30) {
            let duration = DinoTimeWords.duration(abs(difference), language: code)
            let direction = L(key: later ? "dino.expanded.later" : "dino.expanded.earlier")
            return AppLanguage.resolved(code).timeVocabulary.withZoneDirection(duration, direction)
        }
        return String(format: L(key: later ? "dino.timeZone.later" : "dino.timeZone.earlier"), DinoTimeWords.zoneHours(difference, language: code))
    }

    private func drawLeader(context: inout GraphicsContext, from point: CGPoint, to label: CGPoint, labelSize: CGSize, color: Color) {
        var path = Path()
        path.move(to: point)
        let bounds = CGRect(x: label.x - labelSize.width / 2, y: label.y - labelSize.height / 2,
                            width: labelSize.width, height: labelSize.height)
        path.addLine(to: CGPoint(x: min(bounds.maxX, max(bounds.minX, point.x)),
                                y: min(bounds.maxY, max(bounds.minY, point.y))))
        context.stroke(path, with: .color(color.opacity(0.85)), style: StrokeStyle(lineWidth: 1.3, lineCap: .round))
    }

    private func drawAtlas(context: inout GraphicsContext, size: CGSize, viewport: DinoTimeZoneViewport) {
        let atlas = DinoTimeZoneAtlas.shared
        let transform = CGAffineTransform(a: size.width / viewport.longitudeSpan, b: 0,
                                         c: 0, d: -size.height / viewport.latitudeSpan,
                                         tx: size.width * (0.5 - viewport.longitude / viewport.longitudeSpan),
                                         ty: size.height * (0.5 + viewport.latitude / viewport.latitudeSpan))
        // Repeat the atlas across the date line so wide Pacific crops remain filled.
        for shift in [-360.0, 0, 360] {
            let translated = CGAffineTransform(translationX: shift, y: 0).concatenating(transform)
            for country in atlas.countries {
                let path = country.path.applying(translated)
                context.fill(path, with: .color(Color(dinoHex: 0xEDF0CD)))
            }
            for zone in atlas.zones {
                let path = zone.path.applying(translated)
                let opacity = Int(zone.offset.rounded()).isMultiple(of: 2) ? 0.035 : 0.095
                context.fill(path, with: .color(Color(dinoHex: 0x367684).opacity(opacity)))
                context.stroke(path, with: .color(Color(dinoHex: 0x447887).opacity(highContrast ? 0.9 : 0.58)),
                               style: StrokeStyle(lineWidth: highContrast ? 1.4 : 1, dash: [4, 4]))
            }
            for country in atlas.countries {
                let path = country.path.applying(translated)
                context.stroke(path, with: .color(Color(dinoHex: 0x8DAB8A).opacity(0.8)), lineWidth: 0.65)
                let isOrigin = country.id == journey.origin.countryCode
                let isDestination = country.id == journey.destination.countryCode
                if isOrigin || isDestination {
                    let color = isOrigin ? originColor : destinationColor
                    context.fill(path, with: .color(color.opacity(0.15)))
                    context.stroke(path, with: .color(color.opacity(0.65)), lineWidth: 1)
                }
            }
        }
        drawZoneLabels(context: &context, size: size, transform: transform)
    }

    private func drawZoneLabels(context: inout GraphicsContext, size: CGSize, transform: CGAffineTransform) {
        let atlas = DinoTimeZoneAtlas.shared
        let inverse = transform.inverted()
        let y = size.height - 13
        var runs: [(offset: Int, start: CGFloat, end: CGFloat)] = []
        for x in stride(from: CGFloat(0), through: size.width, by: 4) {
            let coordinate = CGPoint(x: x, y: y).applying(inverse)
            guard let zone = atlas.zones.first(where: { $0.path.contains(coordinate) }) else { continue }
            let offset = Int((zone.offset * 60).rounded()) - journey.origin.atlasUTCMinutes
            guard offset.isMultiple(of: 30) else { continue }
            if let last = runs.last, last.offset == offset, x - last.end <= 8 {
                runs[runs.count - 1].end = x
            } else { runs.append((offset, x, x)) }
        }
        for run in runs where run.end - run.start >= 42 {
            let sign = run.offset < 0 ? "−" : run.offset > 0 ? "+" : ""
            let unit = language.effective.timeVocabulary.atlasZoneUnit
            let numeric = "\(sign)\(DinoTimeWords.zoneHours(run.offset, language: code))"
            let amount = language.effective.runsRightToLeft ? "\u{2066}\(numeric)\u{2069}" : numeric
            let text = Text(verbatim: "\(amount) \(unit)")
                .font(.system(size: 10, weight: .heavy, design: .rounded))
                .canvasInk(run.offset == 0 ? DinoStyle.ink : DinoTimeDirection.color(later: run.offset > 0, highContrast: highContrast))
            let x = (run.start + run.end) / 2
            context.fill(Path(roundedRect: CGRect(x: x - 21, y: y - 9, width: 42, height: 18), cornerRadius: 6),
                         with: .color(run.offset == 0 ? .white.opacity(0.88)
                            : DinoTimeDirection.background(later: run.offset > 0, highContrast: highContrast)))
            context.draw(text, at: CGPoint(x: x, y: y))
        }
    }
}

/// The destination card counts its difference and time together; replay restarts the same card.
struct DinoTimeZoneLesson: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let journey: DinoTimeZoneJourney
    let referenceTime: ClockTime
    let answer: ClockTime
    let showsAnswer: Bool
    let isDemonstration: Bool
    let theme: ClockTheme
    var height: CGFloat? = nil
    var explainsLive = false
    @State private var applied = 0
    @State private var replayCount = 0
    @State private var walkCompletion = 0

    private var resultTime: ClockTime { referenceTime.adding(minutes: applied) }

    var body: some View {
        DinoTimeZoneMap(journey: journey, referenceTime: referenceTime,
                        answer: playsWalk ? resultTime : answer, showsAnswer: playsWalk || showsAnswer,
                        isDemonstration: isDemonstration, theme: theme, height: height,
                        animatedOffset: playsWalk ? applied : nil,
                        replay: playsWalk ? { restart() } : nil, replayCompletion: walkCompletion)
        .task(id: stepIdentity) { await play() }
    }

    private var playsWalk: Bool { isDemonstration || explainsLive }

    private var stepIdentity: String {
        "\(journey.origin.id)-\(journey.destination.id)-\(journey.offsetMinutes)-\(referenceTime.digitalText)-\(playsWalk)-\(reduceMotion)-\(replayCount)"
    }

    private func restart() {
        applied = reduceMotion ? journey.offsetMinutes : 0
        replayCount += 1
    }

    @MainActor private func play() async {
        guard playsWalk else {
            applied = 0
            return
        }
        if reduceMotion {
            applied = journey.offsetMinutes
            return
        }
        applied = 0
        do {
            try await Task.sleep(for: DinoTimeWalkTiming.openingPause)
            let steps = journey.steps(from: referenceTime)
            for (index, step) in steps.enumerated() {
                try Task.checkCancellation()
                withAnimation(.easeInOut(duration: DinoTimeWalkTiming.digitDuration)) { applied = step.addedMinutes }
                if index < steps.count - 1 { try await Task.sleep(for: DinoTimeWalkTiming.stepInterval) }
            }
            try await Task.sleep(for: DinoTimeWalkTiming.settlingPause)
            try Task.checkCancellation()
            if !steps.isEmpty { walkCompletion += 1 }
        } catch { /* Closing the example or loading another one cancels the walk. */ }
    }
}

private struct DinoTimeZoneAtlas {
    struct Country { let id: String; let path: Path }
    struct Zone { let offset: Double; let path: Path }
    let countries: [Country]
    let zones: [Zone]

    private struct DataSet: Decodable {
        struct Country: Decodable { let id: String; let rings: [[[Double]]] }
        struct Zone: Decodable { let offset: Double; let rings: [[[Double]]] }
        let countries: [Country]
        let zones: [Zone]
    }

    static let shared: Self = {
        guard let url = Bundle.main.url(forResource: "TimeZoneMap", withExtension: "json"),
              let data = try? Data(contentsOf: url), let decoded = try? JSONDecoder().decode(DataSet.self, from: data) else {
            assertionFailure("Missing bundled time-zone atlas")
            return Self(countries: [], zones: [])
        }
        return Self(countries: decoded.countries.map { Country(id: $0.id, path: path($0.rings)) },
                    zones: decoded.zones.map { Zone(offset: $0.offset, path: path($0.rings)) })
    }()

    private static func path(_ rings: [[[Double]]]) -> Path {
        Path { path in
            for ring in rings {
                var previous: Double?
                for (index, coordinate) in ring.enumerated() {
                    var longitude = coordinate[0]
                    if let previous {
                        while longitude - previous > 180 { longitude -= 360 }
                        while longitude - previous < -180 { longitude += 360 }
                    }
                    let point = CGPoint(x: longitude, y: coordinate[1])
                    if index == 0 { path.move(to: point) } else { path.addLine(to: point) }
                    previous = longitude
                }
                path.closeSubpath()
            }
        }
    }
}
