//
//  QuestionScreen.swift
//  Bible for Moms
//
//  One template for every onboarding question:
//  centered heading, big one-tap answers (or wrapping chips),
//  thin progress bar with Back and Skip.
//

import SwiftUI

struct OBOption: Hashable {
    let label: String
    var sub: String? = nil
    var trail: String? = nil
}

struct OBQuestion {
    enum Style { case list, chips }

    let key: String
    /// Builds the heading from her name: (plain part, italic clay part)
    let title: (String) -> (String, String)
    let sub: String
    var style: Style = .list
    var multi: Bool = false
    let options: [OBOption]
}

struct QuestionScreen: View {
    let question: OBQuestion
    let progress: Double
    @ObservedObject var answers: OnboardingAnswers
    var note: String? = nil
    let onBack: () -> Void
    let onNext: () -> Void

    @State private var advancing = false

    private var title: (String, String) { question.title(answers.trimmedName) }
    private var hasSelection: Bool {
        question.multi ? !answers.values(question.key).isEmpty : answers.value(question.key) != nil
    }

    var body: some View {
        VStack(spacing: 0) {
            OnboardingTopBar(progress: progress, onBack: onBack, onSkip: onNext)
                .padding(.horizontal, 24)

            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {
                    AccentHeading(text: title.0, accent: title.1)
                        .padding(.top, 22)
                        .padding(.horizontal, 6)

                    Text(question.sub)
                        .font(.system(size: 15))
                        .foregroundColor(.mlInkSoft)
                        .multilineTextAlignment(.center)
                        .lineSpacing(3)
                        .padding(.top, 10)
                        .padding(.horizontal, 12)

                    Group {
                        switch question.style {
                        case .list: listOptions
                        case .chips: chipOptions
                        }
                    }
                    .padding(.top, 26)

                    if let note {
                        noteCard(note)
                            .padding(.top, 22)
                            .transition(.opacity.combined(with: .move(edge: .bottom)))
                    }
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 24)
                .animation(.easeInOut(duration: 0.3), value: note)
            }

            footer
                .padding(.horizontal, 24)
                .padding(.bottom, 12)
        }
    }

    // MARK: List

    private var listOptions: some View {
        VStack(spacing: 10) {
            ForEach(question.options, id: \.self) { option in
                let selected = answers.isSelected(question.key, option.label, multi: question.multi)
                Button { tap(option) } label: {
                    HStack(spacing: 12) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(option.label)
                                .font(.system(size: 16, weight: selected ? .semibold : .regular))
                                .foregroundColor(.mlInk)
                            if let sub = option.sub {
                                Text(sub)
                                    .font(.system(size: 13))
                                    .foregroundColor(.mlInkSoft)
                            }
                        }
                        Spacer(minLength: 8)
                        if let trail = option.trail {
                            Text(trail)
                                .font(.system(size: 13, weight: selected ? .semibold : .regular))
                                .foregroundColor(selected ? .mlClay : .mlInkSoft)
                        }
                        indicator(selected)
                    }
                    .padding(.leading, 22)
                    .padding(.trailing, 16)
                    .padding(.vertical, 11)
                    .frame(minHeight: 60)
                    .background(
                        Capsule().fill(selected ? Color.mlPaper : Color.mlPaper.opacity(0.72))
                    )
                    .overlay(
                        Capsule().stroke(selected ? Color.mlClay : Color.white.opacity(0.95), lineWidth: selected ? 2 : 1)
                    )
                    .shadow(color: selected ? Color.mlClay.opacity(0.14) : .black.opacity(0.04), radius: selected ? 10 : 5, y: selected ? 8 : 3)
                    .contentShape(Capsule())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(selected ? .isSelected : [])
            }
        }
    }

    @ViewBuilder
    private func indicator(_ selected: Bool) -> some View {
        let radius: CGFloat = question.multi ? 8 : 12
        if selected {
            RoundedRectangle(cornerRadius: radius)
                .fill(Color.mlClay)
                .frame(width: 24, height: 24)
                .overlay(Image(systemName: "checkmark").font(.system(size: 11, weight: .heavy)).foregroundColor(.mlPaper))
        } else {
            RoundedRectangle(cornerRadius: radius)
                .stroke(Color.mlLine, lineWidth: 1.5)
                .frame(width: 24, height: 24)
        }
    }

    // MARK: Chips

    private var chipOptions: some View {
        FlowLayout(spacing: 10) {
            ForEach(question.options, id: \.self) { option in
                let selected = answers.isSelected(question.key, option.label, multi: question.multi)
                Button { tap(option) } label: {
                    HStack(spacing: 7) {
                        Image(systemName: selected ? "checkmark" : "plus")
                            .font(.system(size: 11, weight: .bold))
                            .foregroundColor(selected ? .mlClayDeep : Color(hex: "#8C7B70"))
                        Text(option.label)
                            .font(.system(size: 15, weight: selected ? .semibold : .regular))
                            .foregroundColor(selected ? .mlClayDeep : .mlInk)
                    }
                    .padding(.horizontal, 17)
                    .frame(height: 46)
                    .background(Capsule().fill(selected ? Color.mlClayTint : Color.mlPaper.opacity(0.78)))
                    .overlay(Capsule().stroke(selected ? Color.mlClay : Color.white.opacity(0.95), lineWidth: selected ? 1.5 : 1))
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(selected ? .isSelected : [])
            }
        }
    }

    private func noteCard(_ text: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: "leaf")
                .font(.system(size: 17))
                .foregroundColor(.mlSageDeep)
                .padding(.top, 2)
            Text(text)
                .font(.mlSerif(17))
                .foregroundColor(Color(hex: "#3E4A3B"))
                .lineSpacing(3)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 16)
        .background(RoundedRectangle(cornerRadius: 22).fill(Color.mlSageTint.opacity(0.75)))
        .overlay(RoundedRectangle(cornerRadius: 22).stroke(Color.white.opacity(0.85), lineWidth: 1))
    }

    // MARK: Footer

    @ViewBuilder
    private var footer: some View {
        if question.multi {
            PrimaryButton("Continue", enabled: hasSelection) { onNext() }
        } else {
            Text("Tap an answer to continue")
                .font(.system(size: 13))
                .foregroundColor(.mlInkSoft)
                .frame(height: 44)
        }
    }

    // MARK: Tap

    private func tap(_ option: OBOption) {
        Haptics.select()
        withAnimation(.spring(response: 0.25, dampingFraction: 0.75)) {
            if question.multi {
                answers.toggle(question.key, option.label)
            } else {
                answers.setSingle(question.key, option.label)
            }
        }
        // Single choice moves on by itself, like a quiz.
        guard !question.multi, !advancing else { return }
        advancing = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
            advancing = false
            onNext()
        }
    }
}

