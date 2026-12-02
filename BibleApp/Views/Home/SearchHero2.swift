//
//  SearchViews.swift
//  Bible for Moms
//
//  "What are you carrying today?"
//  • TodaySearchHero: the big search area at the top of Today
//  • SearchFlowView: typing, then her guidance page
//  • GuidanceResultView: a word for her, KJV verses, a prayer, one small thing, keep going
//  • CrisisSupportView: shown instead of results for crisis words (never limited)
//

import SwiftUI

// MARK: - What opens the search screen

struct SearchLaunch: Identifiable {
    let id = UUID()
    var text: String = ""
    var submit: Bool = false          // run the search right away (a tapped idea)
    var reopen: SearchEntry? = nil    // open a past search (does not count)
}

// MARK: - Top of Today

struct TodaySearchHero: View {
    let name: String
    var dark: Bool = false

    @StateObject private var store = SearchStore.shared
    @State private var launch: SearchLaunch?
    @State private var thanks = false
    @State private var headline = HeroLine.pick(name: "", hadSearchYesterday: false, hasSearched: false)

    private var ink: Color { dark ? Color(hex: "#F6EADF") : .mlInk }
    private var soft: Color { dark ? Color(hex: "#BFA898") : .mlInkSoft }
    private var accent: Color { dark ? Color(hex: "#F0A882") : .mlClay }
    private var field: Color { dark ? Color(hex: "#2B211C") : .mlPaper }

