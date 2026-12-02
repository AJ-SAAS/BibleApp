//
//  DayCompleteView.swift
//  Bible for Moms
//
//  The small celebration after she finishes a journey day,
//  and the gentle "welcome back" after a missed day.
//  Also holds WeekDots, used here and on the Me tab.
//

import SwiftUI
import StoreKit

// MARK: - Day complete

struct DayCompleteView: View {
    let day: JourneyDay
    let totalDays: Int
    let journeyTitle: String
    var onDone: () -> Void

    @StateObject private var store = JourneyStore.shared
    @State private var shown = false
    @State private var glow = false
    @Environment(\.requestReview) private var requestReview

    private var next: JourneyDay? {
        store.days.first { $0.dayNumber == day.dayNumber + 1 }
    }
    private var finishedJourney: Bool { day.dayNumber >= totalDays }

    private var shareText: String {
        "“\(day.verse)” \(day.scriptureReference) KJV\n\nShared from Bible for Moms"
    }

    var body: some View {
        ZStack {
            Color.mlCream.ignoresSafeArea()

            VStack(spacing: 0) {
                PaintedScene(light: .reading, motherX: 0.5, crossX: 0.7, hillTop: 0.68, sunY: 0.44, fadeTo: .mlCream, fadeStart: 0.5)
                    .frame(height: 300)
                    .overlay(alignment: .center) {
                        Circle()
                            .fill(RadialGradient(colors: [Color.dn("#FFE9C2", "#6B4A30").opacity(0.9), .clear], center: .center, startRadius: 4, endRadius: 150))
                            .frame(width: 300, height: 300)
                            .scaleEffect(glow ? 1.08 : 0.9)
                            .opacity(glow ? 1 : 0.6)
                            .offset(y: -20)
                            .allowsHitTesting(false)
                    }
                Spacer(minLength: 0)
            }
            .ignoresSafeArea(edges: .top)

            VStack(spacing: 0) {
                Spacer().frame(height: 210)

                Text(finishedJourney ? "JOURNEY COMPLETE" : "DAY \(day.dayNumber) COMPLETE")
                    .font(.system(size: 12, weight: .bold))
                    .tracking(1.8)
                    .foregroundColor(.mlClay)
                    .rise(shown, delay: 0.1)

                Text(finishedJourney ? "You walked all \(totalDays) days." : "You showed up today.")
                    .font(.mlSerif(34))
                    .foregroundColor(.mlInk)
                    .multilineTextAlignment(.center)
                    .padding(.top, 8)
                    .rise(shown, delay: 0.2)

                Text(finishedJourney
                     ? "That is a real gift to your heart. God was with you every single day."
                     : "Even a few minutes with God matters. He saw every one of them.")
                    .font(.system(size: 16))
                    .foregroundColor(.mlInkSoft)
                    .multilineTextAlignment(.center)
                    .lineSpacing(3)
                    .padding(.top, 10)
                    .padding(.horizontal, 36)
                    .rise(shown, delay: 0.3)

                // Streak + week
                VStack(spacing: 14) {
                    HStack(alignment: .firstTextBaseline, spacing: 6) {
                        Image(systemName: "flame.fill")
                            .font(.system(size: 20))
                            .foregroundColor(.mlGold)
                        Text("\(store.streak)")
                            .font(.mlSerif(34))
                            .foregroundColor(.mlInk)
                            .contentTransition(.numericText())
                        Text(store.streak == 1 ? "day with God" : "days with God")
                            .font(.system(size: 15, weight: .medium))
                            .foregroundColor(.mlInkSoft)
                    }
                    WeekDots(week: store.week)
                    if store.graceDayUsedThisWeek {
                        Text("A grace day kept your streak safe this week.")
                            .font(.system(size: 13))
                            .foregroundColor(.mlInkSoft)
                    }
                }
                .padding(.vertical, 20)
                .padding(.horizontal, 18)
                .frame(maxWidth: .infinity)
                .background(RoundedRectangle(cornerRadius: 26, style: .continuous).fill(Color.mlPaper))
                .shadow(color: Color(hex: "#6B3C28").opacity(0.08), radius: 18, y: 10)
                .padding(.horizontal, 22)
                .padding(.top, 26)
                .rise(shown, delay: 0.45)

                // Tomorrow
                if let next, !finishedJourney {
                    HStack(spacing: 14) {
                        Image(systemName: "sunrise")
                            .font(.system(size: 18))
                            .foregroundColor(.mlClay)
                            .frame(width: 44, height: 44)
                            .background(Circle().fill(Color.mlClayTint))
                        VStack(alignment: .leading, spacing: 3) {
                            Text("TOMORROW · DAY \(next.dayNumber)")
                                .font(.system(size: 11, weight: .bold))
                                .tracking(1.4)
                                .foregroundColor(.mlInkSoft)
                            Text(next.title)
                                .font(.mlSerif(19))
                                .foregroundColor(.mlInk)
                                .lineLimit(1)
                        }
                        Spacer(minLength: 0)
                    }
                    .padding(16)
                    .background(RoundedRectangle(cornerRadius: 22, style: .continuous).fill(Color.mlPaper.opacity(0.7)))
                    .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).strokeBorder(Color.dn("#EFE4D6", "#3E312A")))
                    .padding(.horizontal, 22)
                    .padding(.top, 12)
                    .rise(shown, delay: 0.55)
                }

                Spacer()

                VStack(spacing: 12) {
                    PrimaryButton("Done") { onDone() }
                    ShareLink(item: shareText) {
                        HStack(spacing: 7) {
                            Image(systemName: "square.and.arrow.up")
                            Text("Share today’s verse")
                        }
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(.mlClay)
                        .frame(height: 44)
                    }
                }
                .padding(.horizontal, 22)
                .padding(.bottom, 12)
                .rise(shown, delay: 0.65)
            }
        }
        .onAppear {
            shown = true
            withAnimation(.easeInOut(duration: 2.4).repeatForever(autoreverses: true)) { glow = true }
            ReviewAsk.afterFirstWin { requestReview() }
        }
    }
}

