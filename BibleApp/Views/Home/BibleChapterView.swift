import SwiftUI

// MARK: - BibleChapterView (the reader)

struct BibleChapterView: View {
    let book: BibleBook
    let chapter: Int

    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var highlightStore = HighlightStore.shared
    @ObservedObject private var notes = VerseNotes.shared
    @StateObject private var saved = SavedPromisesStore.shared
    @AppStorage("readerTextSize") private var textSize: Double = 20

    @State private var verses: [KJVVerseData] = []
    @State private var isLoading: Bool = true
    @State private var currentChapter: Int
    @State private var selectedVerse: Int? = nil
    @State private var noteTarget: NoteTarget? = nil
    @State private var toast: String? = nil

    private let paper = Color.dn("#FBF6EF", "#1E1714")
    private let ink = Color.dn("#2E2521", "#EBDDCD")
    private let faint = Color.dn("#8C7B70", "#9C8878")

    init(book: BibleBook, chapter: Int) {
        self.book = book
        self.chapter = chapter
        self._currentChapter = State(initialValue: chapter)
    }

    private func name(_ n: Int) -> String { book.name == "Psalms" ? "Psalm \(n)" : "\(book.name) \(n)" }
    private var readMinutes: Int {
        let words = verses.reduce(0) { $0 + $1.text.split(separator: " ").count }
        return max(1, Int((Double(words) / 200).rounded()))
    }

    var body: some View {
        ZStack(alignment: .bottom) {
            paper.ignoresSafeArea()

            ScrollViewReader { proxy in
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 0) {
                        Color.clear.frame(height: 0).id("top")
                        PaintedScene(light: .now, showMother: false, showCross: false, hillTop: 0.8, sunY: 0.55,
                                     fadeTo: paper, fadeStart: 0.2)
                            .frame(height: 190)

                        titleBlock
                            .padding(.horizontal, 30)
                            .padding(.top, -22)

                        if isLoading {
                            ProgressView()
                                .tint(.mlClay)
                                .frame(maxWidth: .infinity)
                                .padding(.top, 60)
                        } else if verses.isEmpty {
                            notFound
                        } else {
                            VStack(alignment: .leading, spacing: 4) {
                                ForEach(verses) { verse in
                                    verseRow(verse)
                                        .id(verse.verse)
                                }
                            }
                            .padding(.horizontal, 24)
                            .padding(.top, 22)

                            endMark
                                .padding(.horizontal, 30)
                                .padding(.top, 28)
                                .padding(.bottom, 130)
                        }
                    }
                }
                .onChange(of: currentChapter) { _, _ in
                    withAnimation { proxy.scrollTo("top", anchor: .top) }
                }
            }
            .ignoresSafeArea(edges: .top)

