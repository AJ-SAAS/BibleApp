//
//  MeView.swift
//  Bible for Moms
//
//  Her streak, her journey, her saved verses, and her settings.
//

import SwiftUI

struct MeView: View {
    @Binding var selectedTab: AppTab
    @StateObject private var store = JourneyStore.shared
    @StateObject private var answers = OnboardingAnswers()
    /// Her name, live: updates the moment she changes it in Me or Settings.
    @AppStorage(OBKey.name) private var storedName: String = ""
    private var name: String { storedName.trimmingCharacters(in: .whitespacesAndNewlines) }

    @State private var shown = false
    @State private var editingName = false
    @State private var nameDraft = ""
    @State private var editingReminder = false
    @State private var reminderTime = Date()

    private let light = DayLight.now
    private var dark: Bool { light.isNight }
    private var page: Color { dark ? Color(hex: "#1F1815") : .mlCream }
    private var card: Color { dark ? Color(hex: "#2B211C") : .mlPaper }
    private var ink: Color { dark ? Color(hex: "#F6EADF") : .mlInk }
    private var soft: Color { dark ? Color(hex: "#BFA898") : .mlInkSoft }
    private var faint: Color { dark ? Color(hex: "#8E7A6D") : Color(hex: "#8C7B70") }
    private var accent: Color { dark ? Color(hex: "#F0A882") : .mlClay }
    private var line: Color { dark ? Color.white.opacity(0.08) : Color(hex: "#EFE4D6") }

    private static let reminderHourKey = "customReminderHour"
    private static let reminderMinuteKey = "customReminderMinute"