// MARK: - Week dots (Mon to Sun)

struct WeekDots: View {
    let week: [(label: String, dot: JourneyStore.Dot)]
    var dark: Bool = false

    var body: some View {
        HStack(spacing: 0) {
            ForEach(Array(week.enumerated()), id: \.offset) { _, item in
                VStack(spacing: 7) {
                    dotView(item.dot)
                        .frame(width: 30, height: 30)
                    Text(item.label)
                        .font(.system(size: 11.5, weight: .semibold))
                        .foregroundColor(dark ? Color(hex: "#BFA898") : .mlInkSoft)
                }
                .frame(maxWidth: .infinity)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("This week: \(week.filter { $0.dot == .done }.count) days with God")
    }

    @ViewBuilder
    private func dotView(_ dot: JourneyStore.Dot) -> some View {
        let accent = dark ? Color(hex: "#F0A882") : Color.mlClay
        switch dot {
        case .done:
            ZStack {
                Circle().fill(accent)
                Image(systemName: "checkmark")
                    .font(.system(size: 12, weight: .heavy))
                    .foregroundColor(dark ? Color(hex: "#1F1815") : .mlPaper)
            }
        case .grace:
            ZStack {
                Circle().fill(Color.mlGoldTint)
                Image(systemName: "heart.fill")
                    .font(.system(size: 11))
                    .foregroundColor(.mlGold)
            }
        case .today:
            Circle().strokeBorder(accent, style: StrokeStyle(lineWidth: 2, dash: [3, 3]))
        case .missed:
            Circle().fill(dark ? Color.white.opacity(0.08) : Color.mlTrack.opacity(0.7))
        case .future:
            Circle().strokeBorder(dark ? Color.white.opacity(0.14) : Color.mlTrack, lineWidth: 1.5)
        }
    }
}

// MARK: - Welcome back (after a missed day)

struct WelcomeBackView: View {
    let name: String
    let nextDay: Int
    var onContinue: () -> Void

    @StateObject private var store = JourneyStore.shared
    @State private var shown = false

    var body: some View {
        ZStack {
            Color.mlCream.ignoresSafeArea()

            VStack(spacing: 0) {
                PaintedScene(light: .reading, motherX: 0.3, crossX: 0.66, hillTop: 0.7, sunY: 0.5, fadeTo: .mlCream, fadeStart: 0.5)
                    .frame(height: 320)
                Spacer(minLength: 0)
            }
            .ignoresSafeArea(edges: .top)

            VStack(spacing: 0) {
                Spacer().frame(height: 230)

                Text(name.isEmpty ? "Welcome back." : "Welcome back, \(name).")
                    .font(.mlSerif(34))
                    .foregroundColor(.mlInk)
                    .multilineTextAlignment(.center)
                    .rise(shown, delay: 0.1)

                Text("Life with little ones is full. God did not go anywhere, and neither did your place here.")
                    .font(.system(size: 16))
                    .foregroundColor(.mlInkSoft)
                    .multilineTextAlignment(.center)
                    .lineSpacing(3)
                    .padding(.horizontal, 34)
                    .padding(.top, 10)
                    .rise(shown, delay: 0.2)

                VStack(spacing: 10) {
                    Text("“It is of the LORD’s mercies that we are not consumed, because his compassions fail not. They are new every morning: great is thy faithfulness.”")
                        .font(.mlSerif(19).italic())
                        .foregroundColor(.mlInk)
                        .multilineTextAlignment(.center)
                        .lineSpacing(5)
                        .fixedSize(horizontal: false, vertical: true)
                    Text("LAMENTATIONS 3:22-23 · KJV")
                        .font(.system(size: 11, weight: .bold))
                        .tracking(1.6)
                        .foregroundColor(.mlInkSoft)
                }
                .padding(22)
                .frame(maxWidth: .infinity)
                .background(RoundedRectangle(cornerRadius: 26, style: .continuous).fill(Color.mlPaper))
                .shadow(color: Color(hex: "#6B3C28").opacity(0.08), radius: 18, y: 10)
                .padding(.horizontal, 22)
                .padding(.top, 22)
                .rise(shown, delay: 0.3)

                if store.graceDayUsedThisWeek && store.streak > 0 {
                    HStack(spacing: 10) {
                        Image(systemName: "heart.fill").foregroundColor(.mlGold)
                        Text("We used a grace day. Your \(store.streak)-day streak is safe.")
                            .font(.system(size: 14.5, weight: .medium))
                            .foregroundColor(Color.dn("#6B4E1F", "#E8C27A"))
                    }
                    .padding(.vertical, 12)
                    .padding(.horizontal, 16)
                    .background(Capsule().fill(Color.mlGoldTint))
                    .padding(.top, 16)
                    .rise(shown, delay: 0.4)
                }

                Spacer()

                PrimaryButton("Pick up at Day \(nextDay)") {
                    onContinue()
                }
                .padding(.horizontal, 22)
                .padding(.bottom, 12)
                .rise(shown, delay: 0.5)
            }
        }
        .onAppear { shown = true }
    }
}

// MARK: - Ask for a rating after her first win

/// Asks Apple to show the "Enjoying Bible for Moms?" rating pop-up once,
/// a moment after she finishes her very first day. Apple decides when it
/// actually appears (at most 3 times a year), and it never shows in TestFlight.
enum ReviewAsk {
    private static let key = "askedForReviewAfterFirstWin"

    static func afterFirstWin(_ ask: @escaping () -> Void) {
        guard !UserDefaults.standard.bool(forKey: key) else { return }
        UserDefaults.standard.set(true, forKey: key)
        // Let the celebration land first
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.2) { ask() }
    }
}
