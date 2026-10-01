//
//  WelcomeSunriseView.swift
//  Bible for Moms
//
//  First onboarding screen (new users only).
//  It opens on a warm, starry night. The sky slowly turns to morning and the
//  sun rises right behind the cross, with a mother and baby on the hill.
//  Then the words and Begin rise in. Tap anywhere to skip ahead.
//

import SwiftUI

struct WelcomeSunriseView: View {
    var onBegin: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var morning = false   // sky + hills turn from night to dawn
    @State private var sunUp = false     // the sun rises behind the cross
    @State private var rays = false      // light rays fade in
    @State private var birds = false
    @State private var showText = false

    var body: some View {
        ZStack(alignment: .top) {
            Color.mlCream.ignoresSafeArea()

            SunriseScene(morning: morning, sunUp: sunUp, rays: rays, birds: birds)
                .containerRelativeFrame(.vertical) { h, _ in h * 0.66 }
                .frame(maxWidth: .infinity)
                .ignoresSafeArea(edges: .top)

            VStack(spacing: 0) {
                HStack(spacing: 8) {
                    RadiantCross()
                        .fill(Color.mlClay)
                        .frame(width: 12, height: 24)
                    Text("Bible for Moms")
                        .font(.mlSerif(19))
                        .foregroundColor(morning ? .mlInk : Color(hex: "#F6EADF"))
                }
                .padding(.top, 18)
                .animation(.easeInOut(duration: 2.4), value: morning)

                Spacer()

                VStack(alignment: .leading, spacing: 12) {
                    (Text("A quiet moment with God, made for ")
                        .foregroundColor(.mlInk)
                     + Text("moms.")
                        .italic()
                        .foregroundColor(.mlClay))
                        .font(.mlSerif(40))
                        .fixedSize(horizontal: false, vertical: true)
                    Text("Two minutes or twenty. Whatever today allows.")
                        .font(.system(size: 17))
                        .foregroundColor(.mlInkSoft)
                        .lineSpacing(3)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 6)
                .rise(showText)

                PrimaryButton("Begin", action: onBegin)
                    .padding(.top, 28)
                    .opacity(showText ? 1 : 0)
                    .animation(.easeOut(duration: 0.8).delay(0.4), value: showText)
                    .allowsHitTesting(showText)

                Text("Free to start · No account needed")
                    .font(.system(size: 13.5))
                    .foregroundColor(Color(hex: "#8C7B70"))
                    .padding(.top, 14)
                    .opacity(showText ? 1 : 0)
                    .animation(.easeOut(duration: 0.8).delay(0.5), value: showText)
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 16)
        }
        .contentShape(Rectangle())
        .onTapGesture { if !showText { skipToEnd() } }
        .onAppear(perform: play)
    }

    private func play() {
        if reduceMotion { skipToEnd(); return }
        withAnimation(.easeInOut(duration: 2.8).delay(0.6)) { morning = true }
        withAnimation(.timingCurve(0.3, 0, 0.2, 1, duration: 3.2).delay(0.6)) { sunUp = true }
        withAnimation(.easeOut(duration: 2.0).delay(2.0)) { rays = true }
        withAnimation(.easeOut(duration: 1.6).delay(3.0)) { birds = true }
        DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) { showText = true }
    }

    private func skipToEnd() {
        withAnimation(.easeOut(duration: 0.5)) {
            morning = true; sunUp = true; rays = true; birds = true
        }
        showText = true
    }
}

// MARK: - The night-to-sunrise scene

struct SunriseScene: View {
    let morning: Bool
    let sunUp: Bool
    let rays: Bool
    let birds: Bool

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var turning = false
    @State private var glowing = false

    private let crest: CGFloat = 0.70

    // Dawn and night palettes (night is warm brown, never purple)
    private let dawnSky = [Color(hex: "#EDC3AE"), Color(hex: "#F5D9C4"), Color(hex: "#FBEBD6")]
    private let nightSky = [Color(hex: "#211814"), Color(hex: "#33251F"), Color(hex: "#4E372E")]
    private let dawnHills = [Color(hex: "#C6D0B8"), Color(hex: "#9FB295"), Color(hex: "#7F9479")]
    private let nightHills = [Color(hex: "#3A2C26"), Color(hex: "#2C211C"), Color(hex: "#1F1714")]

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width, h = geo.size.height
            let crossBase = h * crest + 6
            let sunCenter = CGPoint(x: w * 0.5, y: sunUp ? crossBase - 74 : h * 0.98)

