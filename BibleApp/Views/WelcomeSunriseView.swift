//
//  WelcomeSunriseView.swift
//  Bible for Moms
//
//  First onboarding screen (new users only): night fades to morning and the
//  sun rises behind a cross inside the arch. Then the words and Begin appear.
//  Tap anywhere to skip ahead.
//

import SwiftUI

struct WelcomeSunriseView: View {
    var onBegin: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var morning = false
    @State private var sunUp = false
    @State private var showText = false
    @State private var birds = false

    private let nightStars: [CGPoint] = [
        CGPoint(x: 0.12, y: 0.10), CGPoint(x: 0.31, y: 0.18), CGPoint(x: 0.77, y: 0.13),
        CGPoint(x: 0.87, y: 0.27), CGPoint(x: 0.08, y: 0.36), CGPoint(x: 0.64, y: 0.07),
        CGPoint(x: 0.49, y: 0.83), CGPoint(x: 0.18, y: 0.74), CGPoint(x: 0.9, y: 0.66)
    ]

    var body: some View {
        ZStack {
            // Night sky over the whole screen. Removed once morning arrives so it stops drawing.
            if !morning || !showText {
                ZStack {
                    LinearGradient(colors: [Color(hex: "#17131F"), Color(hex: "#2A2233"), Color(hex: "#4A3A52")],
                                   startPoint: .top, endPoint: .bottom)
                    if !morning {
                        TwinklingStars(points: nightStars)
                    }
                }
                .ignoresSafeArea()
                .opacity(morning ? 0 : 1)
            }

            VStack(spacing: 0) {
                HStack(spacing: 8) {
                    Image(systemName: "book.closed")
                        .font(.system(size: 15))
                        .foregroundColor(.mlClay)
                    Text("Bible for Moms")
                        .font(.mlSerif(18))
                        .foregroundColor(.mlInk)
                }
                .opacity(showText ? 1 : 0)
                .padding(.top, 24)

                SunriseArch(morning: morning, sunUp: sunUp, birds: birds)
                    .padding(.top, 30)

                AccentHeading(text: "A quiet moment\nwith God, made\n", accent: "for moms.", size: 33)
                    .padding(.top, 34)
                    .opacity(showText ? 1 : 0)
                    .offset(y: showText ? 0 : 12)

                Text("Two minutes or twenty.\nWhatever today allows.")
                    .font(.system(size: 16))
                    .foregroundColor(.mlInkSoft)
                    .multilineTextAlignment(.center)
                    .lineSpacing(4)
                    .padding(.top, 14)
                    .opacity(showText ? 1 : 0)

                Spacer(minLength: 16)

                PrimaryButton("Begin", action: onBegin)
                    .opacity(showText ? 1 : 0)
                    .allowsHitTesting(showText)

                Text("Free to start · No account needed")
                    .font(.system(size: 13))
                    .foregroundColor(.mlInkSoft)
                    .padding(.top, 14)
                    .opacity(showText ? 1 : 0)
            }
            .padding(.horizontal, 32)
            .padding(.bottom, 16)
        }
        .contentShape(Rectangle())
        .onTapGesture { if !showText { skipToEnd() } }
        .onAppear(perform: play)
    }

    private func play() {
        if reduceMotion { skipToEnd(); return }
        withAnimation(.easeInOut(duration: 2.4).delay(0.4)) { morning = true }
        withAnimation(.timingCurve(0.45, 0, 0.2, 1, duration: 2.8).delay(0.4)) { sunUp = true }
        withAnimation(.easeOut(duration: 0.8).delay(2.4)) { showText = true }
        withAnimation(.easeOut(duration: 1.2).delay(2.7)) { birds = true }
    }

    private func skipToEnd() {
        withAnimation(.easeOut(duration: 0.4)) {
            morning = true; sunUp = true; showText = true; birds = true
        }
    }
}

/// The arch with the sunrise. Everything is sized and clipped INSIDE this view,
/// so nothing can spill outside the arch.
struct SunriseArch: View {
    let morning: Bool
    let sunUp: Bool
    let birds: Bool

    private let width: CGFloat = 236
    private let height: CGFloat = 296
    /// Where the sun ends up, measured up from the bottom of the arch.
    private let sunCenterFromBottom: CGFloat = 92

    var body: some View {
        ZStack(alignment: .bottom) {
            LinearGradient(colors: [Color(hex: "#F1D5CB"), Color(hex: "#F7E1CE"), Color(hex: "#FBEBD2")],
                           startPoint: .top, endPoint: .bottom)
            LinearGradient(colors: [Color(hex: "#221B2C"), Color(hex: "#3D3148"), Color(hex: "#5A4660")],
                           startPoint: .top, endPoint: .bottom)
                .opacity(morning ? 0 : 1)

            // Rays + glow + sun, all centered on the sun's final spot
            RaysLayer(size: 420, centerFromBottom: sunCenterFromBottom, count: 14, strength: 0.32)
                .opacity(sunUp ? 1 : 0)

            Circle()
                .fill(RadialGradient(colors: [Color(hex: "#FFE8BE"), Color(hex: "#FFD6A0").opacity(0.7), Color(hex: "#FFD6A0").opacity(0)],
                                     center: .center, startRadius: 0, endRadius: 115))
                .frame(width: 230, height: 230)
                .offset(y: 115 - sunCenterFromBottom)
                .scaleEffect(sunUp ? 1 : 0.55)
                .opacity(sunUp ? 1 : 0)

            Circle()
                .fill(Color(hex: "#FFE7B8"))
                .frame(width: 56, height: 56)
                .shadow(color: Color(hex: "#FFDCA0").opacity(0.85), radius: 26)
                .offset(y: sunUp ? -(sunCenterFromBottom - 28) : 30)

            BirdsShape()
                .stroke(Color(hex: "#8C6E62"), style: StrokeStyle(lineWidth: 1.4, lineCap: .round))
                .frame(width: 70, height: 26)
                .offset(x: birds ? -26 : -48, y: -196)
                .opacity(birds ? 1 : 0)

            Hills(height: 126)
            Hills(colors: [Color(hex: "#4B4054"), Color(hex: "#3B3244"), Color(hex: "#2C2533")], height: 126)
                .opacity(morning ? 0 : 1)

            // The cross stands on the center hill, with the sun rising behind it
            CrossShape()
                .fill(Color(hex: "#6F5A4E"))
                .frame(width: 22, height: 48)
                .offset(y: -66)
        }
        .frame(width: width, height: height)
        .clipShape(ArchShape(bottomRadius: 26))
        .overlay(ArchShape(bottomRadius: 26).stroke(Color.white.opacity(0.6), lineWidth: 1))
        .compositingGroup()
        .shadow(color: Color.mlClay.opacity(0.18), radius: 22, y: 18)
        .accessibilityHidden(true)
    }
}