    var body: some View {
        VStack(spacing: 0) {
            (Text(headline.lead).foregroundColor(ink)
             + Text(headline.accent).italic().foregroundColor(accent))
                .font(.mlSerif(34))
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, 24)

            // The search field (opens the search screen)
            Button {
                Haptics.tap()
                launch = SearchLaunch()
            } label: {
                HStack(spacing: 10) {
                    TypewriterPlaceholder(lines: dark ? HeroPrompts.night : HeroPrompts.day,
                                          color: dark ? Color(hex: "#8E7A6D") : Color(hex: "#A8988C"),
                                          cursor: accent)
                    Spacer(minLength: 8)
                    PulsingArrow(dark: dark)
                }
                .padding(.leading, 22)
                .padding(.trailing, 9)
                .frame(height: 66)
                .background(Capsule().fill(field))
                .overlay(ShimmerSweep(every: 7, dark: dark).clipShape(Capsule()).allowsHitTesting(false))
                .overlay(Capsule().strokeBorder(Color.white.opacity(dark ? 0.06 : 0.9)))
                .shadow(color: Color(hex: "#6B3C28").opacity(dark ? 0.3 : 0.18), radius: 20, y: 12)
            }
            .buttonStyle(.plain)
            .padding(.horizontal, 18)
            .padding(.top, 20)
            .accessibilityLabel("Search. What are you carrying today?")

            if let y = store.yesterdayEntry {
                yesterdayCard(y)
                    .padding(.horizontal, 20)
                    .padding(.top, 16)
            } else {
                HStack(spacing: 6) {
                    Image(systemName: "heart").font(.system(size: 11, weight: .bold))
                    Text("MOMS OFTEN BRING")
                        .font(.system(size: 11.5, weight: .bold))
                        .tracking(1.6)
                }
                .foregroundColor(accent)
                .padding(.top, 18)

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(GuidanceTopics.starters, id: \.self) { s in
                            Button {
                                Haptics.select()
                                launch = SearchLaunch(text: s, submit: true)
                            } label: {
                                Text(s)
                                    .font(.system(size: 14.5))
                                    .foregroundColor(ink)
                                    .padding(.horizontal, 15)
                                    .frame(height: 38)
                                    .background(Capsule().fill(field.opacity(0.85)))
                                    .overlay(Capsule().strokeBorder(dark ? Color.white.opacity(0.08) : Color(hex: "#EADFD2")))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal, 20)
                }
                .padding(.top, 10)
            }
        }
        .background(alignment: .top) {
            // A soft wave of sunshine (or moonlight at night) every 7 seconds
            LightBloom(every: 7, dark: dark)
                .offset(y: -40)
                .allowsHitTesting(false)
        }
        .task { await MetaTracking.askToTrackOnce() }
        .onAppear {
            store.refreshDay()
            // Picked once when Today appears, so it never changes while she's looking
            headline = HeroLine.pick(name: name,
                                     hadSearchYesterday: store.yesterdayEntry != nil,
                                     hasSearched: !store.history.isEmpty)
        }
        .onChange(of: name) { _, n in
            headline = HeroLine.pick(name: n, hadSearchYesterday: store.yesterdayEntry != nil,
                                     hasSearched: !store.history.isEmpty)
        }
        .fullScreenCover(item: $launch) { l in
            SearchFlowView(launch: l)
        }
    }

    // Next morning: "Yesterday you brought…"
    private func yesterdayCard(_ entry: SearchEntry) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 7) {
                Image(systemName: "clock.arrow.circlepath").font(.system(size: 12, weight: .semibold))
                Text("YESTERDAY: “\(entry.text.uppercased())”")
                    .font(.system(size: 11, weight: .bold))
                    .tracking(1.3)
                    .lineLimit(1)
            }
            .foregroundColor(accent)
            Text(thanks ? "Thank you for telling Him. He's with you today too." : "New mercies today. How's your heart?")
                .font(.mlSerif(17))
                .foregroundColor(ink)
            if !thanks {
                HStack(spacing: 8) {
                    checkInChip("Better") { answered() }
                    checkInChip("Still hard") {
                        store.answerCheckIn()
                        launch = SearchLaunch(reopen: entry)
                    }
                    checkInChip("Much better") { answered() }
                }
                .padding(.top, 4)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 22, style: .continuous).fill(field.opacity(0.92)))
        .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).strokeBorder(dark ? Color.white.opacity(0.08) : Color(hex: "#EFE4D6")))
        .shadow(color: Color(hex: "#6B3C28").opacity(dark ? 0 : 0.10), radius: 13, y: 8)
    }

    private func answered() {
        Haptics.success()
        withAnimation(.easeInOut) { thanks = true }
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.2) {
            withAnimation(.easeInOut) { store.answerCheckIn() }
        }
    }

    private func checkInChip(_ t: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(t)
                .font(.system(size: 13.5, weight: .medium))
                .foregroundColor(dark ? Color(hex: "#F0A882") : Color(hex: "#8A4430"))
                .padding(.horizontal, 13)
                .frame(height: 32)
                .background(Capsule().fill(dark ? Color.white.opacity(0.07) : Color.mlClayTint))
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Hero motion: typing placeholder, arrow pulse, shimmer, light bloom

enum HeroPrompts {
    static let day = [
        "I'm so tired lately…",
        "I yelled at my kids again…",
        "I feel so alone…",
        "I'm worried about my son…",
        "My marriage feels distant…",
        "I'm so thankful today…",
        "I feel far from God…"
    ]
    static let night = [
        "I can't sleep…",
        "Today was a lot…",
        "I'm worried about tomorrow…",
        "I yelled today and I feel awful…",
        "I just need peace tonight…",
        "I'm thankful for today…"
    ]
}

/// Types a line, waits, deletes it, then types the next one.
struct TypewriterPlaceholder: View {
    let lines: [String]
    let color: Color
    let cursor: Color

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var shown = ""
    @State private var blink = false
    @State private var task: Task<Void, Never>?

    var body: some View {
        HStack(spacing: 1) {
            Text(shown.isEmpty ? " " : shown)
                .font(.mlSerif(18).italic())
                .foregroundColor(color)
                .lineLimit(1)
            if !reduceMotion {
                RoundedRectangle(cornerRadius: 1)
                    .fill(cursor)
                    .frame(width: 2, height: 20)
                    .opacity(blink ? 0 : 0.8)
            }
        }
        .accessibilityHidden(true)
        .onAppear {
            if reduceMotion { shown = lines.first ?? ""; return }
            withAnimation(.easeInOut(duration: 0.55).repeatForever(autoreverses: true)) { blink = true }
            task = Task { await loop() }
        }
        .onDisappear { task?.cancel() }
    }

    @MainActor
    private func loop() async {
        var i = Int.random(in: 0..<max(lines.count, 1))
        while !Task.isCancelled {
            let line = lines[i % lines.count]
            for ch in line {
                if Task.isCancelled { return }
                shown.append(ch)
                try? await Task.sleep(nanoseconds: UInt64.random(in: 45_000_000...85_000_000))
            }
            try? await Task.sleep(nanoseconds: 2_200_000_000)
            while !shown.isEmpty {
                if Task.isCancelled { return }
                shown.removeLast()
                try? await Task.sleep(nanoseconds: 22_000_000)
            }
            try? await Task.sleep(nanoseconds: 450_000_000)
            i += 1
        }
    }
}

/// The up-arrow button with a soft ring that breathes out.
struct PulsingArrow: View {
    let dark: Bool
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var pulse = false

    var body: some View {
        ZStack {
            Circle()
                .stroke(dark ? Color(hex: "#E08A64") : Color.mlClay, lineWidth: 2)
                .frame(width: 48, height: 48)
                .scaleEffect(pulse ? 1.45 : 1)
                .opacity(pulse ? 0 : 0.5)
            Image(systemName: "arrow.up")
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(.mlPaper)
                .frame(width: 48, height: 48)
                .background(Circle().fill(dark ? Color(hex: "#E08A64") : Color.mlClay))
                .shadow(color: Color.mlClay.opacity(0.35), radius: 9, y: 6)
        }
        .onAppear {
            guard !reduceMotion else { return }
            withAnimation(.easeOut(duration: 2.2).repeatForever(autoreverses: false)) { pulse = true }
        }
    }
}

/// A band of light that glides across the search field every few seconds.
struct ShimmerSweep: View {
    let every: Double
    let dark: Bool
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        if reduceMotion {
            Color.clear
        } else {
            TimelineView(.animation) { tl in
                GeometryReader { geo in
                    let t = tl.date.timeIntervalSinceReferenceDate.truncatingRemainder(dividingBy: every)
                    let p = min(t / 1.3, 1)          // sweep takes 1.3s, then rests
                    LinearGradient(colors: [.clear, Color.white.opacity(dark ? 0.10 : 0.75), .clear],
                                   startPoint: .leading, endPoint: .trailing)
                        .frame(width: geo.size.width * 0.35)
                        .rotationEffect(.degrees(12))
                        .offset(x: -geo.size.width * 0.4 + p * geo.size.width * 1.45)
                        .opacity(t < 1.3 ? 1 : 0)
                }
            }
        }
    }
}

