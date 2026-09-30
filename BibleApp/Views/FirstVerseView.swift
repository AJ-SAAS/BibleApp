//
//  FirstVerseView.swift
//  Bible for Moms
//
//  Her first gift before any ask: a verse picked from her answers
//  and a short written prayer. She can save it right away.
//

import SwiftUI

struct FirstVerseView: View {
    @ObservedObject var answers: OnboardingAnswers
    let onContinue: () -> Void

    @StateObject private var savedStore = SavedPromisesStore.shared
    @State private var shown = false
    @State private var glow = false

    private var verse: OBVerse { answers.firstVerse }
    private var isEvening: Bool { Calendar.current.component(.hour, from: Date()) >= 17 }

    private var promise: MomPromise {
        MomPromise(situation: "Your first verse",
                   reflection: answers.firstPrayer,
                   verse: verse.text,
                   reference: verse.reference,
                   category: verse.category)
    }

    private var isSaved: Bool {
        savedStore.isSaved(situation: promise.situation, verse: promise.verse)
    }

    var body: some View {
        VStack(spacing: 0) {
            Text(isEvening ? "A VERSE FOR YOU TONIGHT" : "A VERSE FOR YOU TODAY")
                .font(.system(size: 12, weight: .semibold))
                .tracking(1.6)
                .foregroundColor(.mlClay)
                .padding(.top, 36)

            Text(answers.trimmedName.isEmpty ? "This one's yours." : "\(answers.trimmedName), this one's yours.")
                .font(.mlSerif(20)).italic()
                .foregroundColor(.mlInk)
                .padding(.top, 6)

            eveningArch
                .frame(width: 230, height: 200)
                .padding(.top, 20)

            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {
                    Text("\u{201C}\(verse.text)\u{201D}")
                        .font(.mlSerif(23, weight: .light)).italic()
                        .foregroundColor(.mlInk)
                        .multilineTextAlignment(.center)
                        .lineSpacing(5)
                        .rise(shown, delay: 0.4)

                    Text("\(verse.reference.uppercased()) · KJV")
                        .font(.system(size: 12, weight: .semibold))
                        .tracking(1.6)
                        .foregroundColor(.mlInkSoft)
                        .padding(.top, 12)
                        .rise(shown, delay: 0.6)

                    VStack(alignment: .leading, spacing: 8) {
                        HStack(spacing: 6) {
                            Image(systemName: "hands.sparkles")
                                .font(.system(size: 12))
                            Text(isEvening ? "A PRAYER FOR TONIGHT" : "A PRAYER FOR TODAY")
                                .font(.system(size: 11.5, weight: .semibold))
                                .tracking(1.4)
                        }
                        .foregroundColor(.mlClay)
                        Text(answers.firstPrayer)
                            .font(.mlSerif(17.5))
                            .foregroundColor(.mlInk)
                            .lineSpacing(4)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(18)
                    .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 24))
                    .overlay(RoundedRectangle(cornerRadius: 24).stroke(Color.white.opacity(0.9), lineWidth: 1))
                    .padding(.top, 22)
                    .rise(shown, delay: 1.0)
                }
                .padding(.top, 22)
                .padding(.bottom, 12)
            }

            HStack(spacing: 10) {
                Button {
                    Haptics.tap()
                    withAnimation(.spring()) { savedStore.toggle(promise) }
                } label: {
                    Image(systemName: isSaved ? "heart.fill" : "heart")
                        .font(.system(size: 20))
                        .foregroundColor(.mlClay)
                        .frame(width: 56, height: 56)
                        .background(.ultraThinMaterial, in: Circle())
                        .overlay(Circle().stroke(Color.white.opacity(0.9), lineWidth: 1))
                }
                .buttonStyle(.plain)
                .accessibilityLabel(isSaved ? "Saved" : "Save this verse")

                PrimaryButton("Continue", action: onContinue)
            }
            .padding(.bottom, 12)
        }
        .padding(.horizontal, 24)
        .onAppear { shown = true; glow = true }
    }

    private var eveningArch: some View {
        ZStack(alignment: .bottom) {
            LinearGradient(colors: [Color(hex: "#5E4E6E"), Color(hex: "#9C7383"), Color(hex: "#E3A88E"), Color(hex: "#F2C3A0")],
                           startPoint: .top, endPoint: .bottom)
            TwinklingStars(points: [CGPoint(x: 0.24, y: 0.3), CGPoint(x: 0.38, y: 0.17), CGPoint(x: 0.48, y: 0.42), CGPoint(x: 0.8, y: 0.48)])
            CrescentMoon()
                .fill(Color.mlMoon)
                .frame(width: 34, height: 34)
                .breathing(glow, duration: 5)
                .offset(x: 50, y: -140)
            Hills(colors: [Color(hex: "#8A7288"), Color(hex: "#7A6378"), Color(hex: "#5A4A5E")], height: 80)
        }
        .clipShape(ArchShape(bottomRadius: 24))
        .shadow(color: Color(hex: "#5E4E6E").opacity(0.28), radius: 22, y: 20)
        .accessibilityHidden(true)
    }
}
