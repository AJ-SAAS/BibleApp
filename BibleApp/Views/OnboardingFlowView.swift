//
//  OnboardingFlowView.swift
//  Bible for Moms
//
//  The whole first-launch flow, in order. One place decides what comes next.
//

import SwiftUI

struct OnboardingFlowView: View {
    var onFinish: () -> Void

    @EnvironmentObject private var purchaseViewModel: PurchaseViewModel
    @StateObject private var answers = OnboardingAnswers()
    @State private var index = 0
    @State private var goingBack = false
    @State private var showWelcomeHome = false

    enum Step: Hashable {
        case welcome, name
        case question(String)
        case grace, streak, bring
        case firstVerse, reminder, plan, path, gift, promise, paywall
    }

    private let questions: [String: OBQuestion] = [
        OBKey.season: OBQuestions.season,
        OBKey.support: OBQuestions.support,
        OBKey.days: OBQuestions.days,
        OBKey.heart: OBQuestions.heart,
        OBKey.connect: OBQuestions.connect,
        OBKey.obstacles: OBQuestions.obstacles,
        OBKey.minutes: OBQuestions.minutes,
        OBKey.quietTime: OBQuestions.quietTime,
        OBKey.goal: OBQuestions.goal,
        OBKey.cares: OBQuestions.cares,
        OBKey.faithWalk: OBQuestions.faithWalk,
        OBKey.moreOf: OBQuestions.moreOf,
        OBKey.practice: OBQuestions.practice
    ]

    private var steps: [Step] {
        var list: [Step] = [
            .welcome, .name,
            .question(OBKey.season), .question(OBKey.support), .question(OBKey.days),
            .question(OBKey.heart), .question(OBKey.connect), .question(OBKey.obstacles),
            .grace,
            .question(OBKey.minutes), .question(OBKey.quietTime), .question(OBKey.goal),
            .streak,
            .question(OBKey.cares), .question(OBKey.faithWalk),
            .bring,
            .question(OBKey.moreOf), .question(OBKey.practice),
            .firstVerse, .reminder, .plan, .path
        ]
        // Only show the gift + reminder-promise screens if she can actually get a free trial.
        if purchaseViewModel.hasAnyTrial {
            list += [.gift, .promise]
        }
        list.append(.paywall)
        return list
    }

    /// Screens that count toward the progress bar.
    private var questionSteps: [Step] {
        steps.filter {
            switch $0 {
            case .name, .question: return true
            default: return false
            }
        }
    }

    private func progress(for step: Step) -> Double {
        guard let i = questionSteps.firstIndex(of: step) else { return 0 }
        return Double(i + 1) / Double(questionSteps.count)
    }

    private var current: Step { steps[min(index, steps.count - 1)] }

    var body: some View {
        ZStack {
            MorningBackground()

            if showWelcomeHome {
                // After the paywall (subscribed or closed): a warm welcome, then Home.
                WelcomeHomeView(answers: answers, onFinish: onFinish)
                    .transition(.opacity)
            } else {
                screen(for: current)
                    .id(index)
                    .transition(.asymmetric(
                        insertion: .opacity.combined(with: .offset(x: goingBack ? -28 : 28)),
                        removal: .opacity
                    ))
            }
        }
        .environmentObject(answers)
    }

    // MARK: Navigation

    private func next() {
        withAnimation(.easeInOut(duration: 0.35)) {
            goingBack = false
            index = min(index + 1, steps.count - 1)
        }
    }

    private func back() {
        withAnimation(.easeInOut(duration: 0.35)) {
            goingBack = true
            index = max(index - 1, 0)
        }
    }

    // MARK: Screens

    @ViewBuilder
    private func screen(for step: Step) -> some View {
        switch step {
        case .welcome:
            WelcomeSunriseView(onBegin: next)

        case .name:
            NameStepView(answers: answers, progress: progress(for: step), onBack: back, onNext: next)

        case .question(let key):
            if let q = questions[key] {
                QuestionScreen(
                    question: q,
                    progress: progress(for: step),
                    answers: answers,
                    note: key == OBKey.heart ? answers.heartNote : nil,
                    onBack: back,
                    onNext: next
                )
                .padding(.top, 8)
            }

        case .grace:
            GracePauseView(onContinue: next)

        case .streak:
            StreakPauseView(goalDays: answers.goalDays, onContinue: next)

        case .bring:
            BringPauseView(onContinue: next)

        case .firstVerse:
            FirstVerseView(answers: answers, onContinue: next)

        case .reminder:
            ReminderPermissionView(answers: answers, onFinish: next)

        case .plan:
            PlanReadyView(answers: answers, onContinue: next)

        case .path:
            OnboardingPathView(answers: answers, onContinue: next)
        case .gift:
            GiftView(trialDays: purchaseViewModel.headlineTrialDays, onContinue: next)

        case .promise:
            TrialPromiseView(answers: answers, onContinue: next)

        case .paywall:
            PaywallView(onClose: {
                withAnimation(.easeInOut(duration: 0.5)) { showWelcomeHome = true }
            })
        }
    }
}
