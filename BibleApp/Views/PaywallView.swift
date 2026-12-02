//
//  PaywallView.swift
//  Bible for Moms
//
//  Simple and calm: a personal headline, four benefits, a rotating
//  "why you'll keep going" card, two plan rows, one button.
//  Real App Store prices and trial lengths, correct currency.
//
//  Works at the end of onboarding (pass onClose) and as a sheet (uses dismiss).
//

import SwiftUI
import RevenueCat

struct PaywallView: View {
    @EnvironmentObject private var viewModel: PurchaseViewModel
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL
    @StateObject private var answers = OnboardingAnswers()

    private let onCompletion: ((Bool) -> Void)?
    private let onClose: (() -> Void)?

    @State private var selectedID: String?

    init(onCompletion: ((Bool) -> Void)? = nil, onClose: (() -> Void)? = nil) {
        self.onCompletion = onCompletion
        self.onClose = onClose
    }

    // MARK: - Plans

    private var yearly: Package? { viewModel.annualPackage }
    private var weekly: Package? { viewModel.weeklyPackage }

    private var selected: Package? {
        let all = [yearly, weekly].compactMap { $0 }
        return all.first { $0.identifier == selectedID } ?? yearly ?? weekly
    }

    private var isYearly: Bool { selected?.packageType == .annual }
    private var trialDays: Int? { viewModel.trialDays(for: selected) }
    private var unit: String { isYearly ? "year" : "week" }
    private var price: String { selected?.storeProduct.localizedPriceString ?? "" }

    private var savingsPercent: Int? {
        guard let y = yearly?.storeProduct.price, let w = weekly?.storeProduct.price else { return nil }
        let year = NSDecimalNumber(decimal: y).doubleValue
        let weeks = NSDecimalNumber(decimal: w).doubleValue * 52
        guard weeks > 0, year < weeks else { return nil }
        return Int(((1 - year / weeks) * 100).rounded(.down))
    }

    // MARK: - Copy

    private var ctaTitle: String {
        if let days = trialDays { return "Start my \(days) free days" }
        return "Continue"
    }

    private var terms: String {
        guard selected != nil else { return " " }
        if let days = trialDays {
            return "\(days) days free, then \(price)/\(unit). We'll remind you before it ends."
        }
        return "\(price)/\(unit), renews automatically."
    }

    private var carousel: [KeepGoingItem] {
        [
            KeepGoingItem(icon: "heart", tint: .mlClay, fill: .mlClayTint,
                          title: "Made for Christian Women", sub: "Written for every season of life"),
            KeepGoingItem(icon: "clock", tint: .mlClay, fill: .mlClayTint,
                          title: "Just \(answers.minutesLabel.replacingOccurrences(of: "min", with: "minutes")) a day",
                          sub: "The time you said you have"),
            KeepGoingItem(icon: "bell", tint: Color(hex: "#8C6A2E"), fill: .mlGoldTint,
                          title: "A gentle nudge at \(answers.reminderTimeLabel)",
                          sub: answers.reminderIsEvening ? "Right when the house goes quiet" : "Right at your quiet moment"),
            KeepGoingItem(icon: "leaf", tint: .mlSageDeep, fill: .mlSageTint,
                          title: "Grace days built in", sub: "One missed day won't undo your streak")
        ]
    }

    // MARK: - Body