// MARK: - All the questions, in order

enum OBQuestions {

    static let season = OBQuestion(
        key: OBKey.season,
        title: { $0.isEmpty ? ("Which season are ", "you in?") : ("Which season are you in, ", "\($0)?") },
        sub: "We'll pick verses for right where you are.",
        options: [
            OBOption(label: "Hoping for a baby", sub: "Waiting and praying"),
            OBOption(label: "Expecting", sub: "A little one on the way"),
            OBOption(label: "New baby", sub: "The newborn blur"),
            OBOption(label: "Little ones", sub: "Toddlers and tiny hands"),
            OBOption(label: "Big kids and teens", sub: "School days to letting go"),
            OBOption(label: "Something else", sub: "We'll keep it general for now")
        ])

    static let support = OBQuestion(
        key: OBKey.support,
        title: { _ in ("Who's in your ", "corner?") },
        sub: "Pick any. We'll make sure you never feel alone here.",
        multi: true,
        options: [
            OBOption(label: "My husband or partner"),
            OBOption(label: "Family and friends"),
            OBOption(label: "My church family"),
            OBOption(label: "Mostly just me and God right now")
        ])

    static let days = OBQuestion(
        key: OBKey.days,
        title: { _ in ("What do your days ", "look like?") },
        sub: "We'll fit around your real life.",
        options: [
            OBOption(label: "Home with my kids"),
            OBOption(label: "Working outside the home"),
            OBOption(label: "Working from home"),
            OBOption(label: "Studying"),
            OBOption(label: "A bit of everything")
        ])

    static let heart = OBQuestion(
        key: OBKey.heart,
        title: { _ in ("How's your heart ", "lately?") },
        sub: "Pick any that fit. There's no wrong answer.",
        style: .chips, multi: true,
        options: ["Overwhelmed", "Running on empty", "Anxious", "Lonely", "Mom guilt",
                  "Far from God", "Worried for my kids", "Hopeful", "Grateful"].map { OBOption(label: $0) })

