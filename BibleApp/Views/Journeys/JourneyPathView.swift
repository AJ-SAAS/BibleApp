//
//  JourneyPathView.swift
//  Bible for Moms
//
//  A journey as a winding path of stepping stones, one per day.
//  Also holds: the stone, the day preview sheet, the milestone surprises
//  (Day 7 letter, Day 14 halfway, Day 21 keepsake, last day), and the
//  onboarding preview of her path shown right before the paywall.
//

import SwiftUI
import StoreKit

// MARK: - Milestones

enum PathMilestone: Equatable {
    case letter, halfway, keepsake, finish

    static func kind(day: Int, total: Int) -> PathMilestone? {
        if day == total { return .finish }
        switch day {
        case 7: return .letter
        case 14: return .halfway
        case 21: return .keepsake
        default: return nil
        }
    }

    var icon: String {
        switch self {
        case .letter: return "envelope.fill"
        case .halfway: return "flag.fill"
        case .keepsake: return "gift.fill"
        case .finish: return ""
        }
    }

    var label: String {
        switch self {
        case .letter: return "A letter for you"
        case .halfway: return "Halfway"
        case .keepsake: return "A keepsake"
        case .finish: return "The finish"
        }
    }
}

// MARK: - Path layout helpers

private enum PathLayout {
    static let offsets: [CGFloat] = [0, 58, 88, 58, 0, -58, -88, -58]
    static let weekNames = ["Begin gently", "Go deeper", "Keep going", "Finish strong", "The last steps"]
    static let rowHeight: CGFloat = 118

    static func offset(_ n: Int, total: Int) -> CGFloat {
        n == total ? 0 : offsets[(n - 1) % offsets.count]
    }
    static func startsWeek(_ n: Int) -> Bool { (n - 1) % 7 == 0 }
}

// MARK: - The path screen

struct JourneyPathView: View {
    let journey: Journey

    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var days: [JourneyDay] = []
    @State private var completed: Set<Int> = []
    @State private var previewDay: JourneyDay?
    @State private var openDay: JourneyDay?
    @State private var shown = false

    private let progress = JourneyProgressManager.shared
    private var total: Int { max(days.count, 1) }
    private var currentDay: Int? { days.first { !completed.contains($0.dayNumber) }?.dayNumber }

