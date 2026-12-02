//
//  JourneyDayReaderView.swift
//  Bible for Moms
//
//  One journey day: verse, reflect, pray, one small thing, an optional line
//  to write. Finishing it plays the Day complete moment.
//

import SwiftUI

struct JourneyDayReaderView: View {
    let day: JourneyDay
    let totalDays: Int
    let journeyTitle: String

    @Environment(\.dismiss) private var dismiss
    @StateObject private var store = JourneyStore.shared
    @StateObject private var saved = SavedPromisesStore.shared
    @State private var journal: String = ""
    @State private var actionTicked = false
    @State private var finished = false
    @State private var shown = false
    @FocusState private var writing: Bool

    private var journalKey: String { "journal_\(day.journeyID)_\(day.dayNumber)" }
    private var promise: MomPromise {
        MomPromise(situation: day.title, reflection: day.reflection, verse: day.verse,
                   reference: day.scriptureReference, category: journeyTitle)
    }
    private var isSaved: Bool { saved.isSaved(situation: promise.situation, verse: promise.verse) }

    var body: some View {
        ZStack {
            if finished {
                if let milestone = PathMilestone.kind(day: day.dayNumber, total: totalDays) {
                    MilestoneView(kind: milestone, day: day, total: totalDays, journeyTitle: journeyTitle) { dismiss() }
                        .transition(.opacity)
                } else {
                    DayCompleteView(day: day, totalDays: totalDays, journeyTitle: journeyTitle) { dismiss() }
                        .transition(.opacity)
                }
            } else {
                reader.transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.5), value: finished)
        .nightReading()
        .onAppear {
            journal = UserDefaults.standard.string(forKey: journalKey) ?? ""
            actionTicked = store.actionDoneToday
            shown = true
        }
    }