    static let connect = OBQuestion(
        key: OBKey.connect,
        title: { _ in ("How do you connect with ", "God now?") },
        sub: "Pick any. Every season looks different.",
        multi: true,
        options: [
            OBOption(label: "Prayer"),
            OBOption(label: "Worship music"),
            OBOption(label: "Reading the Bible"),
            OBOption(label: "Church and small group"),
            OBOption(label: "Honestly, not much lately")
        ])

    static let obstacles = OBQuestion(
        key: OBKey.obstacles,
        title: { _ in ("What gets in the way of time ", "with God?") },
        sub: "Pick any. We've all been there.",
        multi: true,
        options: [
            OBOption(label: "I'm too tired"),
            OBOption(label: "There's never a quiet moment"),
            OBOption(label: "I forget"),
            OBOption(label: "I don't know where to start"),
            OBOption(label: "I feel guilty when I miss a day")
        ])

    static let minutes = OBQuestion(
        key: OBKey.minutes,
        title: { _ in ("How much time can you ", "give?") },
        sub: "Even a few minutes can change your day.",
        options: [
            OBOption(label: "3 minutes", sub: "A verse and a short prayer"),
            OBOption(label: "5 minutes", sub: "Verse, reflection and prayer"),
            OBOption(label: "10 minutes", sub: "Add a longer Bible reading"),
            OBOption(label: "20 minutes", sub: "Go deeper with journaling")
        ])

    static let quietTime = OBQuestion(
        key: OBKey.quietTime,
        title: { _ in ("When is your quiet ", "moment?") },
        sub: "We'll send one gentle reminder then.",
        options: [
            OBOption(label: "Early morning", trail: "7:00 AM"),
            OBOption(label: "Nap time", trail: "1:00 PM"),
            OBOption(label: "After bedtime", trail: "8:30 PM"),
            OBOption(label: "Whenever I can", trail: "9:00 AM")
        ])

    static let goal = OBQuestion(
        key: OBKey.goal,
        title: { _ in ("Pick a goal to ", "start with") },
        sub: "Small steps count. You can change it later.",
        options: [
            OBOption(label: "3 days in a row", sub: "A gentle start"),
            OBOption(label: "7 days in a row", sub: "One week with God"),
            OBOption(label: "30 days in a row", sub: "A full journey")
        ])

    static let cares = OBQuestion(
        key: OBKey.cares,
        title: { _ in ("Do you believe God cares about the ", "small moments?") },
        sub: "The spilled milk. The 3am feeds. The quiet tears.",
        options: [
            OBOption(label: "Yes, I know He does"),
            OBOption(label: "I want to believe it"),
            OBOption(label: "I'm not sure right now")
        ])

    static let faithWalk = OBQuestion(
        key: OBKey.faithWalk,
        title: { _ in ("Where are you ", "with God?") },
        sub: "Every path is welcome here.",
        options: [
            OBOption(label: "New to faith"),
            OBOption(label: "Coming back after a while"),
            OBOption(label: "Walking with Him for years"),
            OBOption(label: "It's complicated right now")
        ])

    static let moreOf = OBQuestion(
        key: OBKey.moreOf,
        title: { _ in ("What would you like ", "more of?") },
        sub: "Pick what you want to grow. We'll fill your daily feed with it.",
        style: .chips, multi: true,
        options: ["Peace", "Patience", "Restful nights", "Joy", "Strength", "Hope", "Trust in God",
                  "Gratitude", "Confidence as a mom", "A stronger marriage", "Courage", "Gentleness",
                  "Raising kids in faith", "A closer walk with God"].map { OBOption(label: $0) })

    static let practice = OBQuestion(
        key: OBKey.practice,
        title: { _ in ("How do you like to spend ", "time with God?") },
        sub: "Pick any. You can mix it up.",
        multi: true,
        options: [
            OBOption(label: "Reading", sub: "The verse and devotion on screen"),
            OBOption(label: "Journaling", sub: "Write your thoughts and prayers"),
            OBOption(label: "Praying out loud", sub: "Guided words you can say"),
            OBOption(label: "Quiet reflection", sub: "Sit still with one verse")
        ])
}