    private var reminderLabel: String {
        let d = UserDefaults.standard
        if d.object(forKey: Self.reminderHourKey) != nil {
            var c = DateComponents()
            c.hour = d.integer(forKey: Self.reminderHourKey)
            c.minute = d.integer(forKey: Self.reminderMinuteKey)
            return (Calendar.current.date(from: c) ?? Date()).formatted(date: .omitted, time: .shortened)
        }
        return answers.reminderTimeLabel
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 0) {
                header

                streakCard
                    .padding(.horizontal, 20)
                    .padding(.top, 4)
                    .rise(shown, delay: 0.15)

                journeyCard
                    .padding(.horizontal, 20)
                    .padding(.top, 14)
                    .rise(shown, delay: 0.25)

                sectionTitle("YOURS")
                VStack(spacing: 0) {
                    NavigationLink {
                        SavedView()
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                            .background(Color(hex: "#FAF6F0").ignoresSafeArea())
                    } label: {
                        row(icon: "heart.fill", title: "Saved verses", detail: nil)
                    }
                    .buttonStyle(.plain)
                    divider
                    Button { editingName = true; nameDraft = storedName } label: {
                        row(icon: "person.fill", title: "Your name",
                            detail: name.isEmpty ? "Add" : name)
                    }
                    .buttonStyle(.plain)
                }
                .background(RoundedRectangle(cornerRadius: 22, style: .continuous).fill(card))
                .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).strokeBorder(line))
                .padding(.horizontal, 20)
                .rise(shown, delay: 0.35)

                sectionTitle("YOUR PLAN")
                SubscriptionCard()
                    .padding(.horizontal, 20)
                    .rise(shown, delay: 0.4)

                sectionTitle("YOUR QUIET TIME")
                VStack(spacing: 0) {
                    Button { editingReminder = true } label: {
                        row(icon: "bell.fill", title: "Daily reminder", detail: reminderLabel)
                    }
                    .buttonStyle(.plain)
                    divider
                    row(icon: "clock.fill", title: "Time each day", detail: answers.minutesLabel, chevron: false)
                    divider
                    NavigationLink {
                        SettingsView()
                    } label: {
                        row(icon: "gearshape.fill", title: "Settings & help", detail: nil)
                    }
                    .buttonStyle(.plain)
                }
                .background(RoundedRectangle(cornerRadius: 22, style: .continuous).fill(card))
                .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).strokeBorder(line))
                .padding(.horizontal, 20)
                .rise(shown, delay: 0.45)

                Text("“The LORD bless thee, and keep thee.” Numbers 6:24")
                    .font(.mlSerif(15).italic())
                    .foregroundColor(faint)
                    .frame(maxWidth: .infinity)
                    .multilineTextAlignment(.center)
                    .padding(.top, 28)
                    .padding(.bottom, 28)
            }
        }
        .background(page.ignoresSafeArea())
        .ignoresSafeArea(edges: .top)
        .toolbar(.hidden, for: .navigationBar)
        .onAppear { shown = true }
        .alert("Your name", isPresented: $editingName) {
            TextField("First name", text: $nameDraft)
                .textInputAutocapitalization(.words)
            Button("Save") {
                storedName = nameDraft.trimmingCharacters(in: .whitespacesAndNewlines)
                UserDefaults.standard.set(storedName, forKey: "UserName") // keeps Settings in sync
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("What should we call you?")
        }
        .sheet(isPresented: $editingReminder) {
            reminderSheet
                .presentationDetents([.medium])
                .presentationCornerRadius(34)
        }
    }

    // MARK: Header

    private var header: some View {
        ZStack(alignment: .bottomLeading) {
            PaintedScene(light: light, motherX: 0.82, crossX: 0.68, hillTop: 0.74, sunY: 0.42, fadeTo: page, fadeStart: 0.5)
                .frame(height: 240)
            VStack(alignment: .leading, spacing: 4) {
                Text("ME")
                    .font(.system(size: 12, weight: .bold))
                    .tracking(1.8)
                    .foregroundColor(accent)
                Text(name.isEmpty ? "Your quiet place" : name)
                    .font(.mlSerif(36))
                    .foregroundColor(ink)
                Text(store.totalQuietTimes == 0
                     ? "Your first quiet time is waiting."
                     : "\(store.totalQuietTimes) quiet \(store.totalQuietTimes == 1 ? "time" : "times") with God so far.")
                    .font(.system(size: 15))
                    .foregroundColor(soft)
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 18)
            .rise(shown, delay: 0.05)
        }
    }

    // MARK: Streak

    private var streakCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Image(systemName: "flame.fill")
                    .font(.system(size: 20))
                    .foregroundColor(.mlGold)
                Text("\(store.streak)")
                    .font(.mlSerif(40))
                    .foregroundColor(ink)
                Text(store.streak == 1 ? "day with God" : "days with God")
                    .font(.system(size: 15, weight: .medium))
                    .foregroundColor(soft)
                Spacer()
            }
            WeekDots(week: store.week, dark: dark)
            HStack(spacing: 8) {
                Image(systemName: "heart.fill")
                    .font(.system(size: 12))
                    .foregroundColor(.mlGold)
                Text(store.graceDayUsedThisWeek
                     ? "You used your grace day this week. That's what it's for."
                     : "Miss a day? You get 1 grace day each week. Your streak stays safe.")
                    .font(.system(size: 13.5))
                    .foregroundColor(soft)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(20)
        .background(RoundedRectangle(cornerRadius: 26, style: .continuous).fill(card))
        .overlay(RoundedRectangle(cornerRadius: 26, style: .continuous).strokeBorder(line))
        .shadow(color: Color(hex: "#6B3C28").opacity(dark ? 0 : 0.07), radius: 18, y: 10)
    }

    // MARK: Journey

    private var journeyCard: some View {
        let done = min(store.completedCount, store.totalDays)
        let pct = Double(done) / Double(store.totalDays)
        return VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("YOUR JOURNEY")
                    .font(.system(size: 11.5, weight: .bold))
                    .tracking(1.6)
                    .foregroundColor(accent)
                Spacer()
                Button {
                    Haptics.select()
                    selectedTab = .journeys
                } label: {
                    Text("Change")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(accent)
                }
                .buttonStyle(.plain)
            }
            Text(store.journeyTitle)
                .font(.mlSerif(24))
                .foregroundColor(ink)
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(dark ? Color.white.opacity(0.08) : Color.mlTrack)
                    Capsule().fill(accent).frame(width: max(8, geo.size.width * pct))
                }
            }
            .frame(height: 8)
            Text(store.isJourneyFinished
                 ? "You finished all \(store.totalDays) days. Pick your next journey."
                 : "Day \(done) of \(store.totalDays)")
                .font(.system(size: 13.5))
                .foregroundColor(soft)
        }
        .padding(20)
        .background(RoundedRectangle(cornerRadius: 26, style: .continuous).fill(card))
        .overlay(RoundedRectangle(cornerRadius: 26, style: .continuous).strokeBorder(line))
    }

    // MARK: Reminder sheet

    private var reminderSheet: some View {
        VStack(spacing: 18) {
            Text("When is your quiet time?")
                .font(.mlSerif(26))
                .foregroundColor(.mlInk)
                .padding(.top, 30)
            Text("We'll send one gentle nudge a day.")
                .font(.system(size: 15))
                .foregroundColor(.mlInkSoft)
            DatePicker("", selection: $reminderTime, displayedComponents: .hourAndMinute)
                .datePickerStyle(.wheel)
                .labelsHidden()
            PrimaryButton("Save reminder") {
                let c = Calendar.current.dateComponents([.hour, .minute], from: reminderTime)
                let h = c.hour ?? 9, m = c.minute ?? 0
                UserDefaults.standard.set(h, forKey: Self.reminderHourKey)
                UserDefaults.standard.set(m, forKey: Self.reminderMinuteKey)
                Task {
                    if await Reminders.requestPermission() {
                        Reminders.scheduleDaily(hour: h, minute: m, name: name)
                    }
                }
                editingReminder = false
            }
            .padding(.horizontal, 24)
            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity)
        .background(Color.mlCream.ignoresSafeArea())
        .onAppear {
            let d = UserDefaults.standard
            var c = DateComponents()
            if d.object(forKey: Self.reminderHourKey) != nil {
                c.hour = d.integer(forKey: Self.reminderHourKey)
                c.minute = d.integer(forKey: Self.reminderMinuteKey)
            } else {
                c.hour = answers.reminderHourMinute.hour
                c.minute = answers.reminderHourMinute.minute
            }
            reminderTime = Calendar.current.date(from: c) ?? Date()
        }
    }

    // MARK: Pieces

    private func sectionTitle(_ t: String) -> some View {
        Text(t)
            .font(.system(size: 11.5, weight: .bold))
            .tracking(1.6)
            .foregroundColor(faint)
            .padding(.horizontal, 28)
            .padding(.top, 26)
            .padding(.bottom, 8)
    }

    private var divider: some View {
        Rectangle().fill(line).frame(height: 1).padding(.leading, 62)
    }

    private func row(icon: String, title: String, detail: String?, chevron: Bool = true) -> some View {
        HStack(spacing: 14) {
            Image(systemName: icon)
                .font(.system(size: 14))
                .foregroundColor(accent)
                .frame(width: 32, height: 32)
                .background(RoundedRectangle(cornerRadius: 9, style: .continuous)
                    .fill(dark ? Color.white.opacity(0.06) : Color.mlClayTint))
            Text(title)
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(ink)
            Spacer(minLength: 8)
            if let detail {
                Text(detail)
                    .font(.system(size: 15))
                    .foregroundColor(soft)
                    .lineLimit(1)
            }
            if chevron {
                Image(systemName: "chevron.right")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(faint)
            }
        }
        .padding(.horizontal, 16)
        .frame(height: 58)
        .contentShape(Rectangle())
    }
}
