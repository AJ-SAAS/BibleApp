//
//  PaintedScene.swift
//  Bible for Moms
//
//  The "Morning Light" painting: sky, sun, soft rays, hills, the small cross
//  and the mother, with a little paper grain. It follows her clock:
//  dawn, midday, dusk and night.
//
//  Placeholder for real illustrations. When the artwork arrives, swap the
//  body of PaintedScene for layered images and keep the same API.
//

import SwiftUI

// MARK: - Time of day

enum DayLight {
    case dawn, noon, dusk, night

    static var now: DayLight {
        let h = Calendar.current.component(.hour, from: Date())
        switch h {
        case 5..<11: return .dawn
        case 11..<16: return .noon
        case 16..<20: return .dusk
        default: return .night
        }
    }

    var isNight: Bool { self == .night }

    var sky: [Color] {
        switch self {
        case .dawn:  return [Color(hex: "#EDC3AE"), Color(hex: "#F5D9C4"), Color(hex: "#FBEBD6")]
        case .noon:  return [Color(hex: "#F3DDBE"), Color(hex: "#F8EAD2"), Color(hex: "#FCF4E6")]
        case .dusk:  return [Color(hex: "#D99A86"), Color(hex: "#E9B79C"), Color(hex: "#F2D2B6")]
        case .night: return [Color(hex: "#2A1E1A"), Color(hex: "#3A2A24"), Color(hex: "#553C33")]
        }
    }
    var sun: Color {
        switch self {
        case .dawn: return Color(hex: "#FFE3AE")
        case .noon: return Color(hex: "#FFF0C8")
        case .dusk: return Color(hex: "#FFD39A")
        case .night: return Color(hex: "#F6E3C6")
        }
    }
    var hills: [Color] {
        switch self {
        case .dawn:  return [Color(hex: "#C6D0B8"), Color(hex: "#9FB295"), Color(hex: "#7F9479")]
        case .noon:  return [Color(hex: "#D6D9B6"), Color(hex: "#B7C29C"), Color(hex: "#93A583")]
        case .dusk:  return [Color(hex: "#9E8C80"), Color(hex: "#7E6E64"), Color(hex: "#5E524B")]
        case .night: return [Color(hex: "#3E302A"), Color(hex: "#30251F"), Color(hex: "#231B17")]
        }
    }
    var figure: Color { self == .night ? Color(hex: "#1A1412") : Color(hex: "#6A5448") }
}

// MARK: - The painting