    var body: some View {
        ZStack(alignment: .top) {
            Color.mlCream.ignoresSafeArea()

            // A small painted sunrise with the cross behind the top of the page
            PaintedScene(light: .dawn, showMother: false, showCross: false, hillTop: 0.6, sunY: 0.42,
                         fadeTo: .mlCream, fadeStart: 0.3)
                .frame(height: 200)
                .frame(maxWidth: .infinity)
                .ignoresSafeArea(edges: .top)
                .accessibilityHidden(true)

            VStack(spacing: 0) {
                HStack {
                    Button { close() } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundColor(.mlInk)
                            .frame(width: 44, height: 44)
                            .bfmGlass(Circle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Close")
                    Spacer()
                    Button { Task { await viewModel.restorePurchases() } } label: {
                        Text("Restore")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.mlInk)
                            .padding(.horizontal, 16)
                            .frame(height: 44)
                            .bfmGlass(Capsule())
                    }
                    .buttonStyle(.plain)
                }

                // Fits on screen: the top content sits centered in the free space,
                // so there's no empty gap under the carousel. Small phones: it scrolls.
                ViewThatFits(in: .vertical) {
                    VStack(spacing: 0) {
                        Spacer(minLength: 0)
                        topContent
                        Spacer(minLength: 0)
                    }
                    ScrollView(showsIndicators: false) {
                        topContent
                    }
                }

                planRows
                    .padding(.top, 4)

                HStack(spacing: 6) {
                    Image(systemName: "checkmark")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(.mlSageDeep)
                    Text("No commitment, cancel anytime.")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(Color(hex: "#3E4A3B"))
                }
                .padding(.top, 14)

                PrimaryButton(viewModel.isLoading ? "One moment..." : ctaTitle,
                              enabled: selected != nil && !viewModel.isLoading) {
                    Task { await buy() }
                }
                .padding(.top, 12)

                Text(terms)
                    .font(.system(size: 12.5))
                    .foregroundColor(.mlInkSoft)
                    .multilineTextAlignment(.center)
                    .padding(.top, 10)

                HStack(spacing: 12) {
                    Button("Terms") { openURL(URL(string: "https://www.faithformoms.com/r/terms")!) }
                    Text("·")
                    Button("Privacy") { openURL(URL(string: "https://www.faithformoms.com/r/privacy")!) }
                }
                .font(.system(size: 12))
                .foregroundColor(.mlInkSoft)
                .padding(.top, 6)
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 8)
        }
        .onAppear {
            if viewModel.isPremium { close() }
            MetaTracking.paywallShown(from: onClose != nil ? "onboarding" : "in_app")
        }
        .onChange(of: viewModel.isPremium) { _, premium in
            if premium {
                onCompletion?(true)
                close()
            }
        }
        .alert("Something went wrong", isPresented: errorBinding) {
            Button("OK", role: .cancel) { viewModel.errorMessage = nil }
        } message: {
            Text(viewModel.errorMessage ?? "Please try again.")
        }
    }

    // MARK: - Pieces

    private var topContent: some View {
        VStack(spacing: 0) {
            // A small cross sits above the headline, never on top of the words
            CrossShape()
                .fill(Color.mlClay)
                .frame(width: 14, height: 30)
                .shadow(color: Color(hex: "#FFD9A0").opacity(0.9), radius: 10)
                .padding(.top, 28)
                .accessibilityHidden(true)

            headline
                .padding(.top, 14)

            VStack(alignment: .leading, spacing: 14) {
                ForEach(answers.paywallBenefits, id: \.self) { benefit in
                    HStack(spacing: 12) {
                        Circle().fill(Color.mlClay)
                            .frame(width: 24, height: 24)
                            .overlay(Image(systemName: "checkmark")
                                .font(.system(size: 11, weight: .heavy))
                                .foregroundColor(.mlPaper))
                        Text(benefit)
                            .font(.system(size: 17))
                            .foregroundColor(.mlInk)
                    }
                }
            }
            .padding(.top, 26)

            Text("WHY YOU'LL KEEP GOING")
                .font(.system(size: 11, weight: .bold))
                .tracking(1.6)
                .foregroundColor(.mlClay)
                .padding(.top, 30)

            KeepGoingCarousel(items: carousel)
                .padding(.top, 10)
        }
        .frame(maxWidth: .infinity)
    }

