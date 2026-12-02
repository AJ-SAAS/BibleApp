//
//  MorningLightTheme.swift
//  Bible for Moms
//
//  Colors, type, backgrounds, shapes and small shared pieces
//  for the new onboarding + paywall ("Morning Light").
//  Each color has a day and a night version (see NightReading.swift).
//

import SwiftUI
import UIKit

// MARK: - Colors

extension Color {
    static let mlCream = Color.dn("#F7F1E8", "#1F1815")
    static let mlPaper = Color.dn("#FFFBF5", "#2B211C")
    static let mlInk = Color.dn("#2B2320", "#F1E4D6")
    static let mlInkSoft = Color.dn("#6B5B53", "#BFA898")
    static let mlClay = Color.dn("#A5543B", "#E8966F")
    static let mlClayDeep = Color.dn("#7E3F2B", "#F0B395")
    static let mlClayTint = Color.dn("#F6E1D6", "#3B2720")
    static let mlSage = Color.dn("#8FA38A", "#7F937A")
    static let mlSageDeep = Color.dn("#5E7359", "#A7BE9F")
    static let mlSageTint = Color.dn("#E3EAD9", "#29322A")
    static let mlGold = Color.dn("#E0A64E", "#E0A64E")
    static let mlGoldTint = Color.dn("#F2E3C8", "#3A2F1F")
    static let mlTrack = Color.dn("#E6DACB", "#3A2E28")
    static let mlLine = Color.dn("#CDBDAE", "#574840")
    static let mlMoon = Color.dn("#FFF1D6", "#FFF1D6")

    // Kept from the old paywall so any other screen that used them still builds.
    static let bfmCream     = Color(red: 1.00, green: 0.973, blue: 0.941)
    static let bfmBlush     = Color(red: 0.988, green: 0.894, blue: 0.894)
    static let bfmPeach     = Color(red: 0.984, green: 0.847, blue: 0.769)
    static let bfmRose      = Color(red: 0.910, green: 0.627, blue: 0.627)
    static let bfmRoseDeep  = Color(red: 0.851, green: 0.490, blue: 0.490)
    static let bfmBrown     = Color(red: 0.420, green: 0.310, blue: 0.310)
    static let bfmBrownSoft = Color(red: 0.549, green: 0.447, blue: 0.408)
    static let bfmGold      = Color(red: 0.878, green: 0.706, blue: 0.471)
}

// MARK: - Type

extension Font {
    /// Apple's "New York" serif. Free, built in, no font files needed.
    static func mlSerif(_ size: CGFloat, weight: Font.Weight = .regular) -> Font {
        .system(size: size, weight: weight, design: .serif)
    }
}

// MARK: - Backgrounds

struct MorningBackground: View {
    var body: some View {
        ZStack {
            Color.mlCream
            RadialGradient(colors: [Color(hex: "#FBE3D3"), Color(hex: "#FBE3D3").opacity(0)],
                           center: UnitPoint(x: 0.85, y: -0.05), startRadius: 0, endRadius: 440)
            RadialGradient(colors: [Color.mlSageTint, Color.mlSageTint.opacity(0)],
                           center: UnitPoint(x: -0.1, y: 1.05), startRadius: 0, endRadius: 400)
        }
        .ignoresSafeArea()
    }
}

struct DuskBackground: View {
    var body: some View {
        LinearGradient(colors: [Color(hex: "#1F1815"), Color(hex: "#3A2A24"),
                                Color(hex: "#7A5444"), Color(hex: "#C98A6E")],
                       startPoint: .top, endPoint: .bottom)
            .ignoresSafeArea()
    }
}

// MARK: - Headings

/// "Which season are you in, " + italic clay "Sarah?"
struct AccentHeading: View {
    let text: String
    let accent: String
    var size: CGFloat = 31
    var color: Color = .mlInk
    var accentColor: Color = .mlClay
    var alignment: TextAlignment = .center

    var body: some View {
        (Text(text).foregroundColor(color) + Text(accent).italic().foregroundColor(accentColor))
            .font(.mlSerif(size))
            .multilineTextAlignment(alignment)
            .lineSpacing(3)
            .fixedSize(horizontal: false, vertical: true)
    }
}

// MARK: - Buttons

struct PrimaryButton: View {
    let title: String
    var enabled: Bool = true
    var light: Bool = false
    let action: () -> Void