struct PaintedScene: View {
    var light: DayLight = .now
    var showMother: Bool = true
    var showCross: Bool = true
    var motherX: CGFloat = 0.34
    var crossX: CGFloat = 0.62
    var hillTop: CGFloat = 0.66
    var sunY: CGFloat = 0.46
    /// Paints a soft fade into this color at the bottom (e.g. the page color).
    var fadeTo: Color? = nil
    var fadeStart: CGFloat = 0.7

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var turning = false
    @State private var glowing = false

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width, h = geo.size.height
            let sunPoint = light.isNight ? CGPoint(x: w * 0.7, y: max(h * 0.12, 54)) : CGPoint(x: w * 0.5, y: h * sunY)
            ZStack(alignment: .topLeading) {
                LinearGradient(colors: light.sky, startPoint: .top, endPoint: .bottom)

                // Soft clouds
                Group {
                    Capsule().fill(Color(hex: "#FFF4E6").opacity(light.isNight ? 0.06 : 0.45))
                        .frame(width: w * 0.7, height: h * 0.09)
                        .position(x: w * 0.22, y: h * 0.18)
                    Capsule().fill(Color(hex: "#FFF4E6").opacity(light.isNight ? 0.05 : 0.4))
                        .frame(width: w * 0.55, height: h * 0.07)
                        .position(x: w * 0.86, y: h * 0.3)
                }
                .blur(radius: 10)

                if light.isNight {
                    TwinklingStars(points: [
                        CGPoint(x: 0.1, y: 0.12), CGPoint(x: 0.24, y: 0.3), CGPoint(x: 0.42, y: 0.1),
                        CGPoint(x: 0.58, y: 0.24), CGPoint(x: 0.9, y: 0.14), CGPoint(x: 0.16, y: 0.46)
                    ])
                } else {
                    // Rays
                    SunRays(count: 12)
                        .fill(Color(hex: "#FFF3DA").opacity(0.35))
                        .frame(width: w * 2.4, height: w * 2.4)
                        .rotationEffect(.degrees(turning ? 360 : 0))
                        .position(sunPoint)
                        .blur(radius: 2)
                }

                // Sun bloom + sun (or moon)
                Circle().fill(light.sun)
                    .frame(width: w * (light.isNight ? 0.4 : 0.72), height: w * (light.isNight ? 0.4 : 0.72))
                    .blur(radius: 30)
                    .opacity(light.isNight ? (glowing ? 0.22 : 0.14) : (glowing ? 0.75 : 0.55))
                    .position(sunPoint)
                if light.isNight {
                    CrescentMoon().fill(light.sun)
                        .frame(width: min(h * 0.13, 40), height: min(h * 0.13, 40))
                        .position(sunPoint)
                } else {
                    Circle().fill(light.sun)
                        .frame(width: w * 0.2, height: w * 0.2)
                        .blur(radius: 1)
                        .position(sunPoint)
                }

                // Far hill, cross, mother, near hills
                PaintedHill(crest: hillTop, seed: 1).fill(light.hills[0])
                if showCross {
                    CrossShape().fill(light.figure)
                        .frame(width: 22, height: 46)
                        .position(x: w * crossX, y: h * (hillTop - 0.02) - 22)
                }
                if showMother {
                    MotherShape().fill(light.figure)
                        .frame(width: 44, height: 64)
                        .position(x: w * motherX, y: h * hillTop - 30)
                }
                PaintedHill(crest: min(hillTop + 0.13, 0.96), seed: 2).fill(light.hills[1])
                PaintedHill(crest: min(hillTop + 0.25, 0.99), seed: 3).fill(light.hills[2])

                if light.isNight && fadeTo == nil {
                    // A lit window in the valley
                    RoundedRectangle(cornerRadius: 2).fill(Color(hex: "#FFD9A0"))
                        .frame(width: 16, height: 12)
                        .shadow(color: Color(hex: "#FFD9A0").opacity(0.8), radius: 12)
                        .position(x: w * 0.22, y: h * min(hillTop + 0.18, 0.95))
                }

                PaperGrain().opacity(light.isNight ? 0.5 : 1)

                if let fadeTo {
                    LinearGradient(stops: [.init(color: fadeTo.opacity(0), location: fadeStart),
                                           .init(color: fadeTo, location: 1)],
                                   startPoint: .top, endPoint: .bottom)
                }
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
}

// MARK: - Shapes

/// A hill with a hand-drawn, slightly uneven edge.
struct PaintedHill: Shape {
    var crest: CGFloat
    var seed: Int

    func path(in rect: CGRect) -> Path {
        var p = Path()
        let w = rect.width, h = rect.height
        let base = rect.minY + h * crest
        let s = Double(seed)
        p.move(to: CGPoint(x: rect.minX - 10, y: base))
        let steps = 48
        for i in 0...steps {
            let t = Double(i) / Double(steps)
            let x = rect.minX + CGFloat(t) * w
            // Big swell + small painterly wobble
            let swell = sin(t * .pi * 1.4 + s) * 0.045 + sin(t * .pi * 3.1 + s * 2) * 0.012
            let wobble = sin(t * 57 + s * 7) * 0.0035 + sin(t * 131 + s * 3) * 0.002
            p.addLine(to: CGPoint(x: x, y: base - h * CGFloat(swell + wobble)))
        }
        p.addLine(to: CGPoint(x: rect.maxX + 10, y: rect.maxY + 10))
        p.addLine(to: CGPoint(x: rect.minX - 10, y: rect.maxY + 10))
        p.closeSubpath()
        return p
    }
}

/// Faceless mother seen from behind, holding a little one on her shoulder.
struct MotherShape: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width, h = rect.height
        var p = Path()
        let headR = w * 0.18
        let headC = CGPoint(x: rect.minX + w * 0.42, y: rect.minY + headR + h * 0.06)
        p.addEllipse(in: CGRect(x: headC.x - headR, y: headC.y - headR, width: headR * 2, height: headR * 2))
        // Hair bun
        let bunR = headR * 0.55
        p.addEllipse(in: CGRect(x: headC.x - headR * 0.4 - bunR, y: headC.y - headR * 1.25 - bunR * 0.4, width: bunR * 2, height: bunR * 2))
        // Body
        p.move(to: CGPoint(x: rect.minX + w * 0.12, y: rect.maxY))
        p.addCurve(to: CGPoint(x: headC.x, y: headC.y + headR * 1.1),
                   control1: CGPoint(x: rect.minX + w * 0.08, y: rect.minY + h * 0.6),
                   control2: CGPoint(x: rect.minX + w * 0.16, y: headC.y + headR * 1.2))
        p.addCurve(to: CGPoint(x: rect.minX + w * 0.8, y: rect.maxY),
                   control1: CGPoint(x: rect.minX + w * 0.72, y: headC.y + headR * 1.2),
                   control2: CGPoint(x: rect.minX + w * 0.82, y: rect.minY + h * 0.6))
        p.closeSubpath()
        // Little one
        let babyR = headR * 0.82
        p.addEllipse(in: CGRect(x: rect.minX + w * 0.72 - babyR, y: headC.y + headR * 0.9 - babyR, width: babyR * 2, height: babyR * 2))
        return p
    }
}

