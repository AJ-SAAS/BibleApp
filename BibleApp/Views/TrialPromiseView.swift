//
//  TrialPromiseView.swift
//  Bible for Moms
//
//  "We'll remind you before your free trial ends." Shown right before the paywall.
//

import SwiftUI

struct TrialPromiseView: View {
    @ObservedObject var answers: OnboardingAnswers
    let onContinue: () -> Void

    @EnvironmentObject private var purchaseViewModel: PurchaseViewModel
    @State private var shown = false
    @State private var ring = false

    private var reminderDateLabel: String {
        let days = purchaseViewModel.headlineTrialDays
        let before = days >= 7 ? 2 : 1
        let date = Calendar.current.date(byAdding: .day, value: max(days - before, 0), to: Date()) ?? Date()
        return date.formatted(.dateTime.weekday(.abbreviated).month(.abbreviated).day())
    }

    private var daysBefore: Int { purchaseViewModel.headlineTrialDays >= 7 ? 2 : 1 }

    var body: some View {
        VStack(spacing: 0) {
            (Text("We'll remind you ") + Text("before").italic().foregroundColor(.mlClay) + Text(" your free trial ends."))
                .font(.mlSerif(33))
                .foregroundColor(.mlInk)
                .multilineTextAlignment(.center)
                .lineSpacing(3)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 70)
                .rise(shown, delay: 0.2)

            Text("No surprises. No pressure.\nCancel anytime in Settings.")
                .font(.system(size: 16))
                .foregroundColor(.mlInkSoft)
                .multilineTextAlignment(.center)
                .lineSpacing(4)
                .padding(.top, 14)
                .rise(shown, delay: 0.4)

            ZStack(alignment: .top) {
                RoundedRectangle(cornerRadius: 24)
                    .fill(Color.white.opacity(0.35))
                    .frame(height: 92)
                    .padding(.horizontal, 24)
                    .rise(shown, delay: 1.3)
                RoundedRectangle(cornerRadius: 24)
                    .fill(Color.white.opacity(0.5))
                    .frame(height: 100)
                    .padding(.horizontal, 12)
                    .offset(y: 14)
                    .rise(shown, delay: 1.1)

                HStack(alignment: .top, spacing: 12) {
                    RoundedRectangle(cornerRadius: 10)
                        .fill(Color.mlCream)
                        .frame(width: 40, height: 40)
                        .overlay(Image(systemName: "book.closed").font(.system(size: 16)).foregroundColor(.mlClay))
                    VStack(alignment: .leading, spacing: 3) {
                        HStack {
                            Text("Bible for Moms").font(.system(size: 13, weight: .semibold))
                            Spacer()
                            Text(reminderDateLabel).font(.system(size: 12)).foregroundColor(.mlInkSoft)
                        }
                        Text(daysBefore == 1 ? "Your free trial ends tomorrow" : "Your free trial ends in 2 days")
                            .font(.system(size: 14.5, weight: .semibold))
                        Text("Keep going, or cancel. It's completely up to you\(answers.commaName).")
                            .font(.system(size: 14))
                            .foregroundColor(Color(hex: "#5A4A43"))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .foregroundColor(.mlInk)
                }
                .padding(16)
                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 24))
                .overlay(RoundedRectangle(cornerRadius: 24).stroke(Color.white.opacity(0.95), lineWidth: 1))
                .shadow(color: .black.opacity(0.1), radius: 20, y: 14)
                .offset(y: shown ? 30 : -6)
                .opacity(shown ? 1 : 0)
                .animation(.spring(response: 0.6, dampingFraction: 0.7).delay(0.7), value: shown)

                Image(systemName: "bell")
                    .font(.system(size: 34, weight: .light))
                    .foregroundColor(.mlClay)
                    .rotationEffect(.degrees(ring ? 12 : 0), anchor: .top)
                    .animation(ring ? .easeInOut(duration: 0.18).repeatCount(5, autoreverses: true) : .default, value: ring)
                    .offset(y: 170)
            }
            .frame(height: 230)
            .padding(.top, 48)

            Spacer()
            PrimaryButton("Sounds good", action: onContinue)
                .padding(.bottom, 12)
        }
        .padding(.horizontal, 28)
        .onAppear {
            shown = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.6) { ring = true }
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.6) { ring = false }
        }
    }
}

