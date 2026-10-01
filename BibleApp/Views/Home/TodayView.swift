//
//  TodayView.swift
//  Bible for Moms
//
//  Home. A painted sky that follows her clock, her name, and three small
//  things: today's verse, her journey day, one small action.
//

import SwiftUI

struct TodayView: View {
    @Binding var selectedTab: AppTab
    @StateObject private var store = JourneyStore.shared
    @StateObject private var answers = OnboardingAnswers()
    /// Her name, live: updates the moment she changes it in Me or Settings.
    @AppStorage(OBKey.name) private var storedName: String = ""
    private var name: String { storedName.trimmingCharacters(in: .whitespacesAndNewlines) }
    @EnvironmentObject private var purchases: PurchaseViewModel
    @State private var showPaywall = false

    @State private var openDay: JourneyDay?
    @State private var showVerse = false
    @State private var showWelcomeBack = false
    @State private var showRightNow = false
    @State private var shown = false

    private let light = DayLight.now
    private var dark: Bool { light.isNight }
    private var page: Color { dark ? Color(hex: "#1F1815") : .mlCream }
    private var ink: Color { dark ? Color(hex: "#F6EADF") : .mlInk }
    private var soft: Color { dark ? Color(hex: "#BFA898") : .mlInkSoft }
    private var faint: Color { dark ? Color(hex: "#8E7A6D") : Color(hex: "#8C7B70") }
    private var accent: Color { dark ? Color(hex: "#F0A882") : .mlClay }