            // Top buttons
            VStack {
                HStack {
                    glassCircle(icon: "chevron.left", label: "Back") { dismiss() }
                    Spacer()
                    Button {
                        Haptics.select()
                        textSize = textSize >= 26 ? 17 : textSize + 3
                    } label: {
                        Text("Aa")
                            .font(.mlSerif(18))
                            .foregroundColor(.mlInk)
                            .frame(width: 46, height: 46)
                            .autoGlass(Circle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Text size")
                }
                .padding(.horizontal, 18)
                .padding(.top, 6)
                Spacer()
            }

            // Bottom: chapter bar, or verse actions when a verse is picked
            Group {
                if let v = selectedVerse, let verse = verses.first(where: { $0.verse == v }) {
                    actionBar(verse)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                } else if !isLoading {
                    chapterBar
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                }
            }
            .padding(.bottom, 8)

            if let toast {
                Text(toast)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.mlPaper)
                    .padding(.horizontal, 18)
                    .frame(height: 40)
                    .background(Capsule().fill(Color.mlInk.opacity(0.9)))
                    .padding(.bottom, 180)
                    .transition(.opacity)
            }
        }
        .animation(.spring(response: 0.35, dampingFraction: 0.85), value: selectedVerse)
        .animation(.easeInOut(duration: 0.2), value: toast)
        .toolbar(.hidden, for: .navigationBar)
        .onAppear {
            TabBarVisibility.shared.hidden = true
            loadVerses()
        }
        .onDisappear { TabBarVisibility.shared.hidden = false }
        .sheet(item: $noteTarget) { target in
            NoteSheet(title: "\(name(currentChapter)):\(target.verse)",
                      text: notes.note(book.name, currentChapter, target.verse) ?? "") { newText in
                notes.set(newText, book.name, currentChapter, target.verse)
            }
            .presentationDetents([.medium])
            .presentationCornerRadius(34)
            .nightReading()
        }
        .nightReading()
    }

    // MARK: Title

    private var titleBlock: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(name(currentChapter).uppercased())
                .font(.system(size: 12, weight: .bold))
                .tracking(2)
                .foregroundColor(.mlClay)
            Text(MomNotes.title(book: book.name, chapter: currentChapter)
                 ?? (book.name == "Psalms" ? "Psalm \(currentChapter)" : "Chapter \(currentChapter)"))
                .font(.mlSerif(32).italic())
                .foregroundColor(.mlInk)
            if !verses.isEmpty {
                Text("\(verses.count) verses · about \(readMinutes) min · KJV")
                    .font(.system(size: 13.5))
                    .foregroundColor(faint)
            }
        }
    }

    // MARK: Verse

    @ViewBuilder
    private func verseRow(_ verse: KJVVerseData) -> some View {
        let text = verse.text.trimmingCharacters(in: .whitespacesAndNewlines)
        let isSelected = selectedVerse == verse.verse
        let highlight = highlightStore.colour(for: book.name, chapter: currentChapter, verse: verse.verse)
        let myNote = notes.note(book.name, currentChapter, verse.verse)
        let momNote = MomNotes.note(book: book.name, chapter: currentChapter, verse: verse.verse)

        VStack(alignment: .leading, spacing: 10) {
            Group {
                if verse.verse == 1, let first = text.first, first.isLetter {
                    HStack(alignment: .top, spacing: 6) {
                        Text(String(first))
                            .font(.mlSerif(textSize * 3.3))
                            .foregroundColor(.mlClay)
                            .shadow(color: Color.dn("#FFD296", "#6B4A30").opacity(0.9), radius: 12)
                            .padding(.top, -textSize * 0.45)
                            .accessibilityHidden(true)
                        Text(String(text.dropFirst()))
                            .font(.mlSerif(textSize))
                            .foregroundColor(ink)
                            .lineSpacing(textSize * 0.6)
                            .fixedSize(horizontal: false, vertical: true)
                            .padding(.top, 4)
                    }
                } else {
                    (Text("\(verse.verse)  ")
                        .font(.system(size: textSize * 0.55, weight: .bold))
                        .foregroundColor(Color.dn("#B98A76", "#A07E6E"))
                        .baselineOffset(textSize * 0.4)
                     + Text(text)
                        .font(.mlSerif(textSize))
                        .foregroundColor(ink))
                        .lineSpacing(textSize * 0.6)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .padding(.vertical, 5)
            .padding(.horizontal, 8)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .fill(highlight?.color.opacity(DayLight.now.isNight ? 0.3 : 0.7) ?? Color.clear)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .strokeBorder(isSelected ? Color.mlClay.opacity(0.55) : Color.clear,
                                  style: StrokeStyle(lineWidth: 1.5, dash: [5, 4]))
            )
            .contentShape(Rectangle())
            .onTapGesture {
                Haptics.select()
                selectedVerse = isSelected ? nil : verse.verse
            }
            .accessibilityAddTraits(.isButton)
            .accessibilityHint("Double tap for highlight, save and note")

            if let myNote {
                noteCard(icon: "pencil.line", title: "Your note.", text: myNote,
                         bg: Color.mlClayTint.opacity(0.8), fg: Color.dn("#5A3325", "#F0C8B6"), tint: .mlClay)
                    .onTapGesture { noteTarget = NoteTarget(verse: verse.verse) }
            }
            if let momNote {
                noteCard(icon: "leaf", title: "A note for moms.", text: momNote,
                         bg: Color.dn("#E7EDE0", "#263024").opacity(0.9), fg: Color.dn("#3E4A3B", "#C9D6C2"), tint: .mlSageDeep)
                    .padding(.vertical, 6)
            }
        }
    }

    private func noteCard(icon: String, title: String, text: String, bg: Color, fg: Color, tint: Color) -> some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: icon)
                .font(.system(size: 15))
                .foregroundColor(tint)
                .padding(.top, 1)
            (Text(title + " ").bold() + Text(text))
                .font(.system(size: 14.5))
                .foregroundColor(fg)
                .lineSpacing(3)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
        }
        .padding(.vertical, 14)
        .padding(.horizontal, 16)
        .background(RoundedRectangle(cornerRadius: 18, style: .continuous).fill(bg))
        .padding(.horizontal, 4)
    }

    // MARK: End of chapter

    private var endMark: some View {
        VStack(spacing: 14) {
            HStack(spacing: 12) {
                Rectangle().fill(Color.dn("#E8DCCD", "#4A3C34")).frame(height: 1)
                CrossShape()
                    .fill(Color.dn("#C9B3A3", "#6E5D53"))
                    .frame(width: 12, height: 26)
                Rectangle().fill(Color.dn("#E8DCCD", "#4A3C34")).frame(height: 1)
            }
            if currentChapter < book.chapterCount {
                Button { navigateTo(currentChapter + 1) } label: {
                    Text("Next: \(name(currentChapter + 1))")
                        .font(.mlSerif(18).italic())
                        .foregroundColor(.mlInkSoft)
                }
                .buttonStyle(.plain)
            } else {
                Text("The end of \(book.name)")
                    .font(.mlSerif(18).italic())
                    .foregroundColor(.mlInkSoft)
            }
        }
    }

    private var notFound: some View {
        VStack(spacing: 12) {
            Image(systemName: "book.closed")
                .font(.system(size: 36))
                .foregroundColor(.mlClay)
            Text("We couldn’t open this chapter")
                .font(.mlSerif(22))
                .foregroundColor(.mlInk)
            Text("Please check the Bible files are added to the app.")
                .font(.system(size: 14))
                .foregroundColor(.mlInkSoft)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(40)
    }

    // MARK: Bars

    private var chapterBar: some View {
        HStack(spacing: 0) {
            Button { navigateTo(currentChapter - 1) } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(currentChapter > 1 ? .mlInk : Color.dn("#C9B3A3", "#6E5D53"))
                    .frame(width: 44, height: 44)
            }
            .buttonStyle(.plain)
            .disabled(currentChapter <= 1)
            .accessibilityLabel(currentChapter > 1 ? name(currentChapter - 1) : "No earlier chapter")

            Text(name(currentChapter))
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(.mlInk)
                .frame(maxWidth: .infinity)

            Button { navigateTo(currentChapter + 1) } label: {
                Image(systemName: "chevron.right")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(.mlPaper)
                    .frame(width: 44, height: 44)
                    .background(Circle().fill(currentChapter < book.chapterCount ? Color.mlClay : Color.dn("#C9B3A3", "#6E5D53")))
            }
            .buttonStyle(.plain)
            .disabled(currentChapter >= book.chapterCount)
            .accessibilityLabel(currentChapter < book.chapterCount ? name(currentChapter + 1) : "Last chapter")
        }
        .padding(.horizontal, 5)
        .frame(width: 250, height: 54)
        .autoGlass(Capsule())
    }

    private func actionBar(_ verse: KJVVerseData) -> some View {
        let current = highlightStore.colour(for: book.name, chapter: currentChapter, verse: verse.verse)
        let ref = "\(name(currentChapter)):\(verse.verse)"
        let text = verse.text.trimmingCharacters(in: .whitespacesAndNewlines)
        let promise = MomPromise(situation: ref, reflection: "", verse: text, reference: ref, category: "Bible")
        let isSaved = saved.isSaved(situation: promise.situation, verse: promise.verse)

        return VStack(spacing: 14) {
            HStack {
                Text(ref.uppercased())
                    .font(.system(size: 11.5, weight: .bold))
                    .tracking(1.4)
                    .foregroundColor(.mlClay)
                Spacer()
                Button { selectedVerse = nil } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(.mlInkSoft)
                        .frame(width: 30, height: 30)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Done")
            }

            // Highlighter colours
            HStack(spacing: 14) {
                ForEach(HighlightColour.allCases, id: \.rawValue) { colour in
                    Button {
                        Haptics.tick()
                        if current == colour {
                            highlightStore.removeHighlight(book: book.name, chapter: currentChapter, verse: verse.verse)
                        } else {
                            highlightStore.setHighlight(book: book.name, chapter: currentChapter, verse: verse.verse, colour: colour)
                        }
                    } label: {
                        Circle()
                            .fill(colour.color)
                            .frame(width: 34, height: 34)
                            .overlay(Circle().strokeBorder(Color.mlInk.opacity(current == colour ? 0.7 : 0.08),
                                                           lineWidth: current == colour ? 2.5 : 1))
                            .overlay {
                                if current == colour {
                                    Image(systemName: "checkmark")
                                        .font(.system(size: 12, weight: .heavy))
                                        .foregroundColor(.mlInk.opacity(0.7))
                                }
                            }
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("\(colour.label) highlight")
                }
                Spacer(minLength: 0)
                if current != nil {
                    Button {
                        Haptics.tick()
                        highlightStore.removeHighlight(book: book.name, chapter: currentChapter, verse: verse.verse)
                    } label: {
                        Text("Clear")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.mlInkSoft)
                    }
                    .buttonStyle(.plain)
                }
            }

            // Actions
            HStack(spacing: 8) {
                actionButton(icon: isSaved ? "heart.fill" : "heart", title: isSaved ? "Saved" : "Save") {
                    Haptics.tap()
                    saved.toggle(promise)
                }
                actionButton(icon: "pencil.line", title: "Note") {
                    noteTarget = NoteTarget(verse: verse.verse)
                }
                actionButton(icon: "doc.on.doc", title: "Copy") {
                    UIPasteboard.general.string = "“\(text)” \(ref) KJV"
                    Haptics.success()
                    showToast("Copied")
                }
                ShareLink(item: "“\(text)” \(ref) KJV\n\nShared from Bible for Moms") {
                    actionLabel(icon: "square.and.arrow.up", title: "Share")
                }
                .buttonStyle(.plain)
            }
        }
        .padding(18)
        .autoGlass(RoundedRectangle(cornerRadius: 30, style: .continuous))
        .padding(.horizontal, 14)
    }

    private func actionButton(icon: String, title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) { actionLabel(icon: icon, title: title) }
            .buttonStyle(.plain)
    }

    private func actionLabel(icon: String, title: String) -> some View {
        VStack(spacing: 5) {
            Image(systemName: icon)
                .font(.system(size: 17, weight: .medium))
            Text(title)
                .font(.system(size: 12, weight: .semibold))
        }
        .foregroundColor(.mlClay)
        .frame(maxWidth: .infinity)
        .frame(height: 58)
        .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(Color.mlPaper.opacity(0.7)))
    }

    private func glassCircle(icon: String, label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.system(size: 17, weight: .semibold))
                .foregroundColor(.mlInk)
                .frame(width: 46, height: 46)
                .autoGlass(Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
    }

    // MARK: Helpers

    private func showToast(_ t: String) {
        toast = t
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.4) { toast = nil }
    }

    private func navigateTo(_ newChapter: Int) {
        guard newChapter >= 1, newChapter <= book.chapterCount else { return }
        Haptics.select()
        selectedVerse = nil
        currentChapter = newChapter
        isLoading = true
        verses = []
        loadVerses()
    }

    private func loadVerses() {
        let chapterToLoad = currentChapter
        ReadingPosition.save(book: book.name, chapter: chapterToLoad)
        DispatchQueue.global(qos: .userInitiated).async {
            let loaded = BibleLoader.shared.loadChapter(bookName: book.name, chapter: chapterToLoad)
            DispatchQueue.main.async {
                guard chapterToLoad == currentChapter else { return }
                self.verses = loaded ?? []
                self.isLoading = false
            }
        }
    }
}