    private func state(_ n: Int) -> PathStone.StoneState {
        if completed.contains(n) { return .done }
        if n == currentDay { return .current }
        return .locked
    }

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {
                    header

                    ForEach(days, id: \.dayNumber) { day in
                        let n = day.dayNumber
                        if PathLayout.startsWeek(n) {
                            weekBanner(startingAt: n)
                                .padding(.horizontal, 20)
                                .padding(.vertical, 18)
                        }
                        row(day)
                            .id(n)
                    }

                    finish
                }
            }
            .onAppear {
                guard let c = currentDay, c > 3 else { return }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.45) {
                    withAnimation(.easeInOut(duration: 0.6)) { proxy.scrollTo(c, anchor: .center) }
                }
            }
        }
        .background(Color.mlCream.ignoresSafeArea())
        .ignoresSafeArea(edges: .top)
        .toolbar(.hidden, for: .navigationBar)
        .overlay(alignment: .topLeading) {
            Button { dismiss() } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundColor(.mlInk)
                    .frame(width: 46, height: 46)
                    .autoGlass(Circle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Back")
            .padding(.leading, 18)
            .padding(.top, 6)
        }
        .onAppear {
            load()
            shown = true
        }
        .sheet(item: $previewDay) { day in
            DayPreviewSheet(day: day, state: state(day.dayNumber), currentDay: currentDay,
                            milestone: PathMilestone.kind(day: day.dayNumber, total: total)) {
                previewDay = nil
                if JourneyStore.shared.journeyID != journey.id {
                    JourneyStore.shared.switchJourney(to: journey.id)
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) { openDay = day }
            }
            .presentationDetents([.height(380)])
            .presentationCornerRadius(34)
            .nightReading()
        }
        .fullScreenCover(item: $openDay, onDismiss: refresh) { day in
            JourneyDayReaderView(day: day, totalDays: total, journeyTitle: journey.title)
        }
        .nightReading()
    }

    // MARK: Data

    private func load() {
        if days.isEmpty {
            days = JourneyService.shared.loadJourneyDays(for: journey.id).sorted { $0.dayNumber < $1.dayNumber }
        }
        refresh()
    }

    private func refresh() {
        completed = Set(days.filter { progress.isCompleted(journeyID: journey.id, day: $0.dayNumber) }.map(\.dayNumber))
    }

    // MARK: Header

    private var header: some View {
        ZStack(alignment: .bottomLeading) {
            PaintedScene(light: .reading, showMother: false, crossX: 0.8, hillTop: 0.6, sunY: 0.4,
                         fadeTo: .mlCream, fadeStart: 0.45)
                .frame(height: 330)
            VStack(alignment: .leading, spacing: 6) {
                Text(journey.subtitle.isEmpty ? "\(total) DAYS · 5 MIN A DAY" : journey.subtitle.uppercased())
                    .font(.system(size: 12, weight: .bold))
                    .tracking(1.8)
                    .foregroundColor(.mlClay)
                Text(journey.title)
                    .font(.mlSerif(36))
                    .foregroundColor(.mlInk)
                    .fixedSize(horizontal: false, vertical: true)
                HStack(spacing: 12) {
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            Capsule().fill(Color.mlPaper.opacity(0.75))
                            Capsule().fill(Color.mlClay)
                                .frame(width: max(8, geo.size.width * Double(completed.count) / Double(total)))
                        }
                    }
                    .frame(height: 8)
                    Text("\(completed.count) of \(total)")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(.mlInkSoft)
                }
                .padding(.top, 6)
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 4)
            .rise(shown, delay: 0.05)
        }
    }

    // MARK: Week banner

    private func weekBanner(startingAt n: Int) -> some View {
        let week = (n - 1) / 7
        let last = min(n + 6, total)
        let isLastStretch = last - n < 6 && week >= 4
        let doneCount = (n...last).filter { completed.contains($0) }.count
        let reached = completed.contains(n) || currentDay == n || (currentDay ?? Int.max) > n
        let name = PathLayout.weekNames[min(week, PathLayout.weekNames.count - 1)]

        return HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(isLastStretch ? "THE LAST STEPS" : "WEEK \(week + 1)")
                    .font(.system(size: 11.5, weight: .bold))
                    .tracking(1.6)
                    .foregroundColor(reached ? Color.mlOnClay.opacity(0.75) : Color.dn("#A8988C", "#86746A"))
                Text(isLastStretch ? "Almost there" : name)
                    .font(.mlSerif(23))
                    .foregroundColor(reached ? .mlOnClay : Color.dn("#8C7B70", "#9C8878"))
            }
            Spacer()
            Text(doneCount > 0 ? "\(doneCount)/\(last - n + 1)" : "Days \(n)–\(last)")
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(reached ? Color.mlOnClay.opacity(0.75) : Color.dn("#A8988C", "#86746A"))
        }
        .padding(.horizontal, 20)
        .frame(height: 76)
        .background(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(reached
                      ? AnyShapeStyle(LinearGradient(colors: [Color(hex: "#B9644A"), Color(hex: "#A5543B")], startPoint: .topLeading, endPoint: .bottomTrailing))
                      : AnyShapeStyle(Color.dn("#EADFD2", "#352A24")))
                .shadow(color: Color.mlClay.opacity(reached ? 0.25 : 0), radius: 14, y: 10)
        )
    }

    // MARK: One day on the path

    private func row(_ day: JourneyDay) -> some View {
        let n = day.dayNumber
        let st = state(n)
        let off = PathLayout.offset(n, total: total)
        let milestone = PathMilestone.kind(day: n, total: total)
        let labelOnLeft = off >= 0
        let prevOff: CGFloat? = PathLayout.startsWeek(n) ? nil : PathLayout.offset(n - 1, total: total)

        return ZStack {
            // Dotted path from the stone above
            if let prevOff {
                DottedSegment(from: prevOff, to: off, rowHeight: PathLayout.rowHeight)
                    .stroke(st == .locked ? Color.dn("#E3D6C8", "#45372F") : Color(hex: "#D9A58C"),
                            style: StrokeStyle(lineWidth: 7, lineCap: .round, dash: [0.1, 16]))
                    .allowsHitTesting(false)
            }

            // Little painted things beside the path
            if n % 3 == 0 && st != .current {
                PathTree()
                    .frame(width: 40, height: 44)
                    .offset(x: labelOnLeft ? 152 : -152, y: 8)
                    .allowsHitTesting(false)
            }
            if n % 4 == 1 {
                PathFlowers()
                    .offset(x: labelOnLeft ? -120 : 120, y: 46)
                    .allowsHitTesting(false)
            }

            // Title beside the stone
            if n != total {
                VStack(alignment: labelOnLeft ? .trailing : .leading, spacing: 3) {
                    Text(day.title)
                        .font(.mlSerif(st == .current ? 16 : 14.5))
                        .foregroundColor(st == .locked ? Color.dn("#A8988C", "#86746A") : .mlInk)
                        .lineLimit(2)
                    Text(meta(n, st, milestone))
                        .font(.system(size: 11.5, weight: (st == .current || milestone != nil) ? .bold : .medium))
                        .foregroundColor(st == .current ? .mlClay : (milestone != nil ? Color.dn("#B07A2A", "#E0B067") : Color.dn("#8C7B70", "#9C8878")))
                }
                .multilineTextAlignment(labelOnLeft ? .trailing : .leading)
                .frame(width: 130, alignment: labelOnLeft ? .trailing : .leading)
                .offset(x: labelOnLeft ? off - 115 : off + 115)
            }

            // The stone
            Button {
                Haptics.tap()
                previewDay = day
            } label: {
                PathStone(number: n, state: st, milestone: milestone)
            }
            .buttonStyle(StonePressStyle())
            .offset(x: off)
            .accessibilityLabel("Day \(n), \(day.title), \(st == .done ? "done" : (st == .current ? "today" : "coming up"))")

            if st == .current {
                StartBubble()
                    .offset(x: off, y: -66)
                    .allowsHitTesting(false)
                MotherShape()
                    .fill(Color.dn("#6A5448", "#A89080"))
                    .frame(width: 30, height: 56)
                    .offset(x: labelOnLeft ? off + 76 : off - 76, y: -6)
                    .bobbing()
                    .allowsHitTesting(false)
                    .accessibilityHidden(true)
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: PathLayout.rowHeight + (milestone != nil ? 10 : 0))
        .overlay(alignment: .bottom) {
            if n == total {
                Text("Day \(n) · \(day.title)")
                    .font(.mlSerif(17))
                    .foregroundColor(Color.dn("#8C7B70", "#9C8878"))
                    .offset(y: 30)
            }
        }
    }

    private func meta(_ n: Int, _ st: PathStone.StoneState, _ m: PathMilestone?) -> String {
        if let m { return "Day \(n) · \(m.label)" }
        switch st {
        case .current: return "5 min · start here"
        case .done: return "Done"
        case .locked: return "Day \(n)"
        }
    }

    private var finish: some View {
        ZStack(alignment: .top) {
            PaintedScene(light: .reading, showMother: false, showCross: false, hillTop: 0.6, sunY: 0.5)
                .frame(height: 300)
            LinearGradient(colors: [.mlCream, Color.mlCream.opacity(0)], startPoint: .top, endPoint: .bottom)
                .frame(height: 140)
        }
        .padding(.top, 30)
        .accessibilityHidden(true)
    }
}