    init(_ title: String, enabled: Bool = true, light: Bool = false, action: @escaping () -> Void) {
        self.title = title
        self.enabled = enabled
        self.light = light
        self.action = action
    }

    var body: some View {
        Button {
            Haptics.tap()
            action()
        } label: {
            Text(title)
                .font(.system(size: 17, weight: .semibold))
                .foregroundColor(light ? .mlInk : .mlPaper)
                .frame(maxWidth: .infinity)
                .frame(height: 56)
                .background(Capsule().fill(enabled ? (light ? Color.dn("#FFF6EC", "#3A2C26") : .mlClay) : .mlLine))
                .shadow(color: (light ? Color.black : Color.mlClay).opacity(enabled ? 0.25 : 0), radius: 12, y: 8)
        }
        .buttonStyle(.plain)
        .disabled(!enabled)
    }
}

struct TextLinkButton: View {
    let title: String
    var color: Color = .mlInkSoft
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 15, weight: .medium))
                .foregroundColor(color)
                .frame(maxWidth: .infinity)
                .frame(height: 44)
        }
        .buttonStyle(.plain)
    }
}

struct GlassCircleButton: View {
    let systemName: String
    let label: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: systemName)
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(.mlInkSoft)
                .frame(width: 44, height: 44)
                .background(.ultraThinMaterial, in: Circle())
                .overlay(Circle().stroke(Color.white.opacity(0.85), lineWidth: 1))
                .shadow(color: .black.opacity(0.06), radius: 8, y: 4)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
    }
}

// MARK: - Top bar with progress

struct OnboardingTopBar: View {
    let progress: Double
    let onBack: () -> Void
    var onSkip: (() -> Void)? = nil

    var body: some View {
        HStack(spacing: 10) {
            Button(action: onBack) {
                Image(systemName: "chevron.left")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundColor(.mlInk)
                    .frame(width: 44, height: 44)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Back")
            .padding(.leading, -12)

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(Color.mlTrack)
                    Capsule().fill(Color.mlClay)
                        .frame(width: max(4, geo.size.width * progress))
                }
            }
            .frame(height: 4)
            .animation(.easeInOut(duration: 0.4), value: progress)

            if let onSkip {
                Button("Skip", action: onSkip)
                    .font(.system(size: 15))
                    .foregroundColor(.mlInkSoft)
                    .frame(height: 44)
                    .padding(.leading, 6)
            } else {
                Color.clear.frame(width: 34, height: 44)
            }
        }
    }
}

// MARK: - Shapes

/// Church-window arch: round top, softly rounded bottom corners.
struct ArchShape: Shape {
    var bottomRadius: CGFloat = 26

    func path(in rect: CGRect) -> Path {
        let top = rect.width / 2
        return UnevenRoundedRectangle(
            cornerRadii: RectangleCornerRadii(topLeading: top, bottomLeading: bottomRadius,
                                              bottomTrailing: bottomRadius, topTrailing: top),
            style: .circular
        ).path(in: rect)
    }
}

struct HillShape: Shape {
    var crest: CGFloat      // 0 = top of the frame, 1 = bottom
    var wobble: CGFloat = 0.12

    func path(in rect: CGRect) -> Path {
        var p = Path()
        let w = rect.width, h = rect.height
        let y = rect.minY + h * crest
        p.move(to: CGPoint(x: rect.minX, y: y))
        p.addCurve(to: CGPoint(x: rect.minX + w * 0.54, y: y + h * wobble * 0.15),
                   control1: CGPoint(x: rect.minX + w * 0.2, y: y - h * wobble),
                   control2: CGPoint(x: rect.minX + w * 0.38, y: y - h * wobble * 0.4))
        p.addCurve(to: CGPoint(x: rect.maxX, y: y - h * wobble * 0.7),
                   control1: CGPoint(x: rect.minX + w * 0.72, y: y + h * wobble * 0.8),
                   control2: CGPoint(x: rect.minX + w * 0.86, y: y - h * wobble * 0.2))
        p.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        p.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        p.closeSubpath()
        return p
    }
}

struct Hills: View {
    var colors: [Color] = [Color(hex: "#CCD5C0"), Color(hex: "#ADBBA3"), Color(hex: "#8FA38A")]
    var height: CGFloat = 150

