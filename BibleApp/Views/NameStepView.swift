//
//  NameStepView.swift
//  Bible for Moms
//
//  Optional name or nickname. Stays on the phone.
//

import SwiftUI

struct NameStepView: View {
    @ObservedObject var answers: OnboardingAnswers
    let progress: Double
    let onBack: () -> Void
    let onNext: () -> Void

    @State private var name = ""
    @FocusState private var focused: Bool

    private var trimmed: String { name.trimmingCharacters(in: .whitespacesAndNewlines) }

    var body: some View {
        VStack(spacing: 0) {
            OnboardingTopBar(progress: progress, onBack: onBack, onSkip: skip)
                .padding(.top, 8)

            AccentHeading(text: "What should we ", accent: "call you?")
                .padding(.top, 22)

            Text("A name or nickname makes this feel like yours.")
                .font(.system(size: 15))
                .foregroundColor(.mlInkSoft)
                .multilineTextAlignment(.center)
                .padding(.top, 10)

            TextField("", text: $name, prompt: Text("Name or nickname").foregroundColor(.mlLine))
                .font(.mlSerif(28))
                .foregroundColor(.mlInk)
                .multilineTextAlignment(.center)
                .textContentType(.nickname)
                .textInputAutocapitalization(.words)
                .autocorrectionDisabled()
                .submitLabel(.continue)
                .focused($focused)
                .onSubmit(save)
                .frame(height: 64)
                .background(Capsule().fill(Color.mlPaper))
                .overlay(Capsule().stroke(Color.mlClay, lineWidth: 2))
                .padding(.top, 40)
                .accessibilityLabel("Name or nickname")

            HStack(spacing: 8) {
                Image(systemName: "lock")
                    .font(.system(size: 12))
                Text("Optional. It stays on your phone.")
                    .font(.system(size: 13))
            }
            .foregroundColor(.mlInkSoft)
            .padding(.top, 16)

            Spacer()

            PrimaryButton("Continue", action: save)
                .padding(.bottom, 12)
        }
        .padding(.horizontal, 24)
        .onAppear {
            name = answers.firstName
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { focused = true }
        }
    }

    private func save() {
        answers.firstName = trimmed
        focused = false
        onNext()
    }

    private func skip() {
        focused = false
        onNext()
    }
}