// MARK: - The stepping stone

struct PathStone: View {
    enum StoneState { case done, current, locked }

    let number: Int
    let state: StoneState
    let milestone: PathMilestone?
    var baseSize: CGFloat = 72

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var pulse = false

    private var size: CGFloat { milestone != nil ? baseSize + 10 : baseSize }

    private var colors: (top: Color, edge: Color) {
        if milestone != nil && state != .current {
            return state == .done ? (Color(hex: "#EDBE6A"), Color(hex: "#C08A3E"))
                                  : (Color.dn("#F6E7C8", "#4A3B26"), Color.dn("#E6CF9F", "#352A1B"))
        }
        switch state {
        case .done, .current: return (Color(hex: "#C9714F"), Color(hex: "#8A4430"))
        case .locked: return (Color.dn("#F3EADF", "#3A2F29"), Color.dn("#DDD0C0", "#2A211C"))
        }
    }

    var body: some View {
        let c = colors
        ZStack {
            if state == .current {
                Circle()
                    .stroke(Color.mlClay.opacity(0.25), lineWidth: 3)
                    .frame(width: size + 18, height: size + 18)
                Circle()
                    .stroke(Color.mlClay, lineWidth: 3)
                    .frame(width: size + 18, height: size + 18)
                    .scaleEffect(pulse ? 1.45 : 1)
                    .opacity(pulse ? 0 : 0.55)
            }
            Circle().fill(c.edge)
                .frame(width: size, height: size)
                .offset(y: 7)
            Circle().fill(c.top)
                .frame(width: size, height: size)
                .overlay(alignment: .topLeading) {
                    if state != .locked {
                        Ellipse()
                            .fill(Color.white.opacity(0.28))
                            .frame(width: size * 0.34, height: size * 0.18)
                            .rotationEffect(.degrees(-20))
                            .offset(x: size * 0.18, y: size * 0.12)
                    }
                }
                .shadow(color: Color(hex: "#6B3C28").opacity(state == .locked ? 0.08 : 0.22), radius: 11, y: 12)
            content
        }
        .frame(width: size + 22, height: size + 24)
        .onAppear {
            guard state == .current, !reduceMotion else { return }
            withAnimation(.easeOut(duration: 2).repeatForever(autoreverses: false)) { pulse = true }
        }
    }

