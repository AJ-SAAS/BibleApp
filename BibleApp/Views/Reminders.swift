//
//  Reminders.swift
//  Bible for Moms
//
//  Notifications:
//  1. One gentle daily reminder at her quiet time. Each day's message is
//     different: her next journey day, today's verse, or a short word of grace.
//     We line up the next 21 days at a time and top them up every time she
//     opens the app. If she already finished today, today's reminder is skipped.
//  2. The "your free trial ends soon" reminder.
//

import Foundation
import UserNotifications

enum Reminders {
    static let dailyID = "daily_reminder"          // old single repeating reminder
    static let dailyPrefix = "daily_note_"
    static let trialID = "trial_ending_reminder"

    // Same keys the Me tab uses for her reminder time
    static let hourKey = "customReminderHour"
    static let minuteKey = "customReminderMinute"
    static let offKey = "dailyReminderOff"

    private static let daysAhead = 21

    // MARK: Permission

    static func requestPermission() async -> Bool {
        let center = UNUserNotificationCenter.current()
        let settings = await center.notificationSettings()
        switch settings.authorizationStatus {
        case .authorized, .provisional, .ephemeral:
            return true
        case .denied:
            return false
        default:
            return (try? await center.requestAuthorization(options: [.alert, .sound, .badge])) ?? false
        }
    }

    // MARK: Daily reminder

    /// Saves her time and lines up the next few weeks of reminders.
    /// (Called from onboarding and from the Me tab.)
    static func scheduleDaily(hour: Int, minute: Int, name: String) {
        UserDefaults.standard.set(hour, forKey: hourKey)
        UserDefaults.standard.set(minute, forKey: minuteKey)
        UserDefaults.standard.set(false, forKey: offKey)
        Task { @MainActor in await refresh() }
    }

    static func turnOffDaily() {
        UserDefaults.standard.set(true, forKey: offKey)
        Task { await removeDaily() }
    }

    /// Re-plans the coming reminders. Safe to call often (app open, day finished).
    @MainActor
    static func refresh() async {
        let center = UNUserNotificationCenter.current()
        let settings = await center.notificationSettings()
        guard settings.authorizationStatus == .authorized || settings.authorizationStatus == .provisional,
              !UserDefaults.standard.bool(forKey: offKey) else { return }

        let answers = OnboardingAnswers()
        let d = UserDefaults.standard
        let hour = d.object(forKey: hourKey) != nil ? d.integer(forKey: hourKey) : answers.reminderHourMinute.hour
        let minute = d.object(forKey: minuteKey) != nil ? d.integer(forKey: minuteKey) : answers.reminderHourMinute.minute
        let name = answers.trimmedName

        await removeDaily()

        let store = JourneyStore.shared
        let cal = Calendar.current
        let now = Date()
        // Skip today if she already did her day, or today's time has passed
        var todayAt = cal.date(bySettingHour: hour, minute: minute, second: 0, of: now) ?? now
        let skipToday = store.didJourneyToday || todayAt <= now
        if skipToday { todayAt = cal.date(byAdding: .day, value: 1, to: todayAt) ?? todayAt }

        var nextDayNumber = store.nextDay?.dayNumber ?? 1
        if store.isJourneyFinished { nextDayNumber = Int.max }

        for i in 0..<daysAhead {
            guard let fire = cal.date(byAdding: .day, value: i, to: todayAt) else { continue }
            let journeyDay = nextDayNumber == Int.max ? nil : store.days.first { $0.dayNumber == nextDayNumber + i }
            let note = message(index: i, date: fire, name: name, journeyDay: journeyDay)

            let content = UNMutableNotificationContent()
            content.title = note.title
            content.body = note.body
            content.sound = .default

            let comps = cal.dateComponents([.year, .month, .day, .hour, .minute], from: fire)
            let trigger = UNCalendarNotificationTrigger(dateMatching: comps, repeats: false)
            try? await center.add(UNNotificationRequest(identifier: "\(dailyPrefix)\(i)", content: content, trigger: trigger))
        }
    }

    private static func removeDaily() async {
        let center = UNUserNotificationCenter.current()
        let pending = await center.pendingNotificationRequests()
        let ids = pending.map(\.identifier).filter { $0.hasPrefix(dailyPrefix) || $0 == dailyID }
        center.removePendingNotificationRequests(withIdentifiers: ids)
    }

    // MARK: What each day says

    /// A gentle rotation: journey day, verse, journey day, a word of grace, and so on.
    @MainActor
    private static func message(index i: Int, date: Date, name: String, journeyDay: JourneyDay?) -> (title: String, body: String) {
        let hi = name.isEmpty ? "" : ", \(name)"
        let kind = i % 4

        if (kind == 0 || kind == 2), let day = journeyDay {
            let titles = ["Your quiet moment is ready\(hi)",
                          "The house is quiet\(hi).",
                          "5 minutes with God\(hi)?"]
            return (titles[(i / 4) % titles.count],
                    "Day \(day.dayNumber): \(day.title). Come as you are.")
        }

        if kind == 1 || journeyDay == nil && kind != 3 {
            let dayOfMonth = Calendar.current.component(.day, from: date)
            let verse = DailyVerse.all[(dayOfMonth - 1) % DailyVerse.all.count]
            let text = verse.text.count > 140 ? DailyVerse.short(verse.text) : verse.text
            return ("Today’s verse", "“\(text)” \(verse.reference)")
        }

        let words: [(String, String)] = [
            ("Grace, not guilt\(hi)", "Busy day? Even 2 minutes with God counts. Your spot is saved."),
            ("A breath before the next thing", "You don’t have to have it all together to come to God. Just come."),
            ("He sees you\(hi)", "He sees the work no one else sees. Come rest a minute."),
            ("Still here for you", "Whatever today held, His mercies are new. Your few minutes are waiting."),
            ("Come sit with God", "No checklist tonight. Just you, a verse, and a short prayer.")
        ]
        let w = words[(i / 4) % words.count]
        return (w.0, w.1)
    }

    // MARK: Trial reminder

    /// Reminds her before a free trial turns into a paid plan.
    static func scheduleTrialEnding(on date: Date, daysLeft: Int) {
        guard date > Date() else { return }
        let content = UNMutableNotificationContent()
        content.title = daysLeft == 1 ? "Your free trial ends tomorrow" : "Your free trial ends in \(daysLeft) days"
        content.body = "Keep going, or cancel in Settings. It's completely up to you."
        content.sound = .default

        var comps = Calendar.current.dateComponents([.year, .month, .day], from: date)
        comps.hour = 10
        let trigger = UNCalendarNotificationTrigger(dateMatching: comps, repeats: false)

        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: [trialID])
        center.add(UNNotificationRequest(identifier: trialID, content: content, trigger: trigger))
    }
}
