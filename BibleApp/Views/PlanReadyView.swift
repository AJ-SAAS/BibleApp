//
//  PlanReadyView.swift
//  Bible for Moms
//
//  "Your plan is ready, Sarah." Her journey, first days, and what's included.
//
//  TODO: when you're ready, swap the three sample day titles below for the
//  real days from JourneyService for the journey that matches focusWord.
//

import SwiftUI

struct PlanReadyView: View {
    @ObservedObject var answers: OnboardingAnswers
    let onContinue: () -> Void

    @State private var shown = false
    @State private var glow = false

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("MADE FOR YOU")
                .font(.system(size: 12, weight: .semibold))
                .tracking(1.6)
                .foregroundColor(.mlClay)
                .padding(.top, 40)

            AccentHeading(text: "Your plan is ready\(answers.trimmedName.isEmpty ? "." : ",\n")",
                          accent: answers.trimmedName.isEmpty ? "" : "\(answers.trimmedName).",
                          size: 34, alignment: .leading)
                .padding(.top, 8)
                .rise(shown, delay: 0.2)

            journeyCard
                .padding(.top, 24)
                .rise(shown, delay: 0.6)

            FlowLayout(spacing: 8) {
                chip("text.bubble", "Guided prayers")
                chip("book.closed", "Full KJV Bible")
                chip("heart", "Save the verses you love")
            }
            .frame(maxWidth: .infinity, alignment: .center)
            .padding(.top, 18)
            .rise(shown, delay: 1.1)

            Spacer()
            PrimaryButton("Start my journey", action: onContinue)
                .padding(.bottom, 12)
        }
        .padding(.horizontal, 24)
        .onAppear { shown = true; glow = true }
    }

    private var journeyCard: some View {
        VStack(alignment: .leading, spacing: 0) {
            ZStack(alignment: .topLeading) {
                ZStack(alignment: .bottom) {
                    LinearGradient(colors: [Color(hex: "#DCE4D4"), Color(hex: "#F2E3CF"), Color(hex: "#F7E6D2")],
                                   startPoint: .top, endPoint: .bottom)
                    RaysLayer(size: 300, centerFromBottom: 64, strength: 0.3)
                    Circle()
                        .fill(RadialGradient(colors: [Color(hex: "#FFECC8"), Color(hex: "#FFE2B4").opacity(0.6), Color(hex: "#FFE2B4").opacity(0)],
                                             center: .center, startRadius: 0, endRadius: 60))
                        .frame(width: 120, height: 120)
                        .breathing(glow)
                        .offset(y: -4)
                    Circle()
                        .fill(Color(hex: "#FFE3AE"))
                        .frame(width: 52, height: 52)
                        .shadow(color: Color(hex: "#FFDCA0").opacity(0.7), radius: 16)
                        .offset(y: -38)
                    Hills(colors: [Color(hex: "#C8D2BC"), Color(hex: "#B7C4AC"), Color(hex: "#8FA38A")], height: 80)
                    CrossShape()
                        .fill(Color(hex: "#6F5A4E"))
                        .frame(width: 22, height: 48)
                        .offset(y: -40)
                        .opacity(shown ? 1 : 0)
                        .animation(.easeOut(duration: 1).delay(0.8), value: shown)
                }
                .frame(maxWidth: .infinity)
                .frame(height: 150)
                .clipped()

                Text("30-day journey")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(Color(hex: "#3E4A3B"))
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(.ultraThinMaterial, in: Capsule())
                    .padding(16)
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(answers.journeyTitle)
                    .font(.mlSerif(24))
                    .foregroundColor(.mlInk)
                Text(answers.seasonPhrase)
                    .font(.system(size: 14))
                    .foregroundColor(.mlInkSoft)
            }
            .padding(.horizontal, 20)
            .padding(.top, 16)

            VStack(spacing: 0) {
                dayRow(1, "A quiet place to begin", "\(answers.minutesLabel) · \(answers.reminderIsEvening ? "Tonight" : "Today"), \(answers.reminderTimeLabel)", highlighted: true)
                dayRow(2, "Rest is not a reward", answers.minutesLabel)
                dayRow(3, "You were never meant to do this alone", answers.minutesLabel)
            }
            .padding(12)
        }
        .background(RoundedRectangle(cornerRadius: 28).fill(Color.mlPaper))
        .clipShape(RoundedRectangle(cornerRadius: 28))
        .shadow(color: Color.mlClay.opacity(0.14), radius: 20, y: 16)
    }

    private func dayRow(_ n: Int, _ title: String, _ detail: String, highlighted: Bool = false) -> some View {
        HStack(spacing: 12) {
            Text("\(n)")
                .font(.system(size: 14, weight: .bold))
                .foregroundColor(highlighted ? .mlPaper : .mlInkSoft)
                .frame(width: 36, height: 36)
                .background(Circle().fill(highlighted ? Color.mlClay : Color.clear))
                .overlay(Circle().stroke(highlighted ? Color.clear : Color(hex: "#E0D2C3"), lineWidth: 1.5))
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 15, weight: highlighted ? .semibold : .regular))
                    .foregroundColor(.mlInk)
                Text(detail)
                    .font(.system(size: 12.5))
                    .foregroundColor(highlighted ? Color(hex: "#5C3A2E") : .mlInkSoft)
            }
            Spacer()
        }
        .padding(12)
        .background(RoundedRectangle(cornerRadius: 18).fill(highlighted ? Color.mlClayTint : Color.clear))
    }

    private func chip(_ icon: String, _ text: String) -> some View {
        HStack(spacing: 6) {
            Image(systemName: icon).font(.system(size: 12)).foregroundColor(.mlClay)
            Text(text).font(.system(size: 13)).foregroundColor(.mlInk)
        }
        .padding(.horizontal, 12)
        .frame(height: 34)
        .background(Capsule().fill(Color.mlPaper.opacity(0.8)))
    }
}