    private var reader: some View {
        ZStack(alignment: .bottom) {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {
                    ZStack(alignment: .bottom) {
                        PaintedScene(light: .now, motherX: 0.3, crossX: 0.64, hillTop: 0.7, sunY: 0.5, fadeTo: .mlCream, fadeStart: 0.45)
                            .frame(height: 230)
                    }

                    VStack(spacing: 8) {
                        Text("\(journeyTitle.uppercased()) · DAY \(day.dayNumber) OF \(totalDays)")
                            .font(.system(size: 11.5, weight: .bold))
                            .tracking(1.6)
                            .foregroundColor(.mlClay)
                            .multilineTextAlignment(.center)
                        Text(day.title)
                            .font(.mlSerif(34))
                            .foregroundColor(.mlInk)
                            .multilineTextAlignment(.center)
                            .fixedSize(horizontal: false, vertical: true)
                        Text("Take a breath. This moment is for you and God.")
                            .font(.system(size: 14.5))
                            .foregroundColor(.mlInkSoft)
                    }
                    .padding(.horizontal, 28)
                    .padding(.top, -26)
                    .rise(shown, delay: 0.1)

                    verseCard
                        .padding(.horizontal, 22)
                        .padding(.top, 26)
                        .rise(shown, delay: 0.25)

                    VStack(alignment: .leading, spacing: 10) {
                        sectionLabel("REFLECT", color: .mlClay)
                        Text(day.reflection)
                            .font(.system(size: 17.5))
                            .foregroundColor(Color.dn("#3A302B", "#EADCCD"))
                            .lineSpacing(7)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 26)
                    .padding(.top, 30)

                    prayCard
                        .padding(.horizontal, 22)
                        .padding(.top, 26)

                    actionCard
                        .padding(.horizontal, 22)
                        .padding(.top, 12)

                    journalCard
                        .padding(.horizontal, 22)
                        .padding(.top, 12)
                        .padding(.bottom, 130)
                }
            }
            .scrollDismissesKeyboard(.interactively)
            .background(Color.mlCream.ignoresSafeArea())
            .ignoresSafeArea(edges: .top)

            // Top buttons
            VStack {
                HStack {
                    glassButton("xmark", label: "Close") { dismiss() }
                    Spacer()
                    glassButton(isSaved ? "heart.fill" : "heart", label: isSaved ? "Saved" : "Save verse") {
                        Haptics.tap()
                        saved.toggle(promise)
                    }
                }
                .padding(.horizontal, 18)
                .padding(.top, 8)
                Spacer()
            }

            // Finish
            VStack(spacing: 0) {
                LinearGradient(colors: [Color.mlCream.opacity(0), .mlCream], startPoint: .top, endPoint: .bottom)
                    .frame(height: 30)
                PrimaryButton("I spent time with God today") {
                    writing = false
                    Haptics.success()
                    store.completeDay(day)
                    finished = true
                }
                .padding(.horizontal, 22)
                .padding(.bottom, 10)
                .background(Color.mlCream)
            }
        }
    }

    // MARK: Pieces

    private var verseCard: some View {
        VStack(spacing: 12) {
            Text("“\(day.verse)”")
                .font(.mlSerif(21).italic())
                .foregroundColor(.mlInk)
                .multilineTextAlignment(.center)
                .lineSpacing(6)
                .fixedSize(horizontal: false, vertical: true)
            Text("\(day.scriptureReference.uppercased()) · KJV")
                .font(.system(size: 11.5, weight: .bold))
                .tracking(1.6)
                .foregroundColor(.mlInkSoft)
        }
        .padding(.vertical, 24)
        .padding(.horizontal, 22)
        .frame(maxWidth: .infinity)
        .background(RoundedRectangle(cornerRadius: 26, style: .continuous).fill(Color.mlPaper))
        .shadow(color: Color(hex: "#6B3C28").opacity(0.1), radius: 20, y: 12)
    }

    private var prayCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                Image(systemName: "hands.sparkles").font(.system(size: 14))
                sectionLabel("PRAY", color: Color.dn("#8A4430", "#E9A184"))
            }
            .foregroundColor(Color.dn("#8A4430", "#E9A184"))
            Text(day.prayer)
                .font(.mlSerif(19).italic())
                .foregroundColor(Color.dn("#3A2A24", "#F2DCCF"))
                .lineSpacing(5)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 24, style: .continuous).fill(Color.mlClayTint))
    }

    private var actionCard: some View {
        Button {
            Haptics.tick()
            withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) { actionTicked.toggle() }
            if actionTicked { store.markActionDone() }
        } label: {
            HStack(alignment: .top, spacing: 14) {
                ZStack {
                    RoundedRectangle(cornerRadius: 8).strokeBorder(Color.mlSageDeep, lineWidth: 2)
                    if actionTicked {
                        RoundedRectangle(cornerRadius: 8).fill(Color.mlSageDeep)
                        Image(systemName: "checkmark").font(.system(size: 13, weight: .heavy)).foregroundColor(.mlPaper)
                            .transition(.scale.combined(with: .opacity))
                    }
                }
                .frame(width: 28, height: 28)
                VStack(alignment: .leading, spacing: 6) {
                    sectionLabel("ONE SMALL THING", color: Color.dn("#4B5E47", "#A7BE9F"))
                    Text(day.action)
                        .font(.system(size: 16))
                        .foregroundColor(Color.dn("#2F3A2D", "#D5E0CF"))
                        .lineSpacing(3)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 0)
            }
            .padding(20)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(RoundedRectangle(cornerRadius: 24, style: .continuous).fill(Color.dn("#E7EDE0", "#263024")))
        }
        .buttonStyle(.plain)
    }

    private var journalCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                Image(systemName: "pencil.line").font(.system(size: 13))
                sectionLabel("IF YOU HAVE A MINUTE MORE", color: .mlInkSoft)
            }
            .foregroundColor(.mlInkSoft)
            Text(day.journalPrompt)
                .font(.system(size: 15.5))
                .foregroundColor(Color.dn("#3A302B", "#EADCCD"))
                .lineSpacing(3)
                .fixedSize(horizontal: false, vertical: true)
            TextField("Write a line, just for you…", text: $journal, axis: .vertical)
                .font(.system(size: 15))
                .lineLimit(2...8)
                .focused($writing)
                .padding(14)
                .background(RoundedRectangle(cornerRadius: 14).fill(Color.mlPaper))
                .overlay(RoundedRectangle(cornerRadius: 14).strokeBorder(Color.dn("#E8DCCD", "#4A3C34")))
                .onChange(of: journal) { _, newValue in
                    UserDefaults.standard.set(newValue, forKey: journalKey)
                }
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 24, style: .continuous).fill(Color.mlPaper.opacity(0.6)))
        .overlay(RoundedRectangle(cornerRadius: 24, style: .continuous).strokeBorder(Color.dn("#EFE4D6", "#3E312A")))
    }

    private func sectionLabel(_ t: String, color: Color) -> some View {
        Text(t).font(.system(size: 11.5, weight: .bold)).tracking(1.6).foregroundColor(color)
    }

    private func glassButton(_ icon: String, label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(icon.hasPrefix("heart") ? .mlClay : .mlInk)
                .frame(width: 46, height: 46)
                .autoGlass(Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
    }
}
