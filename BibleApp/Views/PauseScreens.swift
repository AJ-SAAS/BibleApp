//
//  PauseScreens.swift
//  Bible for Moms
//
//  The three "breathe" moments between questions:
//  Grace (after obstacles), Streak (after the goal), What it brings.
//

import SwiftUI

// MARK: - Small dawn arch used on pause screens

struct SmallDawnArch: View {
    var width: CGFloat = 150
    var height: CGFloat = 190
    @State private var glow = false

    var body: some View {
        ZStack(alignment: .bottom) {
            LinearGradient(colors: [Color(hex: "#F1D5CB"), Color(hex: "#F7E1CE"), Color(hex: "#FBEBD2")],
                           startPoint: .top, endPoint: .bottom)
            RaysLayer(size: width * 1.7, centerFromBottom: height * 0.28, strength: 0.36)
            Circle()
                .fill(RadialGradient(colors: [Color(hex: "#FFEBC4"), Color(hex: "#FFEBC4").opacity(0)],
                                     center: .center, startRadius: 0, endRadius: 30))
                .frame(width: 60, height: 60)
                .breathing(glow)
                .offset(y: -height * 0.28 + 30)
            Circle()
                .fill(Color(hex: "#FFE7B8"))
                .frame(width: 30, height: 30)
                .offset(y: -height * 0.28 + 15)
            Hills(height: height * 0.42)
        }
        .frame(width: width, height: height)
        .clipShape(ArchShape(bottomRadius: 18))
        .shadow(color: Color.mlClay.opacity(0.16), radius: 20, y: 18)
        .onAppear { glow = true }
        .accessibilityHidden(true)
    }
}

// MARK: - Grace, not guilt
//
// A little paper "to-do list for God" appears. Each item is struck through,
// one by one, then the whole card softly blurs away into petals, and a dawn
// arch with a cross rises in its place. Tap anywhere to skip ahead.

struct GracePauseView: View {
    let onContinue: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var cardIn = false
    @State private var struck = 0          // how many items are crossed out
    @State private var dissolve = false    // card blurs and floats away
    @State private var dawn = false        // arch + cross appear
    @State private var shown = false       // text rises
    @State private var petalsStart: Date? = nil
    @State private var finished = false

    private let items = ["Read 3 chapters", "Pray for an hour", "Never miss a day"]
    private let visualTop: CGFloat = 60
    private let archHeight: CGFloat = 190

    var body: some View {
        ZStack {
            FloatingMotes(count: 5)

            VStack(spacing: 0) {
                ZStack {
                    SmallDawnArch(width: 150, height: archHeight)
                        .overlay(alignment: .bottom) {
                            CrossShape()
                                .fill(Color(hex: "#6F5A4E"))
                                .frame(width: 16, height: 34)
                                .offset(y: -archHeight * 0.3)
                        }
                        .scaleEffect(dawn ? 1 : 0.92)
                        .opacity(dawn ? 1 : 0)

                }
                .frame(height: archHeight)
                .padding(.top, visualTop)

                AccentHeading(text: "That's why every devotion takes ", accent: "just 5 minutes.")
                    .padding(.top, 34)
                    .rise(shown, delay: 0.0)

                Text("And missing a day is okay.\nThis is grace, not a to-do list.")
                    .font(.system(size: 16))
                    .foregroundColor(.mlInkSoft)
                    .multilineTextAlignment(.center)
                    .lineSpacing(4)
                    .padding(.top, 14)
                    .rise(shown, delay: 0.4)

                VerseCard(text: "Draw nigh to God, and he will draw nigh to you.", reference: "JAMES 4:8 · KJV")
                    .padding(.top, 30)
                    .rise(shown, delay: 0.9)

                Spacer()
                PrimaryButton("Continue", action: onContinue)
                    .opacity(shown ? 1 : 0)
                    .animation(.easeOut(duration: 0.6).delay(1.2), value: shown)
                    .allowsHitTesting(shown)
                    .padding(.bottom, 12)
            }
            .padding(.horizontal, 28)

            // The to-do list: big, right in the middle of the screen
            if !finished {
                todoCard
                    .opacity(dissolve ? 0 : (cardIn ? 1 : 0))
                    .blur(radius: dissolve ? 16 : 0)
                    .scaleEffect(dissolve ? 1.1 : (cardIn ? 1 : 0.94))
                    .offset(y: dissolve ? -40 : (cardIn ? 0 : 14))
            }

            if let start = petalsStart {
                GeometryReader { geo in
                    PetalShower(start: start, count: 26, originFromTop: geo.size.height / 2)
                }
                .allowsHitTesting(false)
                .ignoresSafeArea()
            }
        }
        .contentShape(Rectangle())
        .onTapGesture { if !shown { skipToEnd() } }
        .task { await play() }
    }