/// A soft wave of sunshine (moonlight at night) that swells every few seconds.
struct LightBloom: View {
    let every: Double
    let dark: Bool
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        if reduceMotion {
            Color.clear.frame(height: 1)
        } else {
            TimelineView(.animation) { tl in
                let t = tl.date.timeIntervalSinceReferenceDate.truncatingRemainder(dividingBy: every)
                // Rise over 1.6s, fade over 2.4s, then rest
                let k: Double = t < 1.6 ? t / 1.6 : (t < 4 ? 1 - (t - 1.6) / 2.4 : 0)
                let eased = k * k * (3 - 2 * k)
                Circle()
                    .fill(RadialGradient(colors: [(dark ? Color(hex: "#FFF1D6") : Color(hex: "#FFE3AE")).opacity(dark ? 0.35 : 0.85), .clear],
                                         center: .center, startRadius: 4, endRadius: 170))
                    .frame(width: 340, height: 340)
                    .scaleEffect(0.85 + eased * 0.3)
                    .opacity(eased)
                    .blendMode(dark ? .screen : .plusLighter)
            }
            .frame(height: 1, alignment: .top)
        }
    }
}

// MARK: - The headline on Today, a little different each day

/// Always "[Name], what are you carrying today?" until her first search.
/// After that it changes with the time of day and rotates day to day.
struct HeroLine: Equatable {
    let lead: String
    let accent: String   // the soft italic word(s) at the end

    // (question without the name, italic ending)
    private static let morning: [(String, String)] = [
        ("what are you carrying ", "today?"),
        ("what's on your heart this ", "morning?"),
        ("what do you need from God ", "today?")
    ]
    private static let afternoon: [(String, String)] = [
        ("how's your day really ", "going?"),
        ("what's weighing on you right ", "now?"),
        ("what can you hand to God ", "today?")
    ]
    private static let evening: [(String, String)] = [
        ("what are you carrying ", "tonight?"),
        ("what's on your heart ", "tonight?"),
        ("what do you want to lay ", "down?")
    ]

    static func pick(name: String, hadSearchYesterday: Bool, hasSearched: Bool, now: Date = Date()) -> HeroLine {
        let line: (String, String)
        if !hasSearched {
            line = ("what are you carrying ", "today?")
        } else if hadSearchYesterday {
            line = ("how's your heart ", "today?")
        } else {
            let hour = Calendar.current.component(.hour, from: now)
            let set = (5..<12).contains(hour) ? morning : ((12..<17).contains(hour) ? afternoon : evening)
            let day = Calendar.current.ordinality(of: .day, in: .year, for: now) ?? 0
            line = set[day % set.count]
        }
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let lead = trimmed.isEmpty
            ? line.0.prefix(1).uppercased() + line.0.dropFirst()
            : "\(trimmed), \(line.0)"
        return HeroLine(lead: lead, accent: line.1)
    }
}

// MARK: - Typing + results

struct SearchFlowView: View {
    let launch: SearchLaunch

    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var purchases: PurchaseViewModel
    @StateObject private var store = SearchStore.shared
    @State private var query = ""
    @State private var result: ResultRoute?
    @State private var crisis: GuidanceEngine.Crisis?
    @State private var started = false
    @FocusState private var focused: Bool

    struct ResultRoute: Identifiable, Hashable {
        let id = UUID()
        let text: String
        let topic: GuidanceTopic
        let locked: Bool
    }

    private var matches: [GuidanceTopic] { Array(GuidanceEngine.match(query).prefix(3)) }

    var body: some View {
        NavigationStack {
            ZStack(alignment: .top) {
                Color.mlCream.ignoresSafeArea()
                RadialGradient(colors: [Color(hex: "#F6D7C3"), Color.mlCream.opacity(0)],
                               center: .top, startRadius: 10, endRadius: 320)
                    .frame(height: 260)
                    .ignoresSafeArea()

                VStack(spacing: 0) {
                    searchBar
                        .padding(.horizontal, 20)
                        .padding(.top, 10)
                    ScrollView(showsIndicators: false) {
                        suggestions
                            .padding(.horizontal, 24)
                            .padding(.top, 18)
                            .padding(.bottom, 40)
                    }
                    .scrollDismissesKeyboard(.interactively)
                }
            }
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(item: $result) { r in
                GuidanceResultView(text: r.text, topic: r.topic, locked: r.locked) { newText in
                    submit(newText)
                }
            }
            .fullScreenCover(item: Binding(get: { crisis.map { CrisisBox(kind: $0) } }, set: { crisis = $0?.kind })) { box in
                CrisisSupportView(kind: box.kind)
            }
        }
        .tint(.mlClay)
        .onAppear(perform: start)
    }

