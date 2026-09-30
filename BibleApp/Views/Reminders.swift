//
//  Reminders.swift
//  Bible for Moms
//
//  Shared notification helpers: the daily quiet-time reminder
//  and the "your free trial ends soon" reminder.
//

import Foundation
import UserNotifications

enum Reminders {
    static let dailyID = "daily_reminder"
    static let trialID = "trial_ending_reminder"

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

    static func scheduleDaily(hour: Int, minute: Int, name: String) {
        let content = UNMutableNotificationContent()
        content.title = name.isEmpty ? "A quiet moment for you" : "The house is quiet, \(name)."
        content.body = "Your few minutes with God are ready whenever you are."
        content.sound = .default

        var comps = DateComponents()
        comps.hour = hour
        comps.minute = minute
        let trigger = UNCalendarNotificationTrigger(dateMatching: comps, repeats: true)

        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: [dailyID])
        center.add(UNNotificationRequest(identifier: dailyID, content: content, trigger: trigger))
    }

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
