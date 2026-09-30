//
//  WelcomeHomeView.swift
//  Bible for Moms
//
//  Shown once, right after the paywall (whether she subscribed or closed it).
//  A warm welcome before Home: the dawn arch, a few petals, one encouraging line.
//

import SwiftUI

struct WelcomeHomeView: View {
    @ObservedObject var answers: OnboardingAnswers
    let onFinish: () -> Void

    @EnvironmentObject private var purchaseViewModel: PurchaseViewModel
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var shown = false
    @State private var petalsStart: Date? = nil

    private let archTop: CGFloat = 70
    private let archHeight: CGFloat = 230

    private var pillText: String? {
        if let days = purchaseViewModel.activeTrialDaysLeft {
            return days == 1 ? "Your free day has begun" : "Your \(days) free days have begun"
        }
        if purchaseViewModel.isPremium { return "Your plan is active" }
        return nil
    }

    var body: some View {
        ZStack {
            FloatingMotes(count: 6, color: Color(hex: "#E8B77E"))

            VStack(spacing: 0) {
                SmallDawnArch(width: 184, height: archHeight)
                    .overlay(alignment: .bottom) {
                        CrossShape()
                            .fill(Color(hex: "#6F5A4E"))
                            .frame(width: 20, height: 42)
                            .offset(y: -archHeight * 0.3)
                    }
                    .scaleEffect(shown ? 1 : 0.94)
                    .opacity(shown ? 1 : 0)
                    .animation(.easeOut(duration: 1.0), value: shown)
                    .padding(.top, archTop)

                if let pillText {
                    HStack(spacing: 6) {
                        Image(systemName: "gift")
                            .font(.system(size: 12, weight: .semibold))
                        Text(pillText)
                            .font(.system(size: 13, weight: .semibold))
                    }
                    .foregroundColor(Color(hex: "#3E4A3B"))
                    .padding(.horizontal, 14)
                    .padding(.vertical, 7)
                    .background(Capsule().fill(Color.mlSageTint))
                    .padding(.top, 26)
                    .rise(shown, delay: 0.5)
                }

                AccentHeading(text: answers.trimmedName.isEmpty ? "Welcome home." : "Welcome home,\n",
                              accent: answers.trimmedName.isEmpty ? "" : "\(answers.trimmedName).",
                              size: 34)
                    .padding(.top, pillText == nil ? 32 : 18)
                    .rise(shown, delay: 0.7)

                Text("You made room for God today.\nThat's a beautiful place to start.")
                    .font(.system(size: 16))
                    .foregroundColor(.mlInkSoft)
                    .multilineTextAlignment(.center)
                    .lineSpacing(4)
                    .padding(.top, 12)
                    .rise(shown, delay: 1.0)

                VerseCard(text: "He which hath begun a good work in you will perform it.",
                          reference: "PHILIPPIANS 1:6 · KJV")
                    .padding(.top, 26)
                    .rise(shown, delay: 1.4)

                Spacer()

                PrimaryButton("Begin Day 1") {
                    Haptics.tap()
                    onFinish()
                }
                .rise(shown, delay: 1.8)
                .padding(.bottom, 12)
            }
            .padding(.horizontal, 28)

            if let start = petalsStart {
                PetalShower(start: start, count: 24, originFromTop: archTop + archHeight * 0.45)
                    .allowsHitTesting(false)
                    .ignoresSafeArea()
            }
        }
        .task {
            shown = true
            guard !reduceMotion else { return }
            try? await Task.sleep(nanoseconds: 600_000_000)
            Haptics.success()
            petalsStart = Date()
        }
    }
}