    private struct CrisisBox: Identifiable { let kind: GuidanceEngine.Crisis; var id: String { "\(kind)" } }

    // MARK: Search bar

    private var searchBar: some View {
        HStack(spacing: 10) {
            HStack(spacing: 10) {
                Image(systemName: "magnifyingglass")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.mlClay)
                TextField("What are you carrying today?", text: $query, axis: .vertical)
                    .font(.system(size: 17))
                    .foregroundColor(.mlInk)
                    .lineLimit(1...3)
                    .focused($focused)
                    .submitLabel(.search)
                    .onSubmit { submit(query) }
                    .onChange(of: query) { _, new in
                        // The return key on a multi-line field adds a newline; treat it as search
                        if new.contains("\n") {
                            query = new.replacingOccurrences(of: "\n", with: "")
                            submit(query)
                        }
                    }
                if !query.isEmpty {
                    Button {
                        submit(query)
                    } label: {
                        Image(systemName: "arrow.up")
                            .font(.system(size: 15, weight: .bold))
                            .foregroundColor(.mlPaper)
                            .frame(width: 36, height: 36)
                            .background(Circle().fill(Color.mlClay))
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Search")
                }
            }
            .padding(.leading, 16)
            .padding(.trailing, 8)
            .frame(minHeight: 54)
            .background(Capsule().fill(Color.mlPaper))
            .overlay(Capsule().strokeBorder(Color.mlClay, lineWidth: 1.5))
            .shadow(color: Color.mlClay.opacity(0.10), radius: 6)

            Button("Cancel") { dismiss() }
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(.mlClay)
        }
    }

    // MARK: Suggestions while typing

    @ViewBuilder
    private var suggestions: some View {
        VStack(alignment: .leading, spacing: 0) {
            if !matches.isEmpty {
                sectionLabel("GOD'S WORD FOR THIS")
                ForEach(matches) { t in
                    row(icon: "leaf", title: t.title, sub: t.subtitle) { submit(query.isEmpty ? t.title : query, topic: t) }
                }
                Spacer().frame(height: 24)
            }

            if !store.history.isEmpty {
                sectionLabel("YOU'VE BROUGHT TO GOD")
                ForEach(store.history.prefix(query.isEmpty ? 5 : 2)) { e in
                    row(icon: "clock.arrow.circlepath", title: e.text, sub: SearchStore.when(e.date)) { open(e) }
                }
                Spacer().frame(height: 24)
            }

            sectionLabel("OTHER MOMS OFTEN BRING")
            FlowChips(items: ["I'm so tired", "Lonely", "My marriage", "Waiting for a baby", "Worried about my child", "Money worries", "Can't sleep", "Mom guilt"]) { s in
                submit(s)
            }
            .padding(.top, 12)

            if let left = store.leftToday(isPremium: purchases.isPremium) {
                Text(left == 0 ? "You've used today's free searches. 3 more tomorrow."
                     : "\(left) of \(SearchStore.freePerDay) free searches left today")
                    .font(.system(size: 13))
                    .foregroundColor(Color(hex: "#8C7B70"))
                    .frame(maxWidth: .infinity)
                    .padding(.top, 30)
            }
        }
    }

    private func sectionLabel(_ t: String) -> some View {
        Text(t)
            .font(.system(size: 11.5, weight: .bold))
            .tracking(1.6)
            .foregroundColor(Color(hex: "#8C7B70"))
            .padding(.bottom, 4)
    }

    private func row(icon: String, title: String, sub: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 14) {
                Image(systemName: icon)
                    .font(.system(size: 15, weight: .medium))
                    .foregroundColor(.mlClay)
                    .frame(width: 38, height: 38)
                    .background(Circle().fill(Color.mlClayTint))
                VStack(alignment: .leading, spacing: 1) {
                    Text(title)
                        .font(.system(size: 16))
                        .foregroundColor(.mlInk)
                        .lineLimit(1)
                    Text(sub)
                        .font(.system(size: 13))
                        .foregroundColor(Color(hex: "#8C7B70"))
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(Color(hex: "#C9B3A3"))
            }
            .padding(.vertical, 11)
            .overlay(alignment: .bottom) { Rectangle().fill(Color(hex: "#EFE4D6")).frame(height: 1) }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    // MARK: Actions

    private func start() {
        guard !started else { return }
        started = true
        store.refreshDay()
        if let e = launch.reopen {
            open(e)
        } else if launch.submit {
            submit(launch.text)
        } else {
            query = launch.text
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) { focused = true }
        }
    }