    private var greeting: String {
        switch light {
        case .dawn: return "Good morning"
        case .noon: return "Good afternoon"
        case .dusk: return "Good evening"
        case .night: return "Good evening"
        }
    }
    private var subline: String {
        if store.allDoneToday { return "All done for today. See you tomorrow." }
        if dark { return "The house is quiet. Your few minutes are waiting." }
        return "Your few minutes with God."
    }
    private var dateLine: String {
        let f = DateFormatter()
        f.dateFormat = dark ? "EEEE 'evening'" : "EEEE, MMMM d"
        return f.string(from: Date()).uppercased()
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 0) {
                header
                dayCard
                    .padding(.horizontal, 20)
                    .padding(.top, 6)
                    .rise(shown, delay: 0.25)
                smallThings
                    .padding(.horizontal, 24)
                    .padding(.top, 18)
                    .rise(shown, delay: 0.4)
                streakLine
                    .padding(.horizontal, 24)
                    .padding(.top, 16)
                    .rise(shown, delay: 0.5)
                rightNowCard
                    .padding(.horizontal, 20)
                    .padding(.top, 22)
                    .padding(.bottom, 120)   // room to scroll the card clear of the floating menu
                    .rise(shown, delay: 0.55)
            }
        }
        .background(page.ignoresSafeArea())
        .ignoresSafeArea(edges: .top)
        .toolbar(.hidden, for: .navigationBar)
        .onAppear {
            store.refreshToday()
            Task { await Reminders.refresh() }
            shown = true
            if store.consumeWelcomeBack() { showWelcomeBack = true }
        }
        .fullScreenCover(item: $openDay) { day in
            JourneyDayReaderView(day: day, totalDays: store.totalDays, journeyTitle: store.journeyTitle)
        }
        .fullScreenCover(isPresented: $showWelcomeBack) {
            WelcomeBackView(name: name, nextDay: store.nextDay?.dayNumber ?? 1) {
                showWelcomeBack = false
            }
        }
        .sheet(isPresented: $showPaywall) {
            PaywallView(onCompletion: { _ in showPaywall = false }, onClose: { showPaywall = false })
                .environmentObject(purchases)
        }
        .sheet(isPresented: $showRightNow) {
            RightNowView()
                .presentationDetents([.large])
                .presentationCornerRadius(34)
        }
        .sheet(isPresented: $showVerse) {
            VerseOfDaySheet { store.markVerseDone() }
                .presentationDetents([.medium])
                .presentationCornerRadius(34)
        }
    }

    // MARK: Header

    private var header: some View {
        ZStack(alignment: .topLeading) {
            PaintedScene(light: light, motherX: 0.84, crossX: 0.72, hillTop: 0.72, sunY: 0.46, fadeTo: page, fadeStart: 0.55)
                .frame(height: 300)

            HStack(alignment: .top) {
                Text(dateLine)
                    .font(.system(size: 12, weight: .bold))
                    .tracking(1.8)
                    .foregroundColor(dark ? Color(hex: "#F0A882") : Color(hex: "#8A4430"))
                Spacer()
                Button { selectedTab = .me } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "sun.max.fill").font(.system(size: 13, weight: .semibold))
                        Text("\(store.streak)").font(.system(size: 14, weight: .bold))
                    }
                    .foregroundColor(accent)
                    .padding(.horizontal, 14)
                    .frame(height: 40)
                    .bfmGlass(Capsule(), dark: dark)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("\(store.streak) day streak")
            }
            .padding(.horizontal, 24)
            .padding(.top, 62)

            VStack(alignment: .leading, spacing: 6) {
                AccentHeading(text: name.isEmpty ? "\(greeting)." : "\(greeting), ",
                              accent: name.isEmpty ? "" : "\(name).",
                              size: 38, color: ink, accentColor: accent, alignment: .leading)
                Text(subline)
                    .font(.system(size: 15.5))
                    .foregroundColor(soft)
            }
            .padding(.horizontal, 24)
            .padding(.top, 206)
            .rise(shown, delay: 0.1)
        }
        .frame(height: 300, alignment: .top)
        .padding(.bottom, 20)
    }

    // MARK: Day card

    @ViewBuilder
    private var dayCard: some View {
        if let day = store.todaysDay {
            let done = store.didJourneyToday
            VStack(alignment: .leading, spacing: 0) {
                ZStack(alignment: .topLeading) {
                    PaintedScene(light: dark ? .night : .noon, showMother: false, crossX: 0.5, hillTop: 0.62, sunY: 0.42)
                        .frame(height: 112)
                    Text("DAY \(day.dayNumber) OF \(store.totalDays) · \(shortTitle.uppercased())")
                        .font(.system(size: 11.5, weight: .bold))
                        .foregroundColor(dark ? Color(hex: "#F6EADF") : .mlInk)
                        .padding(.horizontal, 11)
                        .frame(height: 28)
                        .bfmGlass(Capsule(), dark: dark)
                        .padding(14)
                }
                VStack(alignment: .leading, spacing: 6) {
                    Text(day.title)
                        .font(.mlSerif(25))
                        .foregroundColor(ink)
                        .fixedSize(horizontal: false, vertical: true)
                    Text("“\(DailyVerse.short(day.verse))”")
                        .font(.mlSerif(15).italic())
                        .foregroundColor(soft)
                        .lineLimit(2)
                    HStack(spacing: 14) {
                        let locked = !done && !purchases.canOpen(dayNumber: day.dayNumber)
                        Button {
                            Haptics.tap()
                            if locked { showPaywall = true } else { openDay = day }
                        } label: {
                            HStack(spacing: 6) {
                                if done { Image(systemName: "checkmark").font(.system(size: 13, weight: .bold)) }
                                if locked { Image(systemName: "lock.fill").font(.system(size: 12, weight: .bold)) }
                                Text(done ? "Read again" : (locked ? "Unlock" : "Begin"))
                            }
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(done ? accent : (dark ? Color(hex: "#1F1815") : .mlPaper))
                            .padding(.horizontal, 26)
                            .frame(height: 46)
                            .background(Capsule().fill(done ? accent.opacity(0.12) : (dark ? Color(hex: "#E08A64") : .mlClay)))
                            .shadow(color: Color.mlClay.opacity(done ? 0 : 0.25), radius: 10, y: 8)
                        }
                        .buttonStyle(.plain)
                        HStack(spacing: 5) {
                            Image(systemName: "clock")
                            Text(answers.minutesLabel)
                        }
                        .font(.system(size: 13))
                        .foregroundColor(faint)
                    }
                    .padding(.top, 8)
                }
                .padding(18)
            }
            .background(RoundedRectangle(cornerRadius: 28, style: .continuous).fill(dark ? Color(hex: "#FFECDC").opacity(0.07) : Color.mlPaper))
            .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 28, style: .continuous).strokeBorder(dark ? Color(hex: "#FFECDC").opacity(0.12) : .clear))
            .shadow(color: Color(hex: "#6B3C28").opacity(dark ? 0 : 0.16), radius: 22, y: 16)
        } else {
            Text("Choose a journey to begin.")
                .font(.mlSerif(22))
                .foregroundColor(ink)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(24)
                .onTapGesture { selectedTab = .journeys }
        }
    }

    private var shortTitle: String {
        let t = store.journeyTitle
        return t.count > 18 ? String(t.prefix(18)).trimmingCharacters(in: .whitespaces) + "…" : t
    }

    // MARK: Verse + action

    private var smallThings: some View {
        VStack(spacing: 0) {
            row(done: store.verseDoneToday, label: "TODAY'S VERSE", title: DailyVerse.short(DailyVerse.today.text), meta: "1 min") {
                showVerse = true
            }
            if let day = store.todaysDay {
                row(done: store.actionDoneToday, label: "ONE SMALL THING", title: day.action, meta: "1 min") {
                    Haptics.success()
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) { store.markActionDone() }
                }
            }
        }
    }

    private func row(done: Bool, label: String, title: String, meta: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 14) {
                ZStack {
                    Circle().strokeBorder(faint.opacity(0.6), lineWidth: 1.5).opacity(done ? 0 : 1)
                    Circle().fill(Color.mlSage).opacity(done ? 1 : 0)
                    Image(systemName: "checkmark")
                        .font(.system(size: 12, weight: .heavy))
                        .foregroundColor(.mlPaper)
                        .scaleEffect(done ? 1 : 0.3)
                        .opacity(done ? 1 : 0)
                }
                .frame(width: 26, height: 26)
                VStack(alignment: .leading, spacing: 2) {
                    Text(label)
                        .font(.system(size: 11, weight: .bold))
                        .tracking(1.3)
                        .foregroundColor(faint)
                    Text(title)
                        .font(.system(size: 16))
                        .foregroundColor(done ? faint : ink)
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)
                }
                Spacer(minLength: 8)
                Text(meta).font(.system(size: 12.5)).foregroundColor(faint)
            }
            .padding(.vertical, 13)
            .overlay(alignment: .bottom) { Rectangle().fill(dark ? Color(hex: "#F6EADF").opacity(0.12) : Color(hex: "#E8DCCD")).frame(height: 1) }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .sensoryFeedback(.success, trigger: done)
    }

    // MARK: Right now (for the hard moments)

    private var rightNowCard: some View {
        Button {
            Haptics.tap()
            showRightNow = true
        } label: {
            HStack(spacing: 14) {
                Image(systemName: "heart.fill")
                    .font(.system(size: 18))
                    .foregroundColor(accent)
                    .frame(width: 46, height: 46)
                    .background(Circle().fill(dark ? Color.white.opacity(0.07) : Color.mlClayTint))
                VStack(alignment: .leading, spacing: 2) {
                    Text("Hard moment?")
                        .font(.mlSerif(19))
                        .foregroundColor(ink)
                    Text("Tell God how you feel right now. 2 minutes.")
                        .font(.system(size: 13.5))
                        .foregroundColor(soft)
                }
                Spacer(minLength: 6)
                Image(systemName: "chevron.right")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(faint)
            }
            .padding(14)
            .background(RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(dark ? Color(hex: "#2B211C") : Color.mlPaper))
            .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous)
                .strokeBorder(dark ? Color.white.opacity(0.08) : Color(hex: "#EFE4D6")))
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Hard moment? Tell God how you feel right now")
    }

    // MARK: Streak

    private var streakLine: some View {
        HStack(spacing: 8) {
            Image(systemName: "sun.max.fill").font(.system(size: 13)).foregroundColor(accent)
            (Text("\(store.streak) \(store.streak == 1 ? "day" : "days")").bold().foregroundColor(accent)
             + Text(" with God").foregroundColor(faint)
             + Text(store.graceDayUsedThisWeek ? " · grace day used this week" : " · 1 grace day this week").foregroundColor(faint))
                .font(.system(size: 13))
        }
    }
}