    @ViewBuilder
    private var content: some View {
        if let m = milestone, state != .current {
            let ink = state == .done ? Color.mlOnClay : Color(hex: "#C9A15E")
            if m == .finish {
                CrossShape().fill(ink).frame(width: 16, height: 34)
            } else {
                Image(systemName: m.icon)
                    .font(.system(size: size * 0.32, weight: .semibold))
                    .foregroundColor(ink)
            }
        } else {
            switch state {
            case .done:
                Image(systemName: "checkmark")
                    .font(.system(size: size * 0.36, weight: .heavy))
                    .foregroundColor(.mlOnClay)
            case .current:
                Text("\(number)")
                    .font(.mlSerif(size * 0.42))
                    .foregroundColor(.mlOnClay)
            case .locked:
                Text("\(number)")
                    .font(.mlSerif(size * 0.36))
                    .foregroundColor(Color.dn("#B8A396", "#7E6C61"))
            }
        }
    }
}

private struct StonePressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.93 : 1)
            .offset(y: configuration.isPressed ? 4 : 0)
            .animation(.spring(response: 0.22, dampingFraction: 0.6), value: configuration.isPressed)
    }
}

private struct StartBubble: View {
    var body: some View {
        Text("START")
            .font(.system(size: 13, weight: .heavy))
            .tracking(0.8)
            .foregroundColor(.mlClay)
            .frame(width: 76, height: 34)
            .background(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(Color.mlPaper)
                    .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).strokeBorder(Color.dn("#EADFD2", "#352A24"), lineWidth: 2))
            )
            .overlay(alignment: .bottom) {
                Rectangle()
                    .fill(Color.mlPaper)
                    .frame(width: 11, height: 11)
                    .rotationEffect(.degrees(45))
                    .offset(y: 5)
            }
            .bobbing()
    }
}

/// The dotted line between two stones.
private struct DottedSegment: Shape {
    let from: CGFloat
    let to: CGFloat
    let rowHeight: CGFloat

    func path(in rect: CGRect) -> Path {
        let start = CGPoint(x: rect.midX + from, y: rect.midY - rowHeight + 46)
        let end = CGPoint(x: rect.midX + to, y: rect.midY - 46)
        var p = Path()
        p.move(to: start)
        let midY = (start.y + end.y) / 2
        p.addCurve(to: end, control1: CGPoint(x: start.x, y: midY), control2: CGPoint(x: end.x, y: midY))
        return p
    }
}

private struct PathTree: View {
    var body: some View {
        ZStack {
            Rectangle().fill(Color(hex: "#8C7462")).frame(width: 4, height: 16).offset(y: 14)
            Circle().fill(Color(hex: "#B7C29C")).frame(width: 30, height: 30).offset(y: -2)
            Circle().fill(Color(hex: "#93A583")).frame(width: 18, height: 18).offset(x: 8, y: 5)
        }
        .blur(radius: 0.4)
    }
}

private struct PathFlowers: View {
    var body: some View {
        ZStack {
            Circle().fill(Color(hex: "#E9A88E")).frame(width: 5, height: 5)
            Circle().fill(Color(hex: "#F3CF8A")).frame(width: 5, height: 5).offset(x: 9, y: 4)
            Circle().fill(Color(hex: "#E9A88E")).frame(width: 5, height: 5).offset(x: -8, y: 6)
            Circle().fill(Color(hex: "#FFF3DA")).frame(width: 5, height: 5).offset(x: 4, y: -6)
        }
    }
}

private struct Bobbing: ViewModifier {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var up = false
    func body(content: Content) -> some View {
        content
            .offset(y: up ? -5 : 0)
            .onAppear {
                guard !reduceMotion else { return }
                withAnimation(.easeInOut(duration: 1.3).repeatForever(autoreverses: true)) { up = true }
            }
    }
}

extension View {
    func bobbing() -> some View { modifier(Bobbing()) }
}