            ZStack(alignment: .topLeading) {
                // Sky
                LinearGradient(colors: dawnSky, startPoint: .top, endPoint: .bottom)
                LinearGradient(colors: nightSky, startPoint: .top, endPoint: .bottom)
                    .opacity(morning ? 0 : 1)

                // Stars fade as the sky lightens
                TwinklingStars(points: [
                    CGPoint(x: 0.1, y: 0.12), CGPoint(x: 0.24, y: 0.28), CGPoint(x: 0.4, y: 0.08),
                    CGPoint(x: 0.62, y: 0.2), CGPoint(x: 0.78, y: 0.1), CGPoint(x: 0.9, y: 0.32),
                    CGPoint(x: 0.16, y: 0.44), CGPoint(x: 0.84, y: 0.48), CGPoint(x: 0.5, y: 0.34)
                ])
                .opacity(morning ? 0 : 1)

                // Soft clouds appear with the morning
                Group {
                    Capsule().fill(Color(hex: "#FFF4E6").opacity(0.45))
                        .frame(width: w * 0.7, height: h * 0.08)
                        .position(x: w * 0.2, y: h * 0.2)
                    Capsule().fill(Color(hex: "#FFF4E6").opacity(0.4))
                        .frame(width: w * 0.55, height: h * 0.06)
                        .position(x: w * 0.86, y: h * 0.32)
                }
                .blur(radius: 10)
                .opacity(morning ? 1 : 0)

                // Light rays from the sun
                SunRays(count: 14)
                    .fill(Color(hex: "#FFF3DA").opacity(0.38))
                    .frame(width: w * 2.4, height: w * 2.4)
                    .rotationEffect(.degrees(turning ? 360 : 0))
                    .position(sunCenter)
                    .blur(radius: 2)
                    .opacity(rays ? 1 : 0)

                // Sun glow + sun, rising from behind the hills
                Circle()
                    .fill(Color(hex: "#FFE3AE"))
                    .frame(width: w * 0.8, height: w * 0.8)
                    .blur(radius: 34)
                    .opacity(sunUp ? (glowing ? 0.85 : 0.65) : 0.25)
                    .position(sunCenter)
                Circle()
                    .fill(RadialGradient(colors: [Color(hex: "#FFF6E0"), Color(hex: "#FFE3AE")],
                                         center: .center, startRadius: 2, endRadius: w * 0.12))
                    .frame(width: w * 0.24, height: w * 0.24)
                    .shadow(color: Color(hex: "#FFDCA0").opacity(0.9), radius: 24)
                    .position(sunCenter)

                // The cross stands on the hill, the sun right behind it
                ZStack {
                    RadiantCross().fill(Color(hex: "#5A463C"))
                    RadiantCross().fill(Color(hex: "#17110E")).opacity(morning ? 0 : 1)
                }
                .frame(width: 40, height: 86)
                .shadow(color: Color(hex: "#FFE3AE").opacity(sunUp ? 0.9 : 0), radius: 16)
                .position(x: w * 0.5, y: crossBase - 43)

                // Mother holding her baby, looking toward the cross
                ZStack {
                    MotherShape().fill(Color(hex: "#6A5448"))
                    MotherShape().fill(Color(hex: "#17110E")).opacity(morning ? 0 : 1)
                }
                .frame(width: 40, height: 58)
                .position(x: w * 0.27, y: h * crest - 22)

                // Hills: far, middle, near
                hill(crest: crest, seed: 1, index: 0)
                hill(crest: crest + 0.12, seed: 2, index: 1)
                hill(crest: crest + 0.23, seed: 3, index: 2)

                // A lit window in the valley, only at night
                RoundedRectangle(cornerRadius: 2)
                    .fill(Color(hex: "#FFD9A0"))
                    .frame(width: 14, height: 10)
                    .shadow(color: Color(hex: "#FFD9A0").opacity(0.8), radius: 10)
                    .position(x: w * 0.78, y: h * (crest + 0.17))
                    .opacity(morning ? 0 : 1)

                // Birds after sunrise
                BirdsShape()
                    .stroke(Color(hex: "#8C6E62"), style: StrokeStyle(lineWidth: 1.5, lineCap: .round))
                    .frame(width: 74, height: 26)
                    .position(x: birds ? w * 0.3 : w * 0.18, y: h * 0.3)
                    .opacity(birds ? 1 : 0)

                PaperGrain().opacity(0.9)

                // Melt into the page
                LinearGradient(stops: [.init(color: Color.mlCream.opacity(0), location: 0.78),
                                       .init(color: Color.mlCream, location: 1)],
                               startPoint: .top, endPoint: .bottom)
            }
            .frame(width: w, height: h)
            .clipped()
        }
        .accessibilityHidden(true)
        .onAppear {
            guard !reduceMotion else { return }
            withAnimation(.linear(duration: 140).repeatForever(autoreverses: false)) { turning = true }
            withAnimation(.easeInOut(duration: 6).repeatForever(autoreverses: true)) { glowing = true }
        }
    }

    private func hill(crest: CGFloat, seed: Int, index: Int) -> some View {
        ZStack {
            PaintedHill(crest: min(crest, 0.98), seed: seed).fill(dawnHills[index])
            PaintedHill(crest: min(crest, 0.98), seed: seed).fill(nightHills[index]).opacity(morning ? 0 : 1)
        }
    }
}

/// A slender, hand-proportioned cross: the upright gently widens toward
/// the ground, and the crossbar sits a little above a third of the way down.
struct RadiantCross: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width, h = rect.height
        let topW = w * 0.17
        let bottomW = w * 0.22
        var beam = Path()
        beam.move(to: CGPoint(x: rect.midX - topW / 2, y: rect.minY + topW * 0.3))
        beam.addQuadCurve(to: CGPoint(x: rect.midX + topW / 2, y: rect.minY + topW * 0.3),
                          control: CGPoint(x: rect.midX, y: rect.minY - topW * 0.2))
        beam.addLine(to: CGPoint(x: rect.midX + bottomW / 2, y: rect.maxY))
        beam.addLine(to: CGPoint(x: rect.midX - bottomW / 2, y: rect.maxY))
        beam.closeSubpath()

        let barH = w * 0.15
        let barY = rect.minY + h * 0.27
        let bar = Path(roundedRect: CGRect(x: rect.minX, y: barY, width: w, height: barH),
                       cornerRadius: barH * 0.35)
        return beam.union(bar)
    }
}