    private var todoCard: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("My to-do list for God")
                .font(.mlSerif(26)).italic()
                .foregroundColor(.mlInk)
                .padding(.bottom, 4)
            ForEach(Array(items.enumerated()), id: \.offset) { i, item in
                HStack(spacing: 14) {
                    RoundedRectangle(cornerRadius: 6)
                        .stroke(Color(hex: "#C9B8A8"), lineWidth: 1.8)
                        .frame(width: 24, height: 24)
                    Text(item)
                        .font(.system(size: 21))
                        .foregroundColor(i < struck ? Color.mlInkSoft.opacity(0.6) : .mlInk)
                        .overlay(alignment: .leading) {
                            // Hand-drawn strike line that draws left to right
                            GeometryReader { geo in
                                Capsule()
                                    .fill(Color.mlClay.opacity(0.85))
                                    .frame(width: i < struck ? geo.size.width + 8 : 0, height: 2.6)
                                    .offset(x: -4, y: geo.size.height / 2)
                                    .rotationEffect(.degrees(-1.5))
                            }
                        }
                }
            }
        }
        .padding(.horizontal, 30)
        .padding(.vertical, 30)
        .frame(width: 320, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 24)
                .fill(Color.mlPaper)
                .shadow(color: Color.mlClay.opacity(0.16), radius: 24, y: 14)
        )
        .rotationEffect(.degrees(-2))
        .accessibilityHidden(true)
    }

    @MainActor
    private func play() async {
        if reduceMotion { skipToEnd(); return }
        withAnimation(.easeOut(duration: 0.6)) { cardIn = true }
        try? await Task.sleep(nanoseconds: 1_100_000_000)
        for n in 1...items.count {
            guard !shown else { return }
            withAnimation(.easeInOut(duration: 0.45)) { struck = n }
            Haptics.tick()
            try? await Task.sleep(nanoseconds: 650_000_000)
        }
        guard !shown else { return }
        try? await Task.sleep(nanoseconds: 300_000_000)
        guard !shown else { return }
        petalsStart = Date()
        withAnimation(.easeIn(duration: 0.9)) { dissolve = true }
        withAnimation(.easeOut(duration: 1.2).delay(0.5)) { dawn = true }
        Haptics.success()
        try? await Task.sleep(nanoseconds: 1_300_000_000)
        guard !shown else { return }
        finished = true
        shown = true
    }

    private func skipToEnd() {
        withAnimation(.easeOut(duration: 0.4)) {
            cardIn = true
            struck = items.count
            dissolve = true
            dawn = true
            finished = true
        }
        shown = true
    }
}

struct VerseCard: View {
    let text: String
    let reference: String