// MARK: - Tap a stone: quick preview

struct DayPreviewSheet: View {
    let day: JourneyDay
    let state: PathStone.StoneState
    let currentDay: Int?
    let milestone: PathMilestone?
    var onBegin: () -> Void

    private var teaser: String {
        let first = day.reflection.components(separatedBy: ". ").first ?? day.reflection
        return first.hasSuffix(".") ? first : first + "."
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Text("DAY \(day.dayNumber) · 5 MIN")
                    .font(.system(size: 11.5, weight: .bold))
                    .tracking(1.5)
                    .foregroundColor(.mlClay)
                Spacer()
                Text("Week \((day.dayNumber - 1) / 7 + 1)")
                    .font(.system(size: 12.5))
                    .foregroundColor(Color.dn("#8C7B70", "#9C8878"))
            }
            .padding(.top, 30)

            Text(day.title)
                .font(.mlSerif(28))
                .foregroundColor(.mlInk)
                .padding(.top, 6)
                .fixedSize(horizontal: false, vertical: true)

            Text(teaser)
                .font(.system(size: 15.5))
                .foregroundColor(.mlInkSoft)
                .lineSpacing(3)
                .lineLimit(3)
                .padding(.top, 8)

            HStack(spacing: 8) {
                tag(day.scriptureReference, bg: .mlClayTint, fg: Color.dn("#8A4430", "#E9A184"))
                tag("Verse · Reflect · Pray", bg: .mlSageTint, fg: Color.dn("#4B5E47", "#A7BE9F"))
                if let milestone {
                    tag(milestone.label, bg: .mlGoldTint, fg: Color.dn("#8A5F1E", "#E8C27A"))
                }
            }
            .padding(.top, 14)

            Spacer(minLength: 16)

            switch state {
            case .current:
                PrimaryButton("Begin Day \(day.dayNumber)", action: onBegin)
            case .done:
                PrimaryButton("Read again", light: true, action: onBegin)
            case .locked:
                HStack(spacing: 10) {
                    Image(systemName: "lock.fill")
                    Text("Opens after you finish Day \(max((currentDay ?? 1), day.dayNumber - 1)).")
                }
                .font(.system(size: 15, weight: .medium))
                .foregroundColor(.mlInkSoft)
                .frame(maxWidth: .infinity)
                .frame(height: 56)
                .background(Capsule().fill(Color.dn("#EFE5D8", "#33291F")))
            }
        }
        .padding(.horizontal, 24)
        .padding(.bottom, 14)
        .background(Color.mlCream.ignoresSafeArea())
    }

    private func tag(_ t: String, bg: Color, fg: Color) -> some View {
        Text(t)
            .font(.system(size: 12, weight: .semibold))
            .foregroundColor(fg)
            .lineLimit(1)
            .padding(.horizontal, 10)
            .frame(height: 28)
            .background(Capsule().fill(bg))
    }
}

// MARK: - Milestone surprise (Day 7, 14, 21 and the last day)

struct MilestoneView: View {
    let kind: PathMilestone
    let day: JourneyDay
    let total: Int
    let journeyTitle: String
    var onDone: () -> Void

    @StateObject private var saved = SavedPromisesStore.shared
    @State private var shown = false
    private let name = OnboardingAnswers().trimmedName
    @Environment(\.requestReview) private var requestReview

    private var content: (label: String, title: String, accent: String, sub: String, letter: String, verse: String, ref: String) {
        let dear = name.isEmpty ? "Dear friend," : "Dear \(name),"
        let you = name.isEmpty ? "" : "\(name)."
        switch kind {
        case .letter:
            return ("DAY 7 · WEEK ONE DONE", "A whole week", name.isEmpty ? "." : ", \(you)",
                    "You found a letter on the path. It’s yours to keep.",
                    "\(dear) seven days ago you started \(journeyTitle). Look at you, still showing up. Keep being gentle with yourself. He is.",
                    "Being confident of this very thing, that he which hath begun a good work in you will perform it until the day of Jesus Christ.",
                    "Philippians 1:6")
        case .halfway:
            return ("DAY 14 · HALFWAY", "Halfway there", name.isEmpty ? "." : ", \(you)",
                    "You planted a flag on the path today.",
                    "\(dear) fourteen days. Some were easy and some were hard, and you came back anyway. That is faithfulness. Keep going.",
                    "And let us not be weary in well doing: for in due season we shall reap, if we faint not.",
                    "Galatians 6:9")
        case .keepsake:
            return ("DAY 21 · THREE WEEKS", "Three weeks", " with God.",
                    "A keepsake for you. Save it, or send it to a mom who needs it.",
                    "\(name.isEmpty ? "A blessing for you" : "A blessing for you, \(name)"), to keep on your phone and read on the hard days.",
                    "The LORD bless thee, and keep thee: The LORD make his face shine upon thee, and be gracious unto thee: The LORD lift up his countenance upon thee, and give thee peace.",
                    "Numbers 6:24-26")
        case .finish:
            return ("DAY \(total) · JOURNEY COMPLETE", "You finished", name.isEmpty ? "." : ", \(you)",
                    "\(total) days with God. That is a gift to your whole home.",
                    "\(dear) you did it. Not perfectly, but faithfully. God was with you every single day, and He is not done yet.",
                    "The LORD thy God in the midst of thee is mighty; he will save, he will rejoice over thee with joy; he will rest in his love, he will joy over thee with singing.",
                    "Zephaniah 3:17")
        }
    }