    private var headline: some View {
        let name = answers.trimmedName
        let lead = name.isEmpty ? "You're ready for " : "\(name), you're ready for "
        return (Text(lead) + Text("30 days of \(answers.focusWord)").italic().foregroundColor(.mlClay))
            .font(.mlSerif(30))
            .foregroundColor(.mlInk)
            .multilineTextAlignment(.center)
            .lineSpacing(2)
            .fixedSize(horizontal: false, vertical: true)
    }

    @ViewBuilder
    private var planRows: some View {
        if yearly == nil && weekly == nil {
            if viewModel.isLoading {
                ProgressView().tint(.mlClay).frame(height: 130)
            } else {
                Button("Couldn't load plans. Tap to retry.") { Task { await viewModel.loadOfferings() } }
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.mlClay)
                    .frame(height: 130)
            }
        } else {
            VStack(spacing: 10) {
                if let yearly {
                    planRow(yearly, badge: "BEST VALUE" + (savingsPercent.map { " · SAVE \($0)%" } ?? ""))
                }
                if let weekly {
                    planRow(weekly, badge: nil)
                }
            }
            .padding(.top, 10)   // room for the badge
        }
    }

    private func planRow(_ package: Package, badge: String?) -> some View {
        let on = package.identifier == selected?.identifier
        let annual = package.packageType == .annual
        let days = viewModel.trialDays(for: package)

        return Button {
            Haptics.select()
            withAnimation(.easeInOut(duration: 0.2)) { selectedID = package.identifier }
        } label: {
            HStack(spacing: 12) {
                ZStack {
                    if on {
                        Circle().fill(Color.mlClay)
                        Image(systemName: "checkmark").font(.system(size: 10, weight: .heavy)).foregroundColor(.mlPaper)
                    } else {
                        Circle().stroke(Color.mlLine, lineWidth: 1.5)
                    }
                }
                .frame(width: 22, height: 22)

                VStack(alignment: .leading, spacing: 3) {
                    HStack(spacing: 8) {
                        Text(annual ? "Yearly" : "Weekly")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(.mlInk)
                        if let days {
                            Text("\(days) DAYS FREE")
                                .font(.system(size: 10.5, weight: .bold))
                                .foregroundColor(Color(hex: "#3E4A3B"))
                                .padding(.horizontal, 7)
                                .padding(.vertical, 2)
                                .background(Capsule().fill(Color.mlSageTint))
                        }
                    }
                    Text(annual ? (package.storeProduct.localizedPricePerWeek.map { "Just \($0) a week" } ?? "Best value")
                                : "Flexible, week to week")
                        .font(.system(size: 13, weight: annual ? .semibold : .regular))
                        .foregroundColor(annual ? .mlClay : .mlInkSoft)   // per-week
                }

                Spacer(minLength: 8)

                (Text(package.storeProduct.localizedPriceString)
                    .font(.system(size: 22, weight: .bold, design: .rounded))
                    .monospacedDigit()
                 + Text(annual ? " /year" : " /week")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(.mlInkSoft))
                    .foregroundColor(.mlInk)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .padding(.horizontal, 16)
            .frame(height: 62)
            .background(RoundedRectangle(cornerRadius: 20).fill(on ? Color.mlPaper : Color.mlPaper.opacity(0.6)))
            .overlay(RoundedRectangle(cornerRadius: 20).stroke(on ? Color.mlClay : Color.white.opacity(0.95), lineWidth: on ? 2 : 1))
            .shadow(color: on ? Color.mlClay.opacity(0.14) : .clear, radius: 10, y: 8)
            .overlay(alignment: .topTrailing) {
                if let badge {
                    Text(badge)
                        .font(.system(size: 10.5, weight: .bold))
                        .tracking(0.4)
                        .foregroundColor(.mlPaper)
                        .padding(.horizontal, 9)
                        .padding(.vertical, 3)
                        .background(Capsule().fill(Color.mlClay))
                        .offset(x: -14, y: -10)
                }
            }
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(on ? .isSelected : [])
    }

    // MARK: - Actions

    private func buy() async {
        guard let package = selected else { return }
        let days = trialDays
        let ok = await viewModel.purchase(package)
        // Keep our promise: remind her before a free trial turns into a paid plan.
        if ok, let days, await Reminders.requestPermission() {
            let before = days >= 7 ? 2 : 1
            if let date = Calendar.current.date(byAdding: .day, value: days - before, to: Date()) {
                Reminders.scheduleTrialEnding(on: date, daysLeft: before)
            }
        }
    }

    private func close() {
        if let onClose { onClose() } else { dismiss() }
    }

    private var errorBinding: Binding<Bool> {
        Binding(get: { viewModel.errorMessage != nil },
                set: { if !$0 { viewModel.errorMessage = nil } })
    }
}

// MARK: - "Why you'll keep going" carousel

struct KeepGoingItem: Hashable {
    let icon: String
    let tint: Color
    let fill: Color
    let title: String
    let sub: String
}

/// Shows one message at a time. The old one fully fades out
/// before the next fades in, so text never overlaps. Swipe to move.
struct KeepGoingCarousel: View {
    let items: [KeepGoingItem]

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var index = 0
    @State private var visible = true
    @State private var direction: CGFloat = 1

    var body: some View {
        VStack(spacing: 10) {
            ZStack(alignment: .leading) {
                if items.indices.contains(index) {
                    let item = items[index]
                    HStack(spacing: 14) {
                        Image(systemName: item.icon)
                            .font(.system(size: 18))
                            .foregroundColor(item.tint)
                            .frame(width: 42, height: 42)
                            .background(Circle().fill(item.fill))
                        VStack(alignment: .leading, spacing: 2) {
                            Text(item.title)
                                .font(.system(size: 15.5, weight: .semibold))
                                .foregroundColor(.mlInk)
                            Text(item.sub)
                                .font(.system(size: 13.5))
                                .foregroundColor(.mlInkSoft)
                        }
                        Spacer(minLength: 0)
                    }
                    .padding(.horizontal, 18)
                    .opacity(visible ? 1 : 0)
                    .offset(x: visible ? 0 : -16 * direction)
                }
            }
            .frame(maxWidth: .infinity, minHeight: 76, maxHeight: 76)
            .background(RoundedRectangle(cornerRadius: 22).fill(Color.mlPaper.opacity(0.85)))
            .overlay(RoundedRectangle(cornerRadius: 22).stroke(Color.white.opacity(0.95), lineWidth: 1))
            .shadow(color: Color.mlClay.opacity(0.08), radius: 12, y: 8)
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 20).onEnded { value in
                    if value.translation.width < -30 { go(to: index + 1, direction: 1) }
                    if value.translation.width > 30 { go(to: index - 1, direction: -1) }
                }
            )
            .accessibilityElement(children: .combine)

            HStack(spacing: 7) {
                ForEach(items.indices, id: \.self) { i in
                    Circle()
                        .fill(i == index ? Color.mlClay : Color(hex: "#D9CCBE"))
                        .frame(width: 7, height: 7)
                }
            }
            .animation(.easeInOut(duration: 0.25), value: index)
        }
        .task {
            guard !reduceMotion else { return }
            while !Task.isCancelled {
                try? await Task.sleep(nanoseconds: 3_000_000_000)
                if Task.isCancelled { break }
                await MainActor.run { go(to: index + 1, direction: 1) }
            }
        }
    }

    private func go(to newIndex: Int, direction dir: CGFloat) {
        guard !items.isEmpty else { return }
        let target = (newIndex % items.count + items.count) % items.count
        direction = dir
        // 1. fade the current one out
        withAnimation(.easeIn(duration: 0.25)) { visible = false }
        // 2. swap while nothing is showing, then fade the new one in from the other side
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            var t = Transaction()
            t.disablesAnimations = true
            withTransaction(t) {
                index = target
                direction = -dir
            }
            withAnimation(.easeOut(duration: 0.3)) { visible = true }
        }
    }
}

#Preview {
    PaywallView()
        .environmentObject(PurchaseViewModel())
}
