//
//  PlanReadyView.swift
//  Bible for Moms
//
//  "Your plan is ready, Sarah." Her real journey on a painted card,
//  then what she gets. (The next screen shows her path, day by day.)
//

import SwiftUI

struct PlanReadyView: View {
    @ObservedObject var answers: OnboardingAnswers
    let onContinue: () -> Void

    @State private var shown = false
    @State private var title = ""
    @State private var totalDays = 30

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("MADE FOR YOU")
                .font(.system(size: 12, weight: .bold))
                .tracking(2)
                .foregroundColor(.mlClay)
                .padding(.top, 30)
                .rise(shown)

            (Text(answers.trimmedName.isEmpty ? "Your plan is ready." : "Your plan is ready, ")
                .foregroundColor(.mlInk)
             + Text(answers.trimmedName.isEmpty ? "" : "\(answers.trimmedName).")
                .italic()
                .foregroundColor(.mlClay))
                .font(.mlSerif(36))
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 8)
                .rise(shown, delay: 0.15)

            journeyCard
                .padding(.top, 22)
                .scaleEffect(shown ? 1 : 0.96)
                .opacity(shown ? 1 : 0)
                .animation(.spring(response: 0.7, dampingFraction: 0.8).delay(0.35), value: shown)

            VStack(alignment: .leading, spacing: 14) {
                include("leaf.fill", "A \(totalDays)-day path, one small step a day", .mlSageDeep, .mlSageTint)
                include("hands.sparkles.fill", "Guided prayers and the full KJV Bible", .mlClay, .mlClayTint)
                include("bell.fill", "A gentle reminder at \(answers.reminderTimeLabel)", Color(hex: "#8C6A2E"), .mlGoldTint)
            }
            .padding(.top, 24)
            .rise(shown, delay: 0.8)

            Spacer(minLength: 12)

            PrimaryButton("Start my journey", action: onContinue)
                .padding(.bottom, 12)
                .rise(shown, delay: 1.0)
        }
        .padding(.horizontal, 24)
        .onAppear {
            load()
            shown = true
        }
    }

    private var journeyCard: some View {
        ZStack(alignment: .bottomLeading) {
            PaintedScene(light: .dawn, motherX: 0.3, crossX: 0.64, hillTop: 0.7, sunY: 0.48)
            LinearGradient(colors: [Color(hex: "#3C4230").opacity(0), Color(hex: "#3A4230").opacity(0.55)],
                           startPoint: .center, endPoint: .bottom)

            Text(title.isEmpty ? answers.journeyTitle : title)
                .font(.mlSerif(30))
                .foregroundColor(.mlPaper)
                .shadow(color: Color.black.opacity(0.25), radius: 10, y: 2)
                .padding(20)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(height: 250)
        .frame(maxWidth: .infinity)
        .overlay(alignment: .topLeading) {
            Text("\(totalDays) days · \(answers.minutesLabel) a day")
                .font(.system(size: 12, weight: .bold))
                .foregroundColor(.mlInk)
                .padding(.horizontal, 12)
                .frame(height: 30)
                .bfmGlass(Capsule())
                .padding(16)
        }
        .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
        .shadow(color: Color(hex: "#6B3C28").opacity(0.22), radius: 24, y: 18)
    }

    private func include(_ icon: String, _ text: String, _ tint: Color, _ fill: Color) -> some View {
        HStack(spacing: 14) {
            Image(systemName: icon)
                .font(.system(size: 15))
                .foregroundColor(tint)
                .frame(width: 38, height: 38)
                .background(Circle().fill(fill))
            Text(text)
                .font(.system(size: 16))
                .foregroundColor(.mlInk)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func load() {
        let id = JourneyStore.journeyID(for: answers.values(OBKey.moreOf))
        if let j = JourneyService.shared.loadJourneys().first(where: { $0.id == id }) {
            title = j.title
            totalDays = j.durationDays
        }
    }
}