    var body: some View {
        let c = content
        let promise = MomPromise(situation: "\(journeyTitle): \(kind.label)", reflection: c.letter,
                                 verse: c.verse, reference: c.ref, category: "Keepsake")
        let isSaved = saved.isSaved(situation: promise.situation, verse: promise.verse)

        ZStack(alignment: .top) {
            Color.mlCream.ignoresSafeArea()
            PaintedScene(light: .reading, showCross: kind == .finish, motherX: 0.5, crossX: 0.7, hillTop: 0.72, sunY: 0.42,
                         fadeTo: .mlCream, fadeStart: 0.5)
                .frame(height: 400)
                .ignoresSafeArea(edges: .top)
            PetalShowerLoop()
                .ignoresSafeArea()
                .allowsHitTesting(false)

            VStack(spacing: 0) {
                Text(c.label)
                    .font(.system(size: 12, weight: .bold))
                    .tracking(2)
                    .foregroundColor(.mlClay)
                    .padding(.top, 40)
                    .rise(shown)
                Spacer(minLength: 0)

                (Text(c.title).foregroundColor(.mlInk)
                 + Text(c.accent).italic().foregroundColor(.mlClay))
                    .font(.mlSerif(36))
                    .multilineTextAlignment(.center)
                    .rise(shown, delay: 0.3)
                Text(c.sub)
                    .font(.system(size: 16))
                    .foregroundColor(.mlInkSoft)
                    .multilineTextAlignment(.center)
                    .padding(.top, 8)
                    .padding(.horizontal, 16)
                    .rise(shown, delay: 0.4)

                // The letter
                VStack(alignment: .leading, spacing: 12) {
                    Text(c.letter)
                        .font(.mlSerif(18).italic())
                        .foregroundColor(Color.dn("#3A2E29", "#EADCCD"))
                        .lineSpacing(4)
                        .fixedSize(horizontal: false, vertical: true)
                    Rectangle()
                        .fill(Color.dn("#E3D6C8", "#45372F"))
                        .frame(height: 1)
                    Text("“\(c.verse)”")
                        .font(.mlSerif(15))
                        .foregroundColor(.mlInkSoft)
                        .lineSpacing(2)
                        .fixedSize(horizontal: false, vertical: true)
                    Text("\(c.ref.uppercased()) · KJV")
                        .font(.system(size: 11, weight: .bold))
                        .tracking(1.3)
                        .foregroundColor(Color.dn("#8C7B70", "#9C8878"))
                }
                .padding(.horizontal, 22)
                .padding(.top, 28)
                .padding(.bottom, 20)
                .background(
                    UnevenRoundedRectangle(topLeadingRadius: 6, bottomLeadingRadius: 22, bottomTrailingRadius: 22, topTrailingRadius: 6, style: .continuous)
                        .fill(Color.mlPaper)
                        .shadow(color: Color(hex: "#6B3C28").opacity(0.2), radius: 24, y: 16)
                )
                .overlay(alignment: .top) {
                    Circle()
                        .fill(Color.mlClay)
                        .frame(width: 40, height: 40)
                        .overlay(CrossShape().fill(Color.mlPaper).frame(width: 10, height: 20))
                        .shadow(color: Color.mlClay.opacity(0.35), radius: 8, y: 4)
                        .offset(y: -20)
                }
                .rotationEffect(.degrees(-1.2))
                .padding(.horizontal, 8)
                .padding(.top, 24)
                .scaleEffect(shown ? 1 : 0.85)
                .opacity(shown ? 1 : 0)
                .animation(.spring(response: 0.6, dampingFraction: 0.7).delay(0.6), value: shown)

                HStack(spacing: 10) {
                    Button {
                        Haptics.tap()
                        saved.toggle(promise)
                    } label: {
                        Image(systemName: isSaved ? "heart.fill" : "heart")
                            .font(.system(size: 19, weight: .semibold))
                            .foregroundColor(.mlClay)
                            .frame(width: 56, height: 56)
                            .background(Circle().fill(Color.mlClayTint))
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(isSaved ? "Saved" : "Save")

                    ShareLink(item: "“\(c.verse)” \(c.ref) KJV\n\nShared from Bible for Moms") {
                        Image(systemName: "square.and.arrow.up")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(.mlClay)
                            .frame(width: 56, height: 56)
                            .background(Circle().fill(Color.mlClayTint))
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Share")

                    PrimaryButton(kind == .finish ? "Done" : "Keep going", action: onDone)
                }
                .padding(.top, 26)
                .padding(.bottom, 12)
                .rise(shown, delay: 1.0)
            }
            .padding(.horizontal, 22)
        }
        .onAppear {
            Haptics.success()
            shown = true
            ReviewAsk.afterFirstWin { requestReview() }
        }
    }
}

/// Soft petals that keep drifting up and away.
private struct PetalShowerLoop: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        if reduceMotion {
            Color.clear
        } else {
            TimelineView(.animation) { timeline in
                Canvas { ctx, size in
                    guard size.width > 1, size.height > 1 else { return }
                    let t = timeline.date.timeIntervalSinceReferenceDate
                    var rng = SeededRandom(seed: 11)
                    let colors = [Color(hex: "#E9A88E"), Color(hex: "#F3CF8A"), Color(hex: "#F6D5C8"), Color(hex: "#D9A58C")]
                    for i in 0..<24 {
                        let x0 = rng.next() * size.width
                        let speed = 18 + rng.next() * 26
                        let phase = rng.next() * 100
                        let y = size.height * 0.75 - CGFloat((t * speed + phase * 10).truncatingRemainder(dividingBy: Double(size.height * 0.75)))
                        let x = x0 + CGFloat(sin(t * 0.8 + phase) * 14)
                        let fade = min(1, max(0, Double(y / (size.height * 0.2))))
                        var c = ctx
                        c.translateBy(x: x, y: y)
                        c.rotate(by: .radians(t * 0.9 + phase))
                        c.opacity = 0.85 * fade
                        c.fill(Path(ellipseIn: CGRect(x: -4, y: -6, width: 8, height: 12)), with: .color(colors[i % colors.count]))
                    }
                }
            }
        }
    }
}