    var body: some View {
        ZStack {
            HillShape(crest: 0.34).fill(colors[0])
            HillShape(crest: 0.56, wobble: 0.1).fill(colors[1])
            HillShape(crest: 0.8, wobble: 0.06).fill(colors[2])
        }
        .frame(height: height)
    }
}

/// Simple Latin cross, drawn to fill its frame.
struct CrossShape: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width, h = rect.height
        let bar = w * 0.23
        var p = Path()
        p.addRoundedRect(in: CGRect(x: rect.midX - bar / 2, y: rect.minY, width: bar, height: h), cornerSize: CGSize(width: bar * 0.3, height: bar * 0.3))
        p.addRoundedRect(in: CGRect(x: rect.minX, y: rect.minY + h * 0.23, width: w, height: bar), cornerSize: CGSize(width: bar * 0.3, height: bar * 0.3))
        return p
    }
}

struct CrescentMoon: Shape {
    func path(in rect: CGRect) -> Path {
        let full = Path(ellipseIn: rect)
        let cut = Path(ellipseIn: rect.offsetBy(dx: rect.width * 0.32, dy: -rect.height * 0.18))
        return full.subtracting(cut)
    }
}

struct BirdsShape: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        func bird(_ x: CGFloat, _ y: CGFloat, _ s: CGFloat) {
            p.move(to: CGPoint(x: x, y: y))
            p.addQuadCurve(to: CGPoint(x: x + 5 * s, y: y), control: CGPoint(x: x + 2.5 * s, y: y - 5 * s))
            p.addQuadCurve(to: CGPoint(x: x + 10 * s, y: y), control: CGPoint(x: x + 7.5 * s, y: y - 5 * s))
        }
        bird(rect.minX + 2, rect.minY + 8, 2)
        bird(rect.minX + 40, rect.minY + 20, 1.6)
        return p
    }
}

// MARK: - Motion pieces (all respect Reduce Motion)

/// Slowly turning rays of light.
struct LightRays: View {
    var color: Color = Color(hex: "#FFECC8")
    var count: Int = 18
    var strength: Double = 0.35
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var spin = false

    var body: some View {
        GeometryReader { geo in
            let size = max(geo.size.width, geo.size.height)
            ZStack {
                ForEach(0..<count, id: \.self) { i in
                    Capsule()
                        .fill(color.opacity(strength))
                        .frame(width: size * 0.04, height: size * 0.5)
                        .offset(y: -size * 0.25)
                        .rotationEffect(.degrees(Double(i) / Double(count) * 360))
                }
            }
            .frame(width: size, height: size)
            .mask(RadialGradient(colors: [.black, .clear], center: .center, startRadius: 0, endRadius: size * 0.46))
            .drawingGroup()   // draw once as a single image, much lighter on older phones
            .rotationEffect(.degrees(spin ? 360 : 0))
            .position(x: geo.size.width / 2, y: geo.size.height / 2)
            .onAppear {
                guard !reduceMotion else { return }
                withAnimation(.linear(duration: 60).repeatForever(autoreverses: false)) { spin = true }
            }
        }
        .allowsHitTesting(false)
    }
}

/// Rays centered on a point measured up from the bottom of the parent.
/// Uses an overlay so the (bigger) rays never change the parent's size.
struct RaysLayer: View {
    var size: CGFloat
    var centerFromBottom: CGFloat
    var count: Int = 16
    var strength: Double = 0.34

    var body: some View {
        Color.clear
            .overlay(alignment: .bottom) {
                LightRays(count: count, strength: strength)
                    .frame(width: size, height: size)
                    .offset(y: size / 2 - centerFromBottom)
            }
            .allowsHitTesting(false)
    }
}