    /// A new search. Crisis words go straight to help and never count.
    private func submit(_ text: String, topic: GuidanceTopic? = nil) {
        let clean = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !clean.isEmpty else { return }
        focused = false
        if let c = GuidanceEngine.crisis(in: clean) {
            Haptics.tap()
            crisis = c
            return
        }
        let t = topic ?? GuidanceEngine.best(clean)
        let full = store.canSearch(isPremium: purchases.isPremium)
        if full { store.countSearch() }
        store.remember(clean, topic: t)
        Haptics.tap()
        result = ResultRoute(text: clean, topic: t, locked: !full)
    }

    /// A past search. Opening it again is always free.
    private func open(_ e: SearchEntry) {
        guard let t = GuidanceEngine.topic(id: e.topicID) else { return }
        focused = false
        result = ResultRoute(text: e.text, topic: t, locked: false)
    }
}

// MARK: - Her guidance page

struct GuidanceResultView: View {
    let text: String
    let topic: GuidanceTopic
    let locked: Bool
    var onSearch: (String) -> Void

    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var purchases: PurchaseViewModel
    @StateObject private var saved = SavedPromisesStore.shared
    @StateObject private var store = SearchStore.shared
    @State private var verses: [(VerseRef, String)] = []
    @State private var showPaywall = false
    @State private var unlocked = false
    @State private var smallDone = false
    @State private var shown = false
    @State private var readRef: VerseRef?
    @State private var journey: Journey?

    private var isLocked: Bool { locked && !unlocked && !purchases.isPremium }

    var body: some View {
        ZStack(alignment: .bottom) {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 0) {
                    header
                        .padding(.horizontal, 24)
                        .padding(.top, 70)

                    Text("WHAT GOD SAYS")
                        .font(.system(size: 11.5, weight: .bold))
                        .tracking(1.6)
                        .foregroundColor(Color(hex: "#8C7B70"))
                        .padding(.horizontal, 24)
                        .padding(.top, 34)
                        .padding(.bottom, 12)

                    VStack(spacing: 14) {
                        ForEach(Array(verses.enumerated()), id: \.offset) { i, item in
                            verseCard(item.0, item.1)
                                .blur(radius: isLocked && i > 0 ? 8 : 0)
                                .rise(shown, delay: 0.15 + Double(i) * 0.1)
                        }
                    }
                    .padding(.horizontal, 20)

                    Group {
                        prayCard.padding(.top, 22)
                        smallThingCard.padding(.top, 14)
                        keepGoing.padding(.top, 34)
                    }
                    .padding(.horizontal, 20)
                    .blur(radius: isLocked ? 8 : 0)
                    .allowsHitTesting(!isLocked)

                    if let left = store.leftToday(isPremium: purchases.isPremium), !isLocked {
                        Text("\(left) of \(SearchStore.freePerDay) free searches left today")
                            .font(.system(size: 13))
                            .foregroundColor(Color(hex: "#8C7B70"))
                            .frame(maxWidth: .infinity)
                            .padding(.top, 30)
                    }
                    Spacer().frame(height: isLocked ? 380 : 60)
                }
            }
            .background(
                ZStack(alignment: .top) {
                    Color.mlCream
                    LinearGradient(colors: [Color(hex: "#F3CDB6"), Color(hex: "#F7E3D4"), Color.mlCream.opacity(0)],
                                   startPoint: .top, endPoint: .bottom)
                        .frame(height: 340)
                }
                .ignoresSafeArea()
            )