    var body: some View {
        VStack(spacing: 8) {
            Text("\u{201C}\(text)\u{201D}")
                .font(.mlSerif(20))
                .italic()
                .foregroundColor(.mlInk)
                .multilineTextAlignment(.center)
                .lineSpacing(3)
            Text(reference)
                .font(.system(size: 11.5, weight: .semibold))
                .tracking(1.6)
                .foregroundColor(.mlInkSoft)
        }
        .frame(maxWidth: .infinity)
        .padding(20)
        .background(RoundedRectangle(cornerRadius: 22).fill(Color.mlPaper.opacity(0.8)))
        .overlay(RoundedRectangle(cornerRadius: 22).stroke(Color.white.opacity(0.95), lineWidth: 1))
    }
}

// MARK: - Streak with grace days

struct StreakPauseView: View {
    let goalDays: Int
    let onContinue: () -> Void
    @State private var shown = false
    @State private var dayOne = false
    @State private var lineDrawn = false
    @State private var graceGlow = false

    private var weekLabels: [String] {
        let f = DateFormatter()
        f.dateFormat = "EEEEEE"   // "We"
        return (0..<7).map { f.string(from: Calendar.current.date(byAdding: .day, value: $0, to: Date()) ?? Date()) }
    }

    var body: some View {
        VStack(spacing: 0) {
            Text("\(goalDays)")
                .font(.mlSerif(110, weight: .light))
                .foregroundColor(.mlClay)
                .padding(.top, 80)
                .rise(shown, delay: 0.2)

            Path { p in
                p.move(to: CGPoint(x: 4, y: 18))
                p.addCurve(to: CGPoint(x: 110, y: 16), control1: CGPoint(x: 50, y: 6), control2: CGPoint(x: 80, y: 8))
                p.addCurve(to: CGPoint(x: 196, y: 8), control1: CGPoint(x: 140, y: 24), control2: CGPoint(x: 170, y: 12))
            }
            .trim(from: 0, to: lineDrawn ? 1 : 0)
            .stroke(Color.mlSage, style: StrokeStyle(lineWidth: 1.6, lineCap: .round))
            .frame(width: 200, height: 24)
            .animation(.easeOut(duration: 1.6).delay(0.5), value: lineDrawn)

            AccentHeading(text: "days with God,\n", accent: "one at a time", size: 30)
                .padding(.top, 16)
                .rise(shown, delay: 0.6)

            VStack(spacing: 8) {
                HStack {
                    ForEach(Array(weekLabels.enumerated()), id: \.offset) { _, label in
                        Text(label)
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundColor(.mlInkSoft)
                            .frame(maxWidth: .infinity)
                    }
                }
                HStack {
                    ForEach(0..<7, id: \.self) { i in
                        dayCircle(i).frame(maxWidth: .infinity)
                    }
                }
                Text("Today is day one.")
                    .font(.system(size: 13.5))
                    .foregroundColor(.mlInkSoft)
                    .padding(.top, 6)
            }
            .padding(.vertical, 18)
            .padding(.horizontal, 12)
            .background(RoundedRectangle(cornerRadius: 24).fill(Color.mlPaper.opacity(0.85)))
            .shadow(color: .black.opacity(0.05), radius: 12, y: 8)
            .padding(.top, 32)
            .rise(shown, delay: 0.9)

            HStack(alignment: .top, spacing: 12) {
                Image(systemName: "leaf")
                    .foregroundColor(.mlSageDeep)
                    .padding(.top, 2)
                (Text("Miss a day? Your streak waits for you. ").fontWeight(.semibold)
                 + Text("We call it a grace day, because real life happens."))
                    .font(.system(size: 14.5))
                    .foregroundColor(Color(hex: "#3E4A3B"))
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(16)
            .background(RoundedRectangle(cornerRadius: 22).fill(Color.mlSageTint.opacity(0.75)))
            .padding(.top, 16)
            .rise(shown, delay: 1.8)

            Spacer()
            PrimaryButton("I can do that", action: onContinue)
                .padding(.bottom, 12)
        }
        .padding(.horizontal, 24)
        .onAppear {
            shown = true
            lineDrawn = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                withAnimation(.spring(response: 0.45, dampingFraction: 0.55)) { dayOne = true }
                Haptics.tick()
                graceGlow = true
            }
        }
    }

