//
//  GiftView.swift
//  Bible for Moms
//
//  "A gift for you": the trial days count up softly (1...7),
//  a warm halo blooms, and petals drift down. Soft haptic on each number.
//

import SwiftUI

struct GiftView: View {
    let trialDays: Int
    let onContinue: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var number = 0
    @State private var landed = false
    @State private var petalsStart: Date? = nil
    @State private var shown = false

    var body: some View {
        ZStack {
            FloatingMotes(count: 6, color: Color(hex: "#E8B77E"))

            VStack(spacing: 0) {
                Text("A GIFT FOR YOU")
                    .font(.system(size: 12, weight: .semibold))
                    .tracking(1.8)
                    .foregroundColor(.mlClay)
                    .padding(.top, 44)

                ZStack(alignment: .bottom) {
                    LinearGradient(colors: [Color(hex: "#F1D5CB"), Color(hex: "#F7E1CE"), Color(hex: "#FBEBD2")],
                                   startPoint: .top, endPoint: .bottom)
                    RaysLayer(size: 380, centerFromBottom: 120, strength: 0.4)
                    Circle()
                        .fill(RadialGradient(colors: [Color(hex: "#FFF4E2"), Color(hex: "#FFE8D2").opacity(0.55), .clear],
                                             center: .center, startRadius: 0, endRadius: 80))
                        .frame(width: 160, height: 160)
                        .scaleEffect(landed ? 1.2 : 0.5)
                        .opacity(landed ? 0.9 : 0)
                        .offset(y: -82)
                    Hills(height: 70)

                    VStack(spacing: 4) {
                        ZStack {
                            if number > 0 {
                                Text("\(number)")
                                    .font(.mlSerif(100, weight: .light)).italic()
                                    .foregroundColor(.mlClay)
                                    .id(number)
                                    .transition(.asymmetric(
                                        insertion: .modifier(active: SoftBlur(amount: 8, y: 18), identity: SoftBlur(amount: 0, y: 0)).combined(with: .opacity),
                                        removal: .modifier(active: SoftBlur(amount: 8, y: -18), identity: SoftBlur(amount: 0, y: 0)).combined(with: .opacity)
                                    ))
                            }
                        }
                        .frame(height: 104)
                        .scaleEffect(landed ? 1.0 : 0.98)

                        Text("DAYS FREE")
                            .font(.system(size: 12, weight: .bold))
                            .tracking(2.4)
                            .foregroundColor(.mlClayDeep)
                            .opacity(landed ? 1 : 0)
                            .offset(y: landed ? 0 : 8)
                    }
                    .padding(.bottom, 92)
                }
                .frame(width: 220, height: 280)
                .clipShape(ArchShape(bottomRadius: 26))
                .shadow(color: Color.mlClay.opacity(0.2), radius: 24, y: 20)
                .padding(.top, 26)

                AccentHeading(text: trialDays == 7 ? "A whole week of everything, " : "\(trialDays) days of everything, ",
                              accent: "on us.", size: 33)
                    .padding(.top, 32)
                    .rise(shown, delay: 0.2)

                Text("Every journey, every prayer, every verse.\nJust for you.")
                    .font(.system(size: 16))
                    .foregroundColor(.mlInkSoft)
                    .multilineTextAlignment(.center)
                    .lineSpacing(4)
                    .padding(.top, 12)
                    .rise(shown, delay: 0.4)

                Spacer()
                PrimaryButton("Open my gift", action: onContinue)
                    .padding(.bottom, 12)
            }
            .padding(.horizontal, 28)

            // Petals drawn above everything, blooming out from the number
            if let start = petalsStart {
                PetalShower(start: start)
                    .allowsHitTesting(false)
                    .ignoresSafeArea()
            }
        }
        .task { await play() }
    }

    @MainActor
    private func play() async {
        shown = true
        if reduceMotion {
            number = trialDays
            landed = true
            return
        }
        try? await Task.sleep(nanoseconds: 400_000_000)
        for n in 1...max(trialDays, 1) {
            withAnimation(.timingCurve(0.33, 0, 0.2, 1, duration: 0.45)) { number = n }
            if n < trialDays {
                Haptics.tick()
                try? await Task.sleep(nanoseconds: 320_000_000)
            }
        }
        withAnimation(.easeOut(duration: 1.1)) { landed = true }
        Haptics.success()
        try? await Task.sleep(nanoseconds: 250_000_000)
        petalsStart = Date()
    }
}

/// Blur + vertical drift used for the soft number crossfade.
private struct SoftBlur: ViewModifier {
    let amount: CGFloat
    let y: CGFloat
    func body(content: Content) -> some View {
        content.blur(radius: amount).offset(y: y)
    }
}

/// Soft petals: bloom outward, then sway as they drift down and fade.
struct PetalShower: View {
    let start: Date
    var count: Int = 28
    /// Where the petals burst from, measured down from the top safe area edge.
    var originFromTop: CGFloat = 44 + 16 + 26 + 150

    private struct Petal {
        let angle: Double, distance: Double, sway: Double, fall: Double
        let spin: Double, size: CGSize, color: Color, life: Double
    }

    private let petals: [Petal]

    init(start: Date, count: Int = 28, originFromTop: CGFloat = 44 + 16 + 26 + 150) {
        self.start = start
        self.count = count
        self.originFromTop = originFromTop
        var rng = SystemRandomNumberGenerator()
        let colors = ["#F2C4BA", "#E8A0A0", "#F7DCC9", "#EFCB8A", "#D9A3A8", "#FFF4EC", "#C9D3BE", "#E7B9A9"].map { Color(hex: $0) }
        petals = (0..<count).map { i in
            Petal(angle: Double.random(in: (-.pi * 0.92)...(-.pi * 0.08), using: &rng),
                  distance: Double.random(in: 55...150, using: &rng),
                  sway: Double.random(in: 14...26, using: &rng) * (i % 2 == 0 ? 1 : -1),
                  fall: Double.random(in: 190...300, using: &rng),
                  spin: Double.random(in: 200...520, using: &rng),
                  size: [CGSize(width: 8, height: 12), CGSize(width: 7, height: 10), CGSize(width: 9, height: 13), CGSize(width: 6, height: 9)][i % 4],
                  color: colors[i % colors.count],
                  life: Double.random(in: 3.0...3.8, using: &rng))
        }
    }

    var body: some View {
        GeometryReader { geo in
            let ox = Double(geo.size.width / 2)
            let oy = Double(geo.safeAreaInsets.top + originFromTop)
            TimelineView(.animation) { timeline in
                let t = timeline.date.timeIntervalSince(start)
                Canvas { ctx, _ in
                    for p in petals {
                        guard t < p.life else { continue }
                        let burst = min(t / 0.8, 1)
                        let eased = 1 - pow(1 - burst, 3)
                        let fallT = max(0, t - 0.8) / (p.life - 0.8)
                        let x = ox + cos(p.angle) * p.distance * eased + sin(fallT * .pi * 2) * p.sway
                        let y = oy + sin(p.angle) * p.distance * eased + p.fall * fallT
                        let alpha = t < 0.15 ? t / 0.15 : max(0, 1 - pow(fallT, 1.6))
                        var c = ctx
                        c.opacity = alpha
                        c.translateBy(x: CGFloat(x), y: CGFloat(y))
                        c.rotate(by: .degrees(p.spin * t / p.life))
                        let rect = CGRect(x: -p.size.width / 2, y: -p.size.height / 2, width: p.size.width, height: p.size.height)
                        c.fill(Path(ellipseIn: rect), with: .color(p.color))
                    }
                }
            }
        }
    }
}