            if isLocked { limitPanel }
        }
        .ignoresSafeArea(edges: .bottom)
        .toolbar(.hidden, for: .navigationBar)
        .overlay(alignment: .top) { topButtons }
        .onAppear {
            if verses.isEmpty { verses = topic.verses.map { ($0, VerseText.text($0)) } }
            if let id = topic.journeyID, journey == nil {
                journey = JourneyService.shared.loadJourneys().first { $0.id == id }
            }
            shown = true
        }
        .sheet(isPresented: $showPaywall) {
            PaywallView(onCompletion: { bought in
                showPaywall = false
                if bought { unlocked = true }
            }, onClose: { showPaywall = false })
            .environmentObject(purchases)
        }
        .navigationDestination(item: $readRef) { ref in
            if let book = BibleView.book(named: ref.book) {
                BibleChapterView(book: book, chapter: ref.chapter)
            }
        }
    }

    // MARK: Pieces

    private var topButtons: some View {
        HStack {
            Button { dismiss() } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundColor(.mlInk)
                    .frame(width: 46, height: 46)
                    .bfmGlass(Circle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Back")
            Spacer()
        }
        .padding(.horizontal, 18)
        .padding(.top, 6)
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("YOU BROUGHT TO GOD")
                .font(.system(size: 12, weight: .bold))
                .tracking(1.8)
                .foregroundColor(.mlClay)
            Text("“\(text)”")
                .font(.mlSerif(30))
                .foregroundColor(.mlInk)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 8)
            Text(topic.word)
                .font(.mlSerif(19))
                .foregroundColor(Color(hex: "#3A2E29"))
                .lineSpacing(5)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.leading, 16)
                .overlay(alignment: .leading) {
                    Rectangle().fill(Color(hex: "#E9B9A3")).frame(width: 3)
                }
                .padding(.top, 22)
                .blur(radius: isLocked ? 6 : 0)
        }
        .rise(shown)
    }

    private func verseCard(_ ref: VerseRef, _ words: String) -> some View {
        let promise = MomPromise(situation: text, reflection: topic.word, verse: words,
                                 reference: ref.label, category: "My searches")
        let isSaved = saved.isSaved(situation: promise.situation, verse: promise.verse)
        return VStack(alignment: .leading, spacing: 12) {
            Text("“\(words)”")
                .font(.mlSerif(20).italic())
                .foregroundColor(.mlInk)
                .lineSpacing(5)
                .fixedSize(horizontal: false, vertical: true)
            HStack {
                Text("\(ref.label.uppercased()) · KJV")
                    .font(.system(size: 11, weight: .bold))
                    .tracking(1.2)
                    .foregroundColor(Color(hex: "#8C7B70"))
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                Spacer(minLength: 8)
                Button("Read") { readRef = ref }
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(.mlClay)
                Button {
                    Haptics.tap()
                    saved.toggle(promise)
                } label: {
                    Image(systemName: isSaved ? "heart.fill" : "heart")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(.mlClay)
                        .frame(width: 32, height: 32)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(isSaved ? "Saved" : "Save verse")
            }
        }
        .padding(.horizontal, 22)
        .padding(.top, 22)
        .padding(.bottom, 12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 24, style: .continuous).fill(Color.mlPaper))
        .shadow(color: Color(hex: "#6B3C28").opacity(0.10), radius: 15, y: 10)
    }

    private var prayCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 8) {
                Image(systemName: "hands.sparkles").font(.system(size: 13))
                Text("PRAY THIS").font(.system(size: 11.5, weight: .bold)).tracking(1.6)
            }
            .foregroundColor(Color(hex: "#8A4430"))
            Text(topic.prayer)
                .font(.mlSerif(19).italic())
                .foregroundColor(Color(hex: "#3A2A24"))
                .lineSpacing(4)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 24, style: .continuous).fill(Color(hex: "#F6E4D9")))
    }

    private var smallThingCard: some View {
        Button {
            Haptics.tick()
            withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) { smallDone.toggle() }
        } label: {
            HStack(alignment: .top, spacing: 12) {
                ZStack {
                    RoundedRectangle(cornerRadius: 8).strokeBorder(Color.mlSageDeep, lineWidth: 2)
                    if smallDone {
                        RoundedRectangle(cornerRadius: 8).fill(Color.mlSageDeep)
                        Image(systemName: "checkmark").font(.system(size: 12, weight: .heavy)).foregroundColor(.mlPaper)
                    }
                }
                .frame(width: 26, height: 26)
                VStack(alignment: .leading, spacing: 4) {
                    Text("ONE SMALL THING")
                        .font(.system(size: 11, weight: .bold)).tracking(1.4)
                        .foregroundColor(Color(hex: "#4B5E47"))
                    Text(topic.smallThing)
                        .font(.system(size: 15.5))
                        .foregroundColor(Color(hex: "#2F3A2D"))
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 16)
            .background(RoundedRectangle(cornerRadius: 22, style: .continuous).fill(Color(hex: "#E7EDE0")))
        }
        .buttonStyle(.plain)
    }

    private var keepGoing: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Keep going")
                .font(.mlSerif(26))
                .foregroundColor(.mlInk)
                .padding(.horizontal, 4)
                .padding(.bottom, 4)

            if let journey {
                NavigationLink {
                    JourneyPathView(journey: journey)
                        .environmentObject(purchases)
                } label: {
                    HStack(spacing: 14) {
                        PaintedScene(light: .dawn, showMother: false, showCross: false, hillTop: 0.6, sunY: 0.4)
                            .frame(width: 76, height: 76)
                            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                        VStack(alignment: .leading, spacing: 3) {
                            Text("30-DAY JOURNEY")
                                .font(.system(size: 11, weight: .bold)).tracking(1.4)
                                .foregroundColor(.mlClay)
                            Text(journey.title)
                                .font(.mlSerif(20))
                                .foregroundColor(.mlInk)
                                .lineLimit(2)
                            Text("Start with Day 1 · 5 min")
                                .font(.system(size: 13))
                                .foregroundColor(Color(hex: "#8C7B70"))
                        }
                        Spacer(minLength: 0)
                        Image(systemName: "chevron.right")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(Color(hex: "#C9B3A3"))
                    }
                    .padding(14)
                    .background(RoundedRectangle(cornerRadius: 24, style: .continuous).fill(Color.mlPaper))
                    .shadow(color: Color(hex: "#6B3C28").opacity(0.10), radius: 15, y: 10)
                }
                .buttonStyle(.plain)
            }

            if let next = topic.nextRead {
                Button { readRef = next } label: {
                    HStack(spacing: 14) {
                        Image(systemName: "book")
                            .font(.system(size: 16))
                            .foregroundColor(.mlClay)
                            .frame(width: 40, height: 40)
                            .background(Circle().fill(Color.mlClayTint))
                        VStack(alignment: .leading, spacing: 2) {
                            Text("NEXT, READ")
                                .font(.system(size: 11, weight: .bold)).tracking(1.4)
                                .foregroundColor(Color(hex: "#8C7B70"))
                            Text("\(next.label) · \(topic.nextReadLabel)")
                                .font(.system(size: 16))
                                .foregroundColor(.mlInk)
                                .lineLimit(1)
                                .minimumScaleFactor(0.8)
                        }
                        Spacer(minLength: 0)
                        Image(systemName: "chevron.right")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(Color(hex: "#C9B3A3"))
                    }
                    .padding(.horizontal, 18)
                    .padding(.vertical, 14)
                    .background(RoundedRectangle(cornerRadius: 24, style: .continuous).fill(Color.mlPaper))
                    .overlay(RoundedRectangle(cornerRadius: 24, style: .continuous).strokeBorder(Color(hex: "#EFE4D6")))
                }
                .buttonStyle(.plain)
            }

            let related = topic.related.compactMap { GuidanceEngine.topic(id: $0) }
            if !related.isEmpty {
                Text("YOU MIGHT ALSO BE CARRYING")
                    .font(.system(size: 11.5, weight: .bold))
                    .tracking(1.6)
                    .foregroundColor(Color(hex: "#8C7B70"))
                    .padding(.horizontal, 4)
                    .padding(.top, 16)
                FlowChips(items: related.map(\.title), strong: true) { title in
                    onSearch(title)
                }
            }
        }
    }

    private var limitPanel: some View {
        VStack(spacing: 0) {
            LinearGradient(colors: [Color.mlCream.opacity(0), .mlCream], startPoint: .top, endPoint: .bottom)
                .frame(height: 70)
            VStack(spacing: 0) {
                Image(systemName: "heart")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(.mlClay)
                    .frame(width: 54, height: 54)
                    .background(Circle().fill(Color.mlClayTint))
                Text("You've used today's \(SearchStore.freePerDay) free searches")
                    .font(.mlSerif(27))
                    .foregroundColor(.mlInk)
                    .multilineTextAlignment(.center)
                    .padding(.top, 14)
                Text("Your verse is here. Unlock the prayer, your next steps and unlimited searches with Premium.")
                    .font(.system(size: 15.5))
                    .foregroundColor(.mlInkSoft)
                    .multilineTextAlignment(.center)
                    .lineSpacing(2)
                    .padding(.top, 8)
                PrimaryButton("Try 7 days free") {
                    Haptics.tap()
                    showPaywall = true
                }
                .padding(.top, 20)
                Button { dismiss() } label: {
                    Text("Not now · \(SearchStore.freePerDay) more tomorrow")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(Color(hex: "#8C7B70"))
                        .frame(height: 44)
                }
                .buttonStyle(.plain)
                .padding(.top, 4)
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 30)
            .background(Color.mlCream)
        }
    }
}

