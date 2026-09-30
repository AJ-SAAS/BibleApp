//
//  ReminderPermissionView.swift
//  Bible for Moms
//
//  Asks for notifications at the time she picked.
//  The scheduling helpers live in Reminders.swift.
//

import SwiftUI
import UserNotifications

// MARK: - Screen

struct ReminderPermissionView: View {
    @ObservedObject var answers: OnboardingAnswers
    let onFinish: () -> Void

    @State private var isRequesting = false
    @State private var shown = false
    @State private var moonGlow = false

    var body: some View {
        ZStack {
            DuskBackground()

            TwinklingStars(points: [CGPoint(x: 0.15, y: 0.18), CGPoint(x: 0.36, y: 0.14),
                                    CGPoint(x: 0.56, y: 0.23), CGPoint(x: 0.9, y: 0.3), CGPoint(x: 0.08, y: 0.4)])
                .ignoresSafeArea()

            CrescentMoon()
                .fill(Color.mlMoon)
                .frame(width: 44, height: 44)
                .breathing(moonGlow, duration: 5)
                .position(x: UIScreen.main.bounds.width - 80, y: 120)

            VStack {
                Spacer()
                Hills(colors: [Color(hex: "#6A5468").opacity(0.8), Color(hex: "#5A4A5E"), Color(hex: "#4A3C4E")], height: 220)
            }
            .ignoresSafeArea()

            VStack(alignment: .leading, spacing: 0) {
                Spacer().frame(height: 200)

                AccentHeading(text: "We'll save you\na ", accent: "quiet moment.", size: 34,
                              color: Color(hex: "#FFF6EC"), accentColor: Color(hex: "#F7CDB0"), alignment: .leading)
                    .rise(shown, delay: 0.3)

                Text("One gentle nudge at \(answers.reminderTimeLabel). Never more than once a day.")
                    .font(.system(size: 16))
                    .foregroundColor(Color(hex: "#EBDCE0"))
                    .lineSpacing(4)
                    .padding(.top, 12)
                    .rise(shown, delay: 0.6)

                notificationPreview
                    .padding(.top, 30)
                    .offset(y: shown ? 0 : -36)
                    .opacity(shown ? 1 : 0)
                    .animation(.spring(response: 0.6, dampingFraction: 0.7).delay(1.1), value: shown)

                Spacer()

                PrimaryButton(isRequesting ? "One moment..." : "Remind me at \(answers.reminderTimeLabel)",
                              enabled: !isRequesting, light: true, action: requestAndSchedule)
                TextLinkButton(title: "Not now", color: Color(hex: "#FFF6EC"), action: onFinish)
                    .padding(.bottom, 6)
            }
            .padding(.horizontal, 24)
        }
        .onAppear { shown = true; moonGlow = true }
    }

    private var notificationPreview: some View {
        HStack(alignment: .top, spacing: 12) {
            RoundedRectangle(cornerRadius: 10)
                .fill(Color.mlCream)
                .frame(width: 38, height: 38)
                .overlay(Image(systemName: "book.closed").font(.system(size: 16)).foregroundColor(.mlClay))
            VStack(alignment: .leading, spacing: 3) {
                HStack {
                    Text("Bible for Moms").font(.system(size: 13, weight: .semibold))
                    Spacer()
                    Text(answers.reminderTimeLabel).font(.system(size: 12)).opacity(0.8)
                }
                Text(answers.trimmedName.isEmpty ? "A quiet moment for you" : "The house is quiet, \(answers.trimmedName).")
                    .font(.system(size: 14, weight: .semibold))
                Text("Your \(answers.minutesLabel) with God are ready whenever you are.")
                    .font(.system(size: 14))
                    .opacity(0.9)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .foregroundColor(Color(hex: "#FFF6EC"))
        }
        .padding(14)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 24))
        .overlay(RoundedRectangle(cornerRadius: 24).stroke(Color.white.opacity(0.35), lineWidth: 1))
        .environment(\.colorScheme, .dark)
    }

    private func requestAndSchedule() {
        isRequesting = true
        Task { @MainActor in
            let granted = await Reminders.requestPermission()
            if granted {
                let t = answers.reminderHourMinute
                Reminders.scheduleDaily(hour: t.hour, minute: t.minute, name: answers.trimmedName)
            }
            UserDefaults.standard.set(granted, forKey: "dailyReminderEnabled")
            isRequesting = false
            onFinish()
        }
    }
}