// MARK: - Onboarding: show her path before the paywall

struct OnboardingPathView: View {
    @ObservedObject var answers: OnboardingAnswers
    var onContinue: () -> Void

    @State private var shown = false
    @State private var days: [JourneyDay] = []
    @State private var title = ""
    @State private var totalDays = 30
    @State private var journeyCount = 29

    private let xs: [CGFloat] = [-35, 37, 67, 37, -45]
    private let chips = ["Sleepless nights", "Burnout", "Marriage", "Grief", "Raising kids in faith", "Worry"]

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("YOUR PATH")
                .font(.system(size: 12, weight: .bold))
                .tracking(2)
                .foregroundColor(.mlClay)
                .padding(.top, 24)
                .rise(shown)
            (Text("\(totalDays) days to ").foregroundColor(.mlInk)
             + Text("\(answers.focusWord),").italic().foregroundColor(.mlClay)
             + Text(" one small step at a time.").foregroundColor(.mlInk))
                .font(.mlSerif(34))
                .padding(.top, 8)
                .fixedSize(horizontal: false, vertical: true)
                .rise(shown, delay: 0.1)
            if !title.isEmpty {
                Text("\(title) · 5 min a day")
                    .font(.system(size: 15.5))
                    .foregroundColor(.mlInkSoft)
                    .padding(.top, 8)
                    .rise(shown, delay: 0.2)
            }

            // A short piece of her path
            VStack(spacing: 0) {
                ForEach(Array(previewItems.enumerated()), id: \.offset) { i, item in
                    previewRow(i, item)
                }
            }
            .frame(maxWidth: .infinity)
            .padding(.top, 14)

            Spacer(minLength: 8)