// MARK: - Crisis help (never counted, never paywalled)

struct CrisisSupportView: View {
    let kind: GuidanceEngine.Crisis
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL

    var body: some View {
        ZStack {
            Color.mlCream.ignoresSafeArea()
            RadialGradient(colors: [Color(hex: "#F8DCC6"), Color.mlCream.opacity(0)],
                           center: UnitPoint(x: 0.5, y: 0.2), startRadius: 10, endRadius: 300)
                .ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {
                    HStack {
                        Spacer()
                        Button { dismiss() } label: {
                            Image(systemName: "xmark")
                                .font(.system(size: 15, weight: .semibold))
                                .foregroundColor(.mlInk)
                                .frame(width: 44, height: 44)
                                .bfmGlass(Circle())
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("Close")
                    }
                    .padding(.top, 8)

                    ZStack {
                        Circle()
                            .fill(RadialGradient(colors: [Color(hex: "#FFE2B4").opacity(0.9), .clear],
                                                 center: .center, startRadius: 2, endRadius: 60))
                            .frame(width: 120, height: 120)
                        Circle()
                            .fill(Color(hex: "#FFE3AE"))
                            .frame(width: 48, height: 48)
                            .shadow(color: Color(hex: "#FFDCA0").opacity(0.7), radius: 18)
                    }
                    .padding(.top, 10)
                    .accessibilityHidden(true)

                    Text("You matter so much.")
                        .font(.mlSerif(32))
                        .foregroundColor(.mlInk)
                        .padding(.top, 20)
                    Text(kind == .selfHarm
                         ? "It sounds like you're carrying something really heavy right now. You don't have to carry it alone. Please talk to someone today."
                         : "No one has the right to hurt you. You deserve to be safe, and there are people ready to help you right now.")
                        .font(.system(size: 16.5))
                        .foregroundColor(.mlInkSoft)
                        .multilineTextAlignment(.center)
                        .lineSpacing(3)
                        .padding(.top, 12)

                    VStack(spacing: 12) {
                        if kind == .selfHarm {
                            helpButton("Call 988", icon: "phone.fill", filled: true, url: "tel://988")
                            helpButton("Text 988", icon: "message.fill", filled: false, url: "sms:988")
                            Text("Free and open 24/7 in the US. If you're in danger right now, call 911.")
                                .font(.system(size: 13.5))
                                .foregroundColor(Color(hex: "#8C7B70"))
                                .multilineTextAlignment(.center)
                        } else {
                            helpButton("Call the Domestic Violence Hotline", icon: "phone.fill", filled: true, url: "tel://18007997233")
                            helpButton("Text START to 88788", icon: "message.fill", filled: false, url: "sms:88788&body=START")
                            Text("Free, private and open 24/7 in the US. If you're in danger right now, call 911.")
                                .font(.system(size: 13.5))
                                .foregroundColor(Color(hex: "#8C7B70"))
                                .multilineTextAlignment(.center)
                        }
                    }
                    .padding(.top, 28)

                    VStack(alignment: .leading, spacing: 8) {
                        Text("“\(VerseText.text(VerseRef("Psalms", 34, 18)))”")
                            .font(.mlSerif(18).italic())
                            .foregroundColor(.mlInk)
                            .lineSpacing(3)
                            .fixedSize(horizontal: false, vertical: true)
                        Text("PSALM 34:18 · KJV")
                            .font(.system(size: 11.5, weight: .bold)).tracking(1.5)
                            .foregroundColor(Color(hex: "#8C7B70"))
                    }
                    .padding(18)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(RoundedRectangle(cornerRadius: 22, style: .continuous).fill(Color.mlPaper))
                    .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).strokeBorder(Color(hex: "#EFE4D6")))
                    .padding(.top, 26)
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 30)
            }
        }
    }

    private func helpButton(_ title: String, icon: String, filled: Bool, url: String) -> some View {
        Button {
            Haptics.tap()
            if let u = URL(string: url) { openURL(u) }
        } label: {
            HStack(spacing: 10) {
                Image(systemName: icon)
                Text(title)
            }
            .font(.system(size: 16.5, weight: .semibold))
            .foregroundColor(filled ? .mlPaper : .mlClay)
            .frame(maxWidth: .infinity)
            .frame(height: 56)
            .background(Capsule().fill(filled ? Color.mlClay : Color.mlPaper))
            .overlay(Capsule().strokeBorder(filled ? Color.clear : Color(hex: "#E9B9A3"), lineWidth: 1.5))
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Wrapping chips

struct FlowChips: View {
    let items: [String]
    var strong: Bool = false
    var onTap: (String) -> Void

    var body: some View {
        WrapLayout(spacing: 8) {
            ForEach(items, id: \.self) { s in
                Button {
                    Haptics.select()
                    onTap(s)
                } label: {
                    Text(s)
                        .font(.system(size: 14))
                        .foregroundColor(strong ? Color(hex: "#8A4430") : .mlInkSoft)
                        .lineLimit(1)
                        .padding(.horizontal, 14)
                        .frame(height: 36)
                        .background(Capsule().fill(strong ? Color.mlClayTint : Color.mlPaper))
                        .overlay(Capsule().strokeBorder(strong ? Color(hex: "#F1CDBB") : Color(hex: "#EADFD2")))
                }
                .buttonStyle(.plain)
            }
        }
    }
}

/// Lays chips out in rows, wrapping to the next line when full.
struct WrapLayout: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let maxW = proposal.width ?? .infinity
        var x: CGFloat = 0, y: CGFloat = 0, rowH: CGFloat = 0, widest: CGFloat = 0
        for v in subviews {
            let s = v.sizeThatFits(.unspecified)
            if x > 0 && x + s.width > maxW { x = 0; y += rowH + spacing; rowH = 0 }
            x += s.width + spacing
            rowH = max(rowH, s.height)
            widest = max(widest, x - spacing)
        }
        return CGSize(width: proposal.width ?? widest, height: y + rowH)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var x = bounds.minX, y = bounds.minY, rowH: CGFloat = 0
        for v in subviews {
            let s = v.sizeThatFits(.unspecified)
            if x > bounds.minX && x + s.width > bounds.maxX { x = bounds.minX; y += rowH + spacing; rowH = 0 }
            v.place(at: CGPoint(x: x, y: y), proposal: ProposedViewSize(s))
            x += s.width + spacing
            rowH = max(rowH, s.height)
        }
    }
}