/// Little specks of light drifting up.
struct FloatingMotes: View {
    var count: Int = 6
    var color: Color = Color(hex: "#E8C9A0")
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        if !reduceMotion {
            TimelineView(.animation(minimumInterval: 1.0 / 30.0)) { timeline in
                let t = timeline.date.timeIntervalSinceReferenceDate
                Canvas { ctx, size in
                    for i in 0..<count {
                        let seed = Double(i) * 1.37 + 0.4
                        let duration = 6.0 + Double(i % 3)
                        let progress = (t + seed * 2.1).truncatingRemainder(dividingBy: duration) / duration
                        let baseX = size.width * CGFloat((sin(seed * 12.9) + 1) / 2 * 0.8 + 0.1)
                        let x = baseX + CGFloat(sin(t * 0.6 + seed)) * 8
                        let y = size.height * CGFloat(0.45 + (seed.truncatingRemainder(dividingBy: 0.35))) - CGFloat(progress) * 170
                        let alpha = progress < 0.2 ? progress / 0.2 : (1 - progress)
                        ctx.opacity = alpha * 0.9
                        ctx.fill(Path(ellipseIn: CGRect(x: x, y: y, width: 4, height: 4)), with: .color(color))
                    }
                }
            }
            .allowsHitTesting(false)
        }
    }
}

/// Twinkling stars for night scenes.
struct TwinklingStars: View {
    var points: [CGPoint]      // in 0...1 of the frame
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 20.0, paused: reduceMotion)) { timeline in
            let t = timeline.date.timeIntervalSinceReferenceDate
            Canvas { ctx, size in
                for (i, p) in points.enumerated() {
                    let alpha = reduceMotion ? 0.8 : 0.25 + 0.75 * (sin(t * (1.6 + Double(i % 4) * 0.4) + Double(i)) + 1) / 2
                    let r: CGFloat = i % 3 == 0 ? 3 : 2
                    ctx.opacity = alpha
                    ctx.fill(Path(ellipseIn: CGRect(x: p.x * size.width, y: p.y * size.height, width: r, height: r)),
                             with: .color(.mlMoon))
                }
            }
        }
        .allowsHitTesting(false)
    }
}

extension View {
    /// Fade + rise in, used for staged entrances.
    func rise(_ on: Bool, delay: Double = 0) -> some View {
        self.opacity(on ? 1 : 0)
            .offset(y: on ? 0 : 14)
            .animation(.easeOut(duration: 0.8).delay(delay), value: on)
    }

    /// Soft breathing glow.
    func breathing(_ on: Bool, duration: Double = 4) -> some View {
        self.scaleEffect(on ? 1.06 : 0.94)
            .opacity(on ? 1 : 0.7)
            .animation(on ? .easeInOut(duration: duration / 2).repeatForever(autoreverses: true) : .default, value: on)
    }
}

// MARK: - Haptics

enum Haptics {
    static func tap() { UIImpactFeedbackGenerator(style: .soft).impactOccurred() }
    static func tick() { UIImpactFeedbackGenerator(style: .light).impactOccurred(intensity: 0.6) }
    static func select() { UISelectionFeedbackGenerator().selectionChanged() }
    static func success() { UINotificationFeedbackGenerator().notificationOccurred(.success) }
}

// MARK: - Flow layout (chips that wrap and center)

struct FlowLayout: Layout {
    var spacing: CGFloat = 10

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let maxWidth = proposal.width ?? .infinity
        var x: CGFloat = 0, y: CGFloat = 0, rowHeight: CGFloat = 0, width: CGFloat = 0
        for sub in subviews {
            let size = sub.sizeThatFits(.unspecified)
            if x > 0 && x + size.width > maxWidth {
                y += rowHeight + spacing
                x = 0
                rowHeight = 0
            }
            x += size.width + spacing
            rowHeight = max(rowHeight, size.height)
            width = max(width, x - spacing)
        }
        return CGSize(width: min(width, maxWidth), height: y + rowHeight)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var rows: [[(LayoutSubview, CGSize)]] = [[]]
        var x: CGFloat = 0
        for sub in subviews {
            let size = sub.sizeThatFits(.unspecified)
            if x > 0 && x + size.width > bounds.width {
                rows.append([])
                x = 0
            }
            rows[rows.count - 1].append((sub, size))
            x += size.width + spacing
        }
        var y = bounds.minY
        for row in rows where !row.isEmpty {
            let rowWidth = row.reduce(0) { $0 + $1.1.width } + spacing * CGFloat(row.count - 1)
            let rowHeight = row.map { $0.1.height }.max() ?? 0
            var cx = bounds.minX + (bounds.width - rowWidth) / 2
            for (sub, size) in row {
                sub.place(at: CGPoint(x: cx, y: y), proposal: ProposedViewSize(size))
                cx += size.width + spacing
            }
            y += rowHeight + spacing
        }
    }
}