// MARK: - Note sheet

struct NoteTarget: Identifiable {
    let verse: Int
    var id: Int { verse }
}

struct NoteSheet: View {
    let title: String
    @State var text: String
    var onSave: (String) -> Void
    @Environment(\.dismiss) private var dismiss
    @FocusState private var focused: Bool

    init(title: String, text: String, onSave: @escaping (String) -> Void) {
        self.title = title
        self._text = State(initialValue: text)
        self.onSave = onSave
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(title.uppercased())
                .font(.system(size: 12, weight: .bold))
                .tracking(1.6)
                .foregroundColor(.mlClay)
                .padding(.top, 28)
            Text("What is God showing you here?")
                .font(.mlSerif(24))
                .foregroundColor(.mlInk)
            TextField("Write a line, just for you…", text: $text, axis: .vertical)
                .font(.system(size: 16))
                .lineLimit(4...10)
                .focused($focused)
                .padding(14)
                .background(RoundedRectangle(cornerRadius: 16).fill(Color.mlPaper))
                .overlay(RoundedRectangle(cornerRadius: 16).strokeBorder(Color.dn("#E8DCCD", "#4A3C34")))
            Spacer(minLength: 0)
            PrimaryButton("Save note") {
                onSave(text)
                dismiss()
            }
        }
        .padding(.horizontal, 24)
        .padding(.bottom, 12)
        .background(Color.mlCream.ignoresSafeArea())
        .onAppear { focused = true }
    }
}