            (Text("+ \(journeyCount) more journeys").bold().foregroundColor(.mlInk)
             + Text(" for every season").foregroundColor(.mlInkSoft))
                .font(.system(size: 13.5))
                .rise(shown, delay: 1.6)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(chips, id: \.self) { c in
                        Text(c)
                            .font(.system(size: 13.5))
                            .foregroundColor(.mlInkSoft)
                            .padding(.horizontal, 14)
                            .frame(height: 34)
                            .background(Capsule().fill(Color.mlPaper))
                            .overlay(Capsule().strokeBorder(Color.dn("#EADFD2", "#352A24")))
                    }
                }
            }
            .padding(.top, 10)
            .rise(shown, delay: 1.7)

            PrimaryButton("Start my path", action: onContinue)
                .padding(.top, 18)
                .padding(.bottom, 12)
                .rise(shown, delay: 1.9)
        }
        .padding(.horizontal, 24)
        .onAppear {
            load()
            shown = true
        }
    }

    private struct Item {
        let number: Int
        let title: String
        let meta: String
        let milestone: PathMilestone?
    }

    private var previewItems: [Item] {
        guard !days.isEmpty else { return [] }
        var list: [Item] = days.prefix(4).map {
            Item(number: $0.dayNumber, title: $0.title,
                 meta: $0.dayNumber == 1 ? "\(answers.reminderIsEvening ? "Tonight" : "Today") · 5 min" : ($0.dayNumber == 2 ? "Tomorrow" : "Day \($0.dayNumber)"),
                 milestone: nil)
        }
        if totalDays >= 7 {
            list.append(Item(number: 7, title: "A letter for you", meta: "Day 7 surprise", milestone: .letter))
        }
        return list
    }

    private func previewRow(_ i: Int, _ item: Item) -> some View {
        let x = xs[min(i, xs.count - 1)]
        let labelOnLeft = x > 0
        let isFirst = i == 0
        return ZStack {
            if i > 0 {
                DottedSegment(from: xs[i - 1], to: x, rowHeight: 82)
                    .trim(from: 0, to: shown ? 1 : 0)
                    .stroke(Color.dn("#E3D6C8", "#45372F"), style: StrokeStyle(lineWidth: 6, lineCap: .round, dash: [0.1, 14]))
                    .animation(.easeOut(duration: 0.5).delay(0.4 + Double(i) * 0.2), value: shown)
            }
            VStack(alignment: labelOnLeft ? .trailing : .leading, spacing: 2) {
                Text(item.title)
                    .font(.mlSerif(16))
                    .foregroundColor(isFirst ? .mlInk : Color.dn("#7A6A60", "#A8968A"))
                    .lineLimit(2)
                Text(item.meta)
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(isFirst ? .mlClay : (item.milestone != nil ? Color.dn("#B07A2A", "#E0B067") : Color.dn("#8C7B70", "#9C8878")))
            }
            .multilineTextAlignment(labelOnLeft ? .trailing : .leading)
            .frame(width: 150, alignment: labelOnLeft ? .trailing : .leading)
            .offset(x: labelOnLeft ? x - 112 : x + 112)
            .opacity(shown ? 1 : 0)
            .animation(.easeOut(duration: 0.5).delay(0.6 + Double(i) * 0.2), value: shown)

            PathStone(number: item.number, state: isFirst ? .current : .locked, milestone: item.milestone, baseSize: 60)
                .offset(x: x)
                .scaleEffect(shown ? 1 : 0.4)
                .opacity(shown ? 1 : 0)
                .animation(.spring(response: 0.5, dampingFraction: 0.6).delay(0.5 + Double(i) * 0.2), value: shown)

            if isFirst {
                MotherShape()
                    .fill(Color.dn("#6A5448", "#A89080"))
                    .frame(width: 26, height: 50)
                    .offset(x: x - 66, y: -4)
                    .bobbing()
                    .opacity(shown ? 1 : 0)
                    .animation(.easeOut(duration: 0.6).delay(1.2), value: shown)
                    .accessibilityHidden(true)
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: 82)
    }

    private func load() {
        let id = JourneyStore.journeyID(for: answers.values(OBKey.moreOf))
        days = JourneyService.shared.loadJourneyDays(for: id).sorted { $0.dayNumber < $1.dayNumber }
        let journeys = JourneyService.shared.loadJourneys()
        if let j = journeys.first(where: { $0.id == id }) {
            title = j.title
            totalDays = j.durationDays
        } else {
            totalDays = max(days.count, 7)
        }
        journeyCount = max(journeys.count - 1, 1)
    }
}
