//
//  RightNowView.swift
//  Bible for Moms
//
//  "How are you, right now?" Opened from the heart button on the tab bar.
//  Pick a feeling, breathe with the light, read one verse, pray one prayer.
//

import SwiftUI

struct Feeling: Identifiable, Hashable {
    let id: String
    let icon: String
    let verse: String
    let reference: String
    let prayer: String
    let breathe: String

    static let all: [Feeling] = [
        Feeling(id: "Anxious", icon: "wind",
                verse: "What time I am afraid, I will trust in thee.",
                reference: "Psalm 56:3",
                prayer: "Lord, my mind is racing. I give You every what-if. Hold what I can't hold, and let my heart slow down in You. Amen.",
                breathe: "Breathe in: I am afraid. Breathe out: I will trust in thee."),
        Feeling(id: "Exhausted", icon: "battery.25",
                verse: "He giveth power to the faint; and to them that have no might he increaseth strength.",
                reference: "Isaiah 40:29",
                prayer: "God, I'm running on empty. Be my strength for the next hour, and the next one after that. I don't have to do it all today. Amen.",
                breathe: "Breathe in: I am tired. Breathe out: You give me strength."),
        Feeling(id: "Overwhelmed", icon: "water.waves",
                verse: "From the end of the earth will I cry unto thee, when my heart is overwhelmed: lead me to the rock that is higher than I.",
                reference: "Psalm 61:2",
                prayer: "Lord, it's all too much. Lift me up to the rock that is higher than me. Show me just the one next thing. Amen.",
                breathe: "Breathe in: It's too much. Breathe out: Lead me to the rock."),
        Feeling(id: "Can't sleep", icon: "moon.zzz",
                verse: "I will both lay me down in peace, and sleep: for thou, LORD, only makest me dwell in safety.",
                reference: "Psalm 4:8",
                prayer: "Father, You never sleep, so I can. I lay down this day and my family in Your hands. Keep us safe tonight. Amen.",
                breathe: "Breathe in: I lay me down. Breathe out: You keep me safe."),
        Feeling(id: "Lonely", icon: "person",
                verse: "And the LORD, he it is that doth go before thee; he will be with thee, he will not fail thee, neither forsake thee: fear not, neither be dismayed.",
                reference: "Deuteronomy 31:8",
                prayer: "Jesus, some days feel so alone. Thank You that You are right here, in this room, with me. Send me a friend, and be my friend today. Amen.",
                breathe: "Breathe in: I feel alone. Breathe out: You are with me."),
        Feeling(id: "Guilty", icon: "cloud.drizzle",
                verse: "There is therefore now no condemnation to them which are in Christ Jesus, who walk not after the flesh, but after the Spirit.",
                reference: "Romans 8:1",
                prayer: "Lord, I got it wrong today. Thank You that You don't hold it over me. Help me make it right, and help me forgive myself too. Amen.",
                breathe: "Breathe in: I fell short. Breathe out: No condemnation."),
        Feeling(id: "Angry", icon: "flame",
                verse: "A soft answer turneth away wrath: but grievous words stir up anger.",
                reference: "Proverbs 15:1",
                prayer: "God, I'm about to snap. Give me a pause before my words. Soften my voice and my heart, and help me love well right now. Amen.",
                breathe: "Breathe in: I'm upset. Breathe out: Give me a soft answer."),
        Feeling(id: "Grateful", icon: "sun.max",
                verse: "O give thanks unto the LORD, for he is good: for his mercy endureth for ever.",
                reference: "Psalm 107:1",
                prayer: "Thank You, Lord. For this moment, these little people, and Your goodness that never runs out. Help me notice it all day. Amen.",
                breathe: "Breathe in: You are good. Breathe out: Thank You.")
    ]
}