// MARK: - Today's verse sheet

struct VerseOfDaySheet: View {
    var onDone: () -> Void
    @Environment(\.dismiss) private var dismiss
    @StateObject private var saved = SavedPromisesStore.shared
    private let verse = DailyVerse.today

    private var promise: MomPromise {
        MomPromise(situation: "Today's verse", reflection: "", verse: verse.text, reference: verse.reference, category: "Daily")
    }

    var body: some View {
        VStack(spacing: 0) {
            Text("TODAY'S VERSE")
                .font(.system(size: 12, weight: .bold))
                .tracking(1.8)
                .foregroundColor(.mlClay)
                .padding(.top, 34)
            Text("“\(verse.text)”")
                .font(.mlSerif(24).italic())
                .foregroundColor(.mlInk)
                .multilineTextAlignment(.center)
                .lineSpacing(5)
                .padding(.top, 18)
                .padding(.horizontal, 28)
            Text("\(verse.reference.uppercased()) · KJV")
                .font(.system(size: 11.5, weight: .bold))
                .tracking(1.6)
                .foregroundColor(.mlInkSoft)
                .padding(.top, 12)
            Spacer()
            HStack(spacing: 12) {
                Button {
                    saved.toggle(promise)
                    Haptics.tap()
                } label: {
                    HStack(spacing: 7) {
                        Image(systemName: saved.isSaved(situation: promise.situation, verse: promise.verse) ? "heart.fill" : "heart")
                        Text(saved.isSaved(situation: promise.situation, verse: promise.verse) ? "Saved" : "Save")
                    }
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(.mlClay)
                        .frame(maxWidth: .infinity)
                        .frame(height: 52)
                        .background(Capsule().fill(Color.mlClayTint))
                }
                .buttonStyle(.plain)
                Button {
                    Haptics.success()
                    onDone()
                    dismiss()
                } label: {
                    Text("Amen")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.mlPaper)
                        .frame(maxWidth: .infinity)
                        .frame(height: 52)
                        .background(Capsule().fill(Color.mlClay))
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 20)
        }
        .frame(maxWidth: .infinity)
        .background(Color.mlCream.ignoresSafeArea())
    }
}