    @ViewBuilder
    private func dayCircle(_ i: Int) -> some View {
        if i == 0 {
            Circle().fill(Color.mlClay)
                .frame(width: 36, height: 36)
                .overlay(Image(systemName: "checkmark").font(.system(size: 13, weight: .heavy)).foregroundColor(.mlPaper))
                .scaleEffect(dayOne ? 1 : 0.4)
                .opacity(dayOne ? 1 : 0)
        } else if i == 3 {
            Circle().fill(Color(hex: "#EEF2E9"))
                .frame(width: 36, height: 36)
                .overlay(Circle().strokeBorder(Color.mlSage, style: StrokeStyle(lineWidth: 1.5, dash: [3, 3])))
                .overlay(Image(systemName: "leaf").font(.system(size: 13)).foregroundColor(.mlSageDeep))
                .breathing(graceGlow, duration: 3)
        } else {
            Circle().fill(Color(hex: "#EFE5D8")).frame(width: 36, height: 36)
        }
    }
}

// MARK: - What 5 minutes can bring

struct BringPauseView: View {
    let onContinue: () -> Void
    @State private var shown = false
    @State private var glow = false

    private let rows: [(String, String, Color, Color)] = [
        ("water.waves", "Peace in a busy day", .mlClayTint, .mlClay),
        ("leaf", "Strength for the hard moments", .mlSageTint, .mlSageDeep),
        ("heart", "A heart that feels seen", .mlGoldTint, Color(hex: "#8C6A2E")),
        ("text.bubble", "Words to pray when you have none", Color(hex: "#E4E4F0"), Color(hex: "#5B5A80"))
    ]

    var body: some View {
        ZStack {
            FloatingMotes(count: 4)
            VStack(spacing: 0) {
                ArchShape(bottomRadius: 4)
                    .stroke(Color.mlClay, lineWidth: 1.6)
                    .frame(width: 34, height: 42)
                    .overlay(Image(systemName: "plus").font(.system(size: 14, weight: .light)).foregroundColor(.mlClay).offset(y: 3))
                    .breathing(glow)
                    .padding(.top, 70)

                AccentHeading(text: "What 5 quiet minutes with God ", accent: "can bring")
                    .padding(.top, 22)
                    .rise(shown, delay: 0.2)

                VStack(spacing: 12) {
                    ForEach(Array(rows.enumerated()), id: \.offset) { i, row in
                        HStack(spacing: 16) {
                            Image(systemName: row.0)
                                .font(.system(size: 17))
                                .foregroundColor(row.3)
                                .frame(width: 44, height: 44)
                                .background(Circle().fill(row.2))
                            Text(row.1)
                                .font(.system(size: 16))
                                .foregroundColor(.mlInk)
                            Spacer()
                        }
                        .padding(.horizontal, 18)
                        .padding(.vertical, 14)
                        .background(RoundedRectangle(cornerRadius: 22).fill(Color.mlPaper.opacity(0.8)))
                        .overlay(RoundedRectangle(cornerRadius: 22).stroke(Color.white.opacity(0.95), lineWidth: 1))
                        .rise(shown, delay: 0.5 + Double(i) * 0.25)
                    }
                }
                .padding(.top, 30)

                VStack(spacing: 4) {
                    Text("\u{201C}Be still, and know that I am God.\u{201D}")
                        .font(.mlSerif(17)).italic()
                    Text("PSALM 46:10 · KJV")
                        .font(.system(size: 11.5, weight: .semibold)).tracking(1.6)
                }
                .foregroundColor(.mlInkSoft)
                .padding(.top, 24)
                .rise(shown, delay: 1.6)

                Spacer()
                PrimaryButton("Continue", action: onContinue)
                    .padding(.bottom, 12)
            }
            .padding(.horizontal, 24)
        }
        .onAppear { shown = true; glow = true }
    }
}