struct RightNowView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL
    @StateObject private var saved = SavedPromisesStore.shared
    @State private var chosen: Feeling?
    @State private var breathing = false
    @State private var shown = false

    private let dark = DayLight.now.isNight

    // Palette (day: cream and clay; night: warm brown and candle)
    private var page: Color { dark ? Color(hex: "#1F1815") : .mlCream }
    private var card: Color { dark ? Color(hex: "#2B211C") : .mlPaper }
    private var ink: Color { dark ? Color(hex: "#F6EADF") : .mlInk }
    private var soft: Color { dark ? Color(hex: "#BFA898") : .mlInkSoft }
    private var faint: Color { dark ? Color(hex: "#8E7A6D") : Color(hex: "#9A8A7F") }
    private var accent: Color { dark ? Color(hex: "#F0A882") : .mlClay }
    private var button: Color { dark ? Color(hex: "#E08A64") : .mlClay }
    private var line: Color { dark ? Color.white.opacity(0.08) : Color(hex: "#EFE4D6") }

    var body: some View {
        ZStack {
            page.ignoresSafeArea()
            if let chosen {
                feelingView(chosen)
                    .transition(.asymmetric(insertion: .move(edge: .trailing).combined(with: .opacity), removal: .opacity))
            } else {
                chooser
                    .transition(.opacity)
            }
        }
        .animation(.spring(response: 0.45, dampingFraction: 0.85), value: chosen)
        .onAppear { shown = true }
    }

    // MARK: - Choose a feeling

    private var chooser: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 0) {
                HStack {
                    Spacer()
                    closeButton
                }
                .padding(.top, 14)

                Text("RIGHT NOW")
                    .font(.system(size: 12, weight: .bold))
                    .tracking(1.8)
                    .foregroundColor(accent)
                    .padding(.top, 6)
                Text("How are you, right now?")
                    .font(.mlSerif(34))
                    .foregroundColor(ink)
                    .padding(.top, 6)
                    .rise(shown, delay: 0.05)
                Text("Be honest. God can handle it. Pick one and take two minutes.")
                    .font(.system(size: 16))
                    .foregroundColor(soft)
                    .lineSpacing(3)
                    .padding(.top, 8)
                    .rise(shown, delay: 0.1)

                LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 12) {
                    ForEach(Array(Feeling.all.enumerated()), id: \.element.id) { i, f in
                        Button {
                            Haptics.select()
                            breathing = false
                            chosen = f
                        } label: {
                            HStack(spacing: 12) {
                                Image(systemName: f.icon)
                                    .font(.system(size: 17, weight: .medium))
                                    .foregroundColor(accent)
                                    .frame(width: 38, height: 38)
                                    .background(Circle().fill(dark ? Color.white.opacity(0.06) : Color.mlClayTint))
                                Text(f.id)
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundColor(ink)
                                Spacer(minLength: 0)
                            }
                            .padding(.horizontal, 14)
                            .frame(height: 66)
                            .background(RoundedRectangle(cornerRadius: 20, style: .continuous).fill(card))
                            .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).strokeBorder(line))
                        }
                        .buttonStyle(.plain)
                        .rise(shown, delay: 0.15 + Double(i) * 0.04)
                    }
                }
                .padding(.top, 24)

                helpCard
                    .padding(.top, 28)
                    .padding(.bottom, 30)
            }
            .padding(.horizontal, 22)
        }
    }

    // MARK: - One feeling

    private func feelingView(_ f: Feeling) -> some View {
        let isSaved = saved.isSaved(situation: "Right now: \(f.id)", verse: f.verse)
        return ScrollView(showsIndicators: false) {
            VStack(spacing: 0) {
                HStack {
                    Button {
                        Haptics.tap()
                        chosen = nil
                    } label: {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(ink)
                            .frame(width: 44, height: 44)
                            .bfmGlass(Circle(), dark: dark)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Back")
                    Spacer()
                    closeButton
                }
                .padding(.top, 14)

                Text(f.id.uppercased())
                    .font(.system(size: 12, weight: .bold))
                    .tracking(1.8)
                    .foregroundColor(accent)
                    .padding(.top, 4)

                // Breathing light (a candle at night)
                ZStack {
                    Circle()
                        .fill(RadialGradient(colors: [(dark ? Color(hex: "#F6B872") : Color(hex: "#FFD9A8")).opacity(0.75), .clear],
                                             center: .center, startRadius: 2, endRadius: 110))
                        .frame(width: 220, height: 220)
                        .scaleEffect(breathing ? 1.12 : 0.78)
                    if dark {
                        CandleShape(flicker: breathing)
                            .frame(width: 44, height: 110)
                            .offset(y: 16)
                    } else {
                        Circle()
                            .fill(RadialGradient(colors: [Color(hex: "#FFF6E2"), Color(hex: "#F6C98E")], center: .center, startRadius: 2, endRadius: 40))
                            .frame(width: 72, height: 72)
                            .scaleEffect(breathing ? 1.1 : 0.9)
                            .shadow(color: Color(hex: "#F0B06A").opacity(0.5), radius: 24)
                    }
                }
                .frame(height: 220)
                .animation(.easeInOut(duration: 4).repeatForever(autoreverses: true), value: breathing)
                .accessibilityHidden(true)

                Text(f.breathe)
                    .font(.system(size: 15, weight: .medium))
                    .foregroundColor(soft)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 20)

                VStack(spacing: 12) {
                    Text("“\(f.verse)”")
                        .font(.mlSerif(22).italic())
                        .foregroundColor(ink)
                        .multilineTextAlignment(.center)
                        .lineSpacing(6)
                        .fixedSize(horizontal: false, vertical: true)
                    Text("\(f.reference.uppercased()) · KJV")
                        .font(.system(size: 11.5, weight: .bold))
                        .tracking(1.6)
                        .foregroundColor(soft)
                }
                .padding(.vertical, 24)
                .padding(.horizontal, 22)
                .frame(maxWidth: .infinity)
                .background(RoundedRectangle(cornerRadius: 26, style: .continuous).fill(card))
                .overlay(RoundedRectangle(cornerRadius: 26, style: .continuous).strokeBorder(line))
                .padding(.top, 22)

                VStack(alignment: .leading, spacing: 8) {
                    Text("PRAY THIS")
                        .font(.system(size: 11.5, weight: .bold))
                        .tracking(1.6)
                        .foregroundColor(accent)
                    Text(f.prayer)
                        .font(.mlSerif(19).italic())
                        .foregroundColor(ink)
                        .lineSpacing(5)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(20)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .fill(dark ? Color(hex: "#3A2A22") : Color.mlClayTint))
                .padding(.top, 12)

                HStack(spacing: 12) {
                    Button {
                        Haptics.tap()
                        saved.toggle(MomPromise(situation: "Right now: \(f.id)", reflection: f.prayer,
                                                verse: f.verse, reference: f.reference, category: "Right now"))
                    } label: {
                        HStack(spacing: 7) {
                            Image(systemName: isSaved ? "heart.fill" : "heart")
                            Text(isSaved ? "Saved" : "Save")
                        }
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(accent)
                        .frame(maxWidth: .infinity)
                        .frame(height: 54)
                        .background(Capsule().fill(dark ? Color.white.opacity(0.07) : Color.mlClayTint))
                    }
                    .buttonStyle(.plain)

                    Button {
                        Haptics.success()
                        dismiss()
                    } label: {
                        Text("Amen")
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundColor(dark ? Color(hex: "#1F1815") : .mlPaper)
                            .frame(maxWidth: .infinity)
                            .frame(height: 54)
                            .background(Capsule().fill(button))
                    }
                    .buttonStyle(.plain)
                }
                .padding(.top, 20)

                helpCard
                    .padding(.top, 26)
                    .padding(.bottom, 30)
            }
            .padding(.horizontal, 22)
        }
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) { breathing = true }
        }
    }

    // MARK: - Pieces

    private var closeButton: some View {
        Button {
            dismiss()
        } label: {
            Image(systemName: "xmark")
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(ink)
                .frame(width: 44, height: 44)
                .bfmGlass(Circle(), dark: dark)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Close")
    }

    /// Always visible. If she is not safe, a real person can help right now.
    private var helpCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("If today feels like more than you can carry, you don't have to carry it alone.")
                .font(.system(size: 14.5))
                .foregroundColor(soft)
                .lineSpacing(3)
                .fixedSize(horizontal: false, vertical: true)
            HStack(spacing: 10) {
                Button {
                    if let url = URL(string: "tel://988") { openURL(url) }
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "phone.fill")
                        Text("Get help now")
                    }
                    .font(.system(size: 14.5, weight: .semibold))
                    .foregroundColor(accent)
                    .padding(.horizontal, 16)
                    .frame(height: 42)
                    .background(Capsule().strokeBorder(accent.opacity(0.5), lineWidth: 1.5))
                }
                .buttonStyle(.plain)
                Text("Call or text 988 (US)")
                    .font(.system(size: 13))
                    .foregroundColor(faint)
            }
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 22, style: .continuous).strokeBorder(line))
    }
}

// MARK: - Candle (night)

struct CandleShape: View {
    var flicker: Bool

    var body: some View {
        VStack(spacing: 0) {
            // Flame
            Ellipse()
                .fill(LinearGradient(colors: [Color(hex: "#FFF3D6"), Color(hex: "#F6B872"), Color(hex: "#E08A64")],
                                     startPoint: .top, endPoint: .bottom))
                .frame(width: 16, height: 30)
                .scaleEffect(x: flicker ? 0.9 : 1.05, y: flicker ? 1.08 : 0.94, anchor: .bottom)
                .shadow(color: Color(hex: "#F6B872").opacity(0.9), radius: 12)
            Rectangle()
                .fill(Color(hex: "#3A2A22"))
                .frame(width: 2, height: 6)
            // Wax
            RoundedRectangle(cornerRadius: 6, style: .continuous)
                .fill(LinearGradient(colors: [Color(hex: "#F6EADF"), Color(hex: "#D9C3AE")], startPoint: .leading, endPoint: .trailing))
                .frame(width: 40, height: 62)
        }
    }
}