/// Thin wedges fanning out from the center.
struct SunRays: Shape {
    var count: Int
    func path(in rect: CGRect) -> Path {
        var p = Path()
        let c = CGPoint(x: rect.midX, y: rect.midY)
        let r = min(rect.width, rect.height) / 2
        for i in 0..<count {
            let a = Double(i) / Double(count) * 2 * .pi
            let spread = 0.07
            p.move(to: c)
            p.addLine(to: CGPoint(x: c.x + r * CGFloat(cos(a)), y: c.y + r * CGFloat(sin(a))))
            p.addLine(to: CGPoint(x: c.x + r * CGFloat(cos(a + spread)), y: c.y + r * CGFloat(sin(a + spread))))
            p.closeSubpath()
        }
        return p
    }
}

/// A light speckle, like watercolor paper. Drawn once and cached.
struct PaperGrain: View {
    var body: some View {
        Canvas { ctx, size in
            var rng = SeededRandom(seed: 42)
            let count = Int(size.width * size.height / 90)
            for _ in 0..<count {
                let x = CGFloat(rng.next()) * size.width
                let y = CGFloat(rng.next()) * size.height
                let a = 0.03 + rng.next() * 0.06
                ctx.fill(Path(CGRect(x: x, y: y, width: 1, height: 1)),
                         with: .color(Color(red: 0.35, green: 0.25, blue: 0.18).opacity(a)))
            }
        }
        .drawingGroup()
        .allowsHitTesting(false)
    }
}

struct SeededRandom {
    private var state: UInt64
    init(seed: UInt64) { state = seed == 0 ? 0x9E3779B97F4A7C15 : seed }
    mutating func next() -> Double {
        state ^= state << 13
        state ^= state >> 7
        state ^= state << 17
        return Double(state % 10_000) / 10_000
    }
}

// MARK: - Glass

extension View {
    /// Frosted glass, in the iOS 26 spirit. Works on every iOS 17+ device.
    func bfmGlass<S: InsettableShape>(_ shape: S, dark: Bool = false) -> some View {
        self
            .background(dark ? AnyShapeStyle(.ultraThinMaterial) : AnyShapeStyle(.ultraThinMaterial), in: shape)
            .background(shape.fill(dark ? Color(hex: "#3A2C26").opacity(0.45) : Color.mlPaper.opacity(0.35)))
            .overlay(shape.strokeBorder(dark ? Color(hex: "#FFECDC").opacity(0.14) : Color.white.opacity(0.75), lineWidth: 1))
            .shadow(color: Color.black.opacity(dark ? 0.3 : 0.1), radius: 14, y: 8)
    }
}

#Preview {
    VStack(spacing: 0) {
        PaintedScene(light: .dawn, fadeTo: .mlCream).frame(height: 300)
        PaintedScene(light: .night).frame(height: 300)
    }
}
