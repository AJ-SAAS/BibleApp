import SwiftUI

// MARK: - BibleBookView (the book page)

struct BibleBookView: View {
    let book: BibleBook
    @Environment(\.dismiss) private var dismiss
    @AppStorage(ReadingPosition.bookKey) private var lastBookName: String = ""
    @AppStorage(ReadingPosition.chapterKey) private var lastChapter: Int = 0

    @State private var firstLines: [String] = []
    @State private var read: Set<Int> = []
    @State private var shown = false
    @State private var openChapter: Int?

    private var info: BookInfo { BookInfo.info(for: book) }
    private var isPsalms: Bool { book.name == "Psalms" }
    private func chapterWord(_ n: Int) -> String { isPsalms ? "Psalm \(n)" : "Chapter \(n)" }

    /// Where she should go next: after her last chapter here, or the first unread one.
    private var nextChapter: Int {
        if lastBookName == book.name, lastChapter > 0 {
            return read.contains(lastChapter) && lastChapter < book.chapterCount ? lastChapter + 1 : lastChapter
        }
        return (1...book.chapterCount).first { !read.contains($0) } ?? 1
    }
    private var progress: Double { Double(read.count) / Double(book.chapterCount) }
    private var totalTime: String {
        // About 3.5 minutes a chapter on average in the KJV
        let mins = Int((Double(book.chapterCount) * 3.5).rounded())
        return mins >= 60 ? "\(mins / 60) hr \(mins % 60) min" : "\(mins) min"
    }
    private var ranges: [ClosedRange<Int>] {
        guard book.chapterCount > 30 else { return [] }
        let size = book.chapterCount > 100 ? 25 : 10
        return stride(from: 1, through: book.chapterCount, by: size).map { $0...min($0 + size - 1, book.chapterCount) }
    }

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {
                    header
                    actions
                        .padding(.horizontal, 24)
                        .padding(.top, 22)
                        .rise(shown, delay: 0.2)
                    chapters(proxy)
                        .padding(.top, 30)
                        .rise(shown, delay: 0.3)
                }
                .padding(.bottom, 40)
            }
        }
        .background(
            ZStack(alignment: .top) {
                Color.mlCream
                LinearGradient(stops: [.init(color: info.wash, location: 0),
                                       .init(color: info.wash, location: 0.25),
                                       .init(color: Color.mlCream, location: 1)],
                               startPoint: .top, endPoint: .bottom)
                    .frame(height: 560)
                    .overlay(PaperGrain().opacity(DayLight.now.isNight ? 0.12 : 0.6))
            }
            .ignoresSafeArea()
        )
        .toolbar(.hidden, for: .navigationBar)
        .overlay(alignment: .topLeading) {
            Button { dismiss() } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundColor(.mlInk)
                    .frame(width: 46, height: 46)
                    .autoGlass(Circle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Back")
            .padding(.leading, 18)
            .padding(.top, 6)
        }
        .navigationDestination(item: $openChapter) { ch in
            BibleChapterView(book: book, chapter: ch)
        }
        .onAppear {
            shown = true
            read = ReadingPosition.readChapters(in: book.name)
            if firstLines.isEmpty {
                let name = book.name
                DispatchQueue.global(qos: .userInitiated).async {
                    let lines = BookText.shared.firstLines(name)
                    DispatchQueue.main.async { firstLines = lines }
                }
            }
        }
        .nightReading()
    }

    // MARK: Header

    private var header: some View {
        VStack(spacing: 0) {
            BookCover(book: book, width: 150, height: 204)
                .rotation3DEffect(.degrees(-8), axis: (x: 0, y: 1, z: 0), perspective: 0.6)
                .floating()
                .padding(.top, 24)

            Text("\(info.meta.genre.uppercased()) · \(book.testament.uppercased()) TESTAMENT")
                .font(.system(size: 11.5, weight: .bold))
                .tracking(1.8)
                .foregroundColor(.mlClay)
                .padding(.top, 26)
            Text(book.name)
                .font(.mlSerif(46))
                .foregroundColor(.mlInk)
                .multilineTextAlignment(.center)
                .minimumScaleFactor(0.6)
                .lineLimit(1)
                .padding(.top, 4)
            if !info.meta.about.isEmpty {
                Text(info.meta.about)
                    .font(.system(size: 16))
                    .foregroundColor(.mlInkSoft)
                    .multilineTextAlignment(.center)
                    .lineSpacing(3)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 8)
            }
            HStack(spacing: 8) {
                chip("\(book.chapterCount) \(isPsalms ? "psalms" : (book.chapterCount == 1 ? "chapter" : "chapters"))")
                chip("\(totalTime) total")
                if !read.isEmpty { chip("\(read.count) read") }
            }
            .padding(.top, 16)
        }
        .padding(.horizontal, 30)
        .rise(shown, delay: 0.05)
    }

    private func chip(_ t: String) -> some View {
        Text(t)
            .font(.system(size: 13))
            .foregroundColor(.mlInkSoft)
            .padding(.horizontal, 12)
            .frame(height: 32)
            .autoGlass(Capsule())
    }

    // MARK: Continue + progress

    private var actions: some View {
        VStack(spacing: 14) {
            PrimaryButton(read.isEmpty ? "Start reading · \(chapterWord(nextChapter))" : "Continue · \(chapterWord(nextChapter))") {
                openChapter = nextChapter
            }
            if !read.isEmpty {
                HStack(spacing: 10) {
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            Capsule().fill(Color.mlTrack)
                            Capsule().fill(info.accent).frame(width: max(6, geo.size.width * progress))
                        }
                    }
                    .frame(height: 5)
                    Text("\(Int((progress * 100).rounded()))%")
                        .font(.system(size: 12.5))
                        .foregroundColor(Color.dn("#8C7B70", "#9C8878"))
                }
            }
        }
    }

    // MARK: Chapter list

    private func chapters(_ proxy: ScrollViewProxy) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .firstTextBaseline) {
                Text(isPsalms ? "Psalms" : "Chapters")
                    .font(.mlSerif(26))
                    .foregroundColor(.mlInk)
                Spacer()
                Text("First line of each")
                    .font(.system(size: 13))
                    .foregroundColor(Color.dn("#8C7B70", "#9C8878"))
            }
            .padding(.horizontal, 24)

            if !ranges.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(ranges, id: \.lowerBound) { r in
                            Button {
                                Haptics.select()
                                withAnimation(.easeInOut) { proxy.scrollTo(r.lowerBound, anchor: .top) }
                            } label: {
                                Text("\(r.lowerBound)–\(r.upperBound)")
                                    .font(.system(size: 13.5, weight: .semibold))
                                    .foregroundColor(r.contains(nextChapter) ? .mlPaper : .mlInkSoft)
                                    .padding(.horizontal, 14)
                                    .frame(height: 36)
                                    .background(Capsule().fill(r.contains(nextChapter) ? Color.mlInk : Color.mlPaper.opacity(0.8)))
                                    .overlay(Capsule().strokeBorder(r.contains(nextChapter) ? Color.clear : Color.dn("#E8DCCD", "#4A3C34")))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal, 24)
                }
                .padding(.top, 14)
            }

            LazyVStack(spacing: 2) {
                ForEach(1...book.chapterCount, id: \.self) { n in
                    chapterRow(n)
                        .id(n)
                }
            }
            .padding(.horizontal, 10)
            .padding(.top, 10)
        }
    }

    private func chapterRow(_ n: Int) -> some View {
        let isRead = read.contains(n)
        let isNext = n == nextChapter
        let line = n <= firstLines.count ? firstLines[n - 1] : ""
        let noteTitle = MomNotes.title(book: book.name, chapter: n)

        return Button {
            Haptics.tap()
            openChapter = n
        } label: {
            HStack(spacing: 14) {
                Text("\(n)")
                    .font(.mlSerif(30))
                    .foregroundColor(info.accent)
                    .frame(width: 46, alignment: .leading)
                    .minimumScaleFactor(0.6)
                    .lineLimit(1)
                VStack(alignment: .leading, spacing: 3) {
                    if let noteTitle {
                        HStack(spacing: 5) {
                            Image(systemName: "leaf.fill").font(.system(size: 10))
                            Text(noteTitle.uppercased())
                                .font(.system(size: 10.5, weight: .bold))
                                .tracking(1)
                        }
                        .foregroundColor(.mlSageDeep)
                    }
                    Text(line.isEmpty ? chapterWord(n) : line)
                        .font(.mlSerif(16))
                        .foregroundColor(.mlInkSoft)
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)
                        .lineSpacing(2)
                        .redacted(reason: firstLines.isEmpty ? .placeholder : [])
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .opacity(isRead && !isNext ? 0.6 : 1)

                if isNext {
                    Text("UP NEXT")
                        .font(.system(size: 10.5, weight: .bold))
                        .tracking(0.6)
                        .foregroundColor(.mlPaper)
                        .padding(.horizontal, 10)
                        .frame(height: 24)
                        .background(Capsule().fill(Color.mlClay))
                } else if isRead {
                    Image(systemName: "checkmark")
                        .font(.system(size: 11, weight: .heavy))
                        .foregroundColor(.mlSageDeep)
                        .frame(width: 26, height: 26)
                        .background(Circle().fill(Color.mlSageTint))
                } else {
                    Image(systemName: "chevron.right")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(Color.dn("#C9B3A3", "#6E5D53"))
                        .frame(width: 26)
                }
            }
            .padding(.vertical, 14)
            .padding(.horizontal, 14)
            .background(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(isNext ? Color.mlPaper : Color.clear)
                    .shadow(color: Color(hex: "#6B3C28").opacity(isNext ? 0.10 : 0), radius: 14, y: 8)
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(chapterWord(n))\(isRead ? ", read" : "")\(isNext ? ", up next" : "")")
    }
}
