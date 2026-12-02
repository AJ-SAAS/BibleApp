import SwiftUI

// MARK: - Bible Book Model

struct BibleBook: Identifiable {
    let id = UUID()
    let name: String
    let testament: String
    let abbreviation: String
    let chapterCount: Int
}

// MARK: - BibleView (the bookshelf)

struct BibleView: View {
    @State private var searchText: String = ""
    @State private var searching = false
    @State private var shown = false
    @FocusState private var searchFocused: Bool
    @AppStorage(ReadingPosition.bookKey) private var lastBookName: String = ""
    @AppStorage(ReadingPosition.chapterKey) private var lastChapter: Int = 0

    static let oldTestament: [BibleBook] = [
        BibleBook(name: "Genesis",        testament: "Old", abbreviation: "Gen",   chapterCount: 50),
        BibleBook(name: "Exodus",         testament: "Old", abbreviation: "Exod",  chapterCount: 40),
        BibleBook(name: "Leviticus",      testament: "Old", abbreviation: "Lev",   chapterCount: 27),
        BibleBook(name: "Numbers",        testament: "Old", abbreviation: "Num",   chapterCount: 36),
        BibleBook(name: "Deuteronomy",    testament: "Old", abbreviation: "Deut",  chapterCount: 34),
        BibleBook(name: "Joshua",         testament: "Old", abbreviation: "Josh",  chapterCount: 24),
        BibleBook(name: "Judges",         testament: "Old", abbreviation: "Judg",  chapterCount: 21),
        BibleBook(name: "Ruth",           testament: "Old", abbreviation: "Ruth",  chapterCount: 4),
        BibleBook(name: "1 Samuel",       testament: "Old", abbreviation: "1Sam",  chapterCount: 31),
        BibleBook(name: "2 Samuel",       testament: "Old", abbreviation: "2Sam",  chapterCount: 24),
        BibleBook(name: "1 Kings",        testament: "Old", abbreviation: "1Kgs",  chapterCount: 22),
        BibleBook(name: "2 Kings",        testament: "Old", abbreviation: "2Kgs",  chapterCount: 25),
        BibleBook(name: "1 Chronicles",   testament: "Old", abbreviation: "1Chr",  chapterCount: 29),
        BibleBook(name: "2 Chronicles",   testament: "Old", abbreviation: "2Chr",  chapterCount: 36),
        BibleBook(name: "Ezra",           testament: "Old", abbreviation: "Ezra",  chapterCount: 10),
        BibleBook(name: "Nehemiah",       testament: "Old", abbreviation: "Neh",   chapterCount: 13),
        BibleBook(name: "Esther",         testament: "Old", abbreviation: "Esth",  chapterCount: 10),
        BibleBook(name: "Job",            testament: "Old", abbreviation: "Job",   chapterCount: 42),
        BibleBook(name: "Psalms",         testament: "Old", abbreviation: "Ps",    chapterCount: 150),
        BibleBook(name: "Proverbs",       testament: "Old", abbreviation: "Prov",  chapterCount: 31),
        BibleBook(name: "Ecclesiastes",   testament: "Old", abbreviation: "Eccl",  chapterCount: 12),
        BibleBook(name: "Song of Solomon",testament: "Old", abbreviation: "Song",  chapterCount: 8),
        BibleBook(name: "Isaiah",         testament: "Old", abbreviation: "Isa",   chapterCount: 66),
        BibleBook(name: "Jeremiah",       testament: "Old", abbreviation: "Jer",   chapterCount: 52),
        BibleBook(name: "Lamentations",   testament: "Old", abbreviation: "Lam",   chapterCount: 5),
        BibleBook(name: "Ezekiel",        testament: "Old", abbreviation: "Ezek",  chapterCount: 48),
        BibleBook(name: "Daniel",         testament: "Old", abbreviation: "Dan",   chapterCount: 12),
        BibleBook(name: "Hosea",          testament: "Old", abbreviation: "Hos",   chapterCount: 14),
        BibleBook(name: "Joel",           testament: "Old", abbreviation: "Joel",  chapterCount: 3),
        BibleBook(name: "Amos",           testament: "Old", abbreviation: "Amos",  chapterCount: 9),
        BibleBook(name: "Obadiah",        testament: "Old", abbreviation: "Obad",  chapterCount: 1),
        BibleBook(name: "Jonah",          testament: "Old", abbreviation: "Jonah", chapterCount: 4),
        BibleBook(name: "Micah",          testament: "Old", abbreviation: "Mic",   chapterCount: 7),
        BibleBook(name: "Nahum",          testament: "Old", abbreviation: "Nah",   chapterCount: 3),
        BibleBook(name: "Habakkuk",       testament: "Old", abbreviation: "Hab",   chapterCount: 3),
        BibleBook(name: "Zephaniah",      testament: "Old", abbreviation: "Zeph",  chapterCount: 3),
        BibleBook(name: "Haggai",         testament: "Old", abbreviation: "Hag",   chapterCount: 2),
        BibleBook(name: "Zechariah",      testament: "Old", abbreviation: "Zech",  chapterCount: 14),
        BibleBook(name: "Malachi",        testament: "Old", abbreviation: "Mal",   chapterCount: 4)
    ]

    static let newTestament: [BibleBook] = [
        BibleBook(name: "Matthew",        testament: "New", abbreviation: "Matt",  chapterCount: 28),
        BibleBook(name: "Mark",           testament: "New", abbreviation: "Mark",  chapterCount: 16),
        BibleBook(name: "Luke",           testament: "New", abbreviation: "Luke",  chapterCount: 24),
        BibleBook(name: "John",           testament: "New", abbreviation: "John",  chapterCount: 21),
        BibleBook(name: "Acts",           testament: "New", abbreviation: "Acts",  chapterCount: 28),
        BibleBook(name: "Romans",         testament: "New", abbreviation: "Rom",   chapterCount: 16),
        BibleBook(name: "1 Corinthians",  testament: "New", abbreviation: "1Cor",  chapterCount: 16),
        BibleBook(name: "2 Corinthians",  testament: "New", abbreviation: "2Cor",  chapterCount: 13),
        BibleBook(name: "Galatians",      testament: "New", abbreviation: "Gal",   chapterCount: 6),
        BibleBook(name: "Ephesians",      testament: "New", abbreviation: "Eph",   chapterCount: 6),
        BibleBook(name: "Philippians",    testament: "New", abbreviation: "Phil",  chapterCount: 4),
        BibleBook(name: "Colossians",     testament: "New", abbreviation: "Col",   chapterCount: 4),
        BibleBook(name: "1 Thessalonians",testament: "New", abbreviation: "1Thes", chapterCount: 5),
        BibleBook(name: "2 Thessalonians",testament: "New", abbreviation: "2Thes", chapterCount: 3),
        BibleBook(name: "1 Timothy",      testament: "New", abbreviation: "1Tim",  chapterCount: 6),
        BibleBook(name: "2 Timothy",      testament: "New", abbreviation: "2Tim",  chapterCount: 4),
        BibleBook(name: "Titus",          testament: "New", abbreviation: "Titus", chapterCount: 3),
        BibleBook(name: "Philemon",       testament: "New", abbreviation: "Phlm",  chapterCount: 1),
        BibleBook(name: "Hebrews",        testament: "New", abbreviation: "Heb",   chapterCount: 13),
        BibleBook(name: "James",          testament: "New", abbreviation: "Jas",   chapterCount: 5),
        BibleBook(name: "1 Peter",        testament: "New", abbreviation: "1Pet",  chapterCount: 5),
        BibleBook(name: "2 Peter",        testament: "New", abbreviation: "2Pet",  chapterCount: 3),
        BibleBook(name: "1 John",         testament: "New", abbreviation: "1John", chapterCount: 5),
        BibleBook(name: "2 John",         testament: "New", abbreviation: "2John", chapterCount: 1),
        BibleBook(name: "3 John",         testament: "New", abbreviation: "3John", chapterCount: 1),
        BibleBook(name: "Jude",           testament: "New", abbreviation: "Jude",  chapterCount: 1),
        BibleBook(name: "Revelation",     testament: "New", abbreviation: "Rev",   chapterCount: 22)
    ]

    static var allBooks: [BibleBook] { oldTestament + newTestament }
    static func book(named name: String) -> BibleBook? { allBooks.first { $0.name == name } }

    // Kept so older code that used these still works
    var oldTestament: [BibleBook] { Self.oldTestament }
    var newTestament: [BibleBook] { Self.newTestament }
    var allBooks: [BibleBook] { Self.allBooks }

    private let forYourHeart = ["Psalms", "Ruth", "John", "Proverbs", "Esther", "Philippians", "Isaiah"]

    // MARK: Search

    /// Finds books, and understands "Psalm 23" or "john 3".
    private var results: (books: [BibleBook], jump: (BibleBook, Int)?) {
        let q = searchText.trimmingCharacters(in: .whitespaces).lowercased()
        guard !q.isEmpty else { return ([], nil) }
        var namePart = q
        var chapter: Int?
        if let last = q.split(separator: " ").last, let n = Int(last), q.split(separator: " ").count > 1 {
            chapter = n
            namePart = q.split(separator: " ").dropLast().joined(separator: " ")
        }
        func matches(_ b: BibleBook) -> Bool {
            let name = b.name.lowercased()
            return name.hasPrefix(namePart) || name.contains(namePart) || (namePart == "psalm" && name == "psalms")
        }
        let books = Self.allBooks.filter(matches)
        var jump: (BibleBook, Int)?
        if let chapter, let b = books.first, chapter >= 1, chapter <= b.chapterCount { jump = (b, chapter) }
        return (books, jump)
    }

    private func chapterName(_ book: BibleBook, _ n: Int) -> String {
        book.name == "Psalms" ? "Psalm \(n)" : "\(book.name) \(n)"
    }

    // MARK: Body

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 0) {
                HStack {
                    Text("Bible")
                        .font(.mlSerif(40))
                        .foregroundColor(.mlInk)
                    Spacer()
                    Button {
                        Haptics.tap()
                        withAnimation(.spring(response: 0.35, dampingFraction: 0.85)) {
                            searching.toggle()
                            if !searching { searchText = "" }
                        }
                        searchFocused = searching
                    } label: {
                        Image(systemName: searching ? "xmark" : "magnifyingglass")
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundColor(.mlInk)
                            .frame(width: 48, height: 48)
                            .autoGlass(Circle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(searching ? "Close search" : "Search")
                }
                .padding(.horizontal, 24)
                .padding(.top, 12)

                if searching {
                    searchArea
                        .transition(.move(edge: .top).combined(with: .opacity))
                } else {
                    shelves
                        .transition(.opacity)
                }
            }
            .padding(.bottom, 30)
        }
        .background(Color.mlCream.ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar)
        .onAppear { shown = true }
        .nightReading()
    }

    // MARK: Shelves

    private var shelves: some View {
        VStack(alignment: .leading, spacing: 0) {
            continueCard
                .padding(.horizontal, 24)
                .padding(.top, 22)
                .rise(shown, delay: 0.1)

            shelf(title: "For your heart", sub: "Start here",
                  books: forYourHeart.compactMap { Self.book(named: $0) })
                .rise(shown, delay: 0.2)
            shelf(title: "Old Testament", sub: "\(Self.oldTestament.count) books", books: Self.oldTestament)
                .rise(shown, delay: 0.3)
            shelf(title: "New Testament", sub: "\(Self.newTestament.count) books", books: Self.newTestament)
                .rise(shown, delay: 0.35)

            Text("King James Version")
                .font(.mlSerif(14).italic())
                .foregroundColor(Color.dn("#8C7B70", "#9C8878"))
                .frame(maxWidth: .infinity)
                .padding(.top, 20)
        }
    }

    private var continueCard: some View {
        let book = Self.book(named: lastBookName) ?? Self.book(named: "Psalms")!
        let chapter = lastChapter > 0 ? lastChapter : 23
        let isNew = lastBookName.isEmpty
        return NavigationLink {
            BibleChapterView(book: book, chapter: chapter)
        } label: {
            HStack(spacing: 18) {
                BookCover(book: book, width: 120, height: 162,
                          subtitle: book.name == "Psalms" ? "Psalm \(chapter)" : "Chapter \(chapter)", big: true)
                    .floating()
                VStack(alignment: .leading, spacing: 6) {
                    Text(isNew ? "A GOOD PLACE TO START" : "PICK UP WHERE YOU LEFT OFF")
                        .font(.system(size: 11, weight: .bold))
                        .tracking(1.5)
                        .foregroundColor(.mlClay)
                        .fixedSize(horizontal: false, vertical: true)
                    Text(MomNotes.title(book: book.name, chapter: chapter) ?? chapterName(book, chapter))
                        .font(.mlSerif(25))
                        .foregroundColor(.mlInk)
                        .fixedSize(horizontal: false, vertical: true)
                    Text(MomNotes.title(book: book.name, chapter: chapter) == nil ? BookInfo.info(for: book).tagline : chapterName(book, chapter))
                        .font(.system(size: 13.5))
                        .foregroundColor(.mlInkSoft)
                    if isNew {
                        Text("Start reading")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundColor(.mlPaper)
                            .padding(.horizontal, 20)
                            .frame(height: 44)
                            .background(Capsule().fill(Color.mlClay))
                            .padding(.top, 8)
                    } else {
                        let readCount = ReadingPosition.readChapters(in: book.name).count
                        GeometryReader { geo in
                            ZStack(alignment: .leading) {
                                Capsule().fill(Color.mlTrack)
                                Capsule().fill(Color.mlClay)
                                    .frame(width: max(6, geo.size.width * Double(readCount) / Double(book.chapterCount)))
                            }
                        }
                        .frame(height: 5)
                        .padding(.top, 10)
                        Text("\(readCount) of \(book.chapterCount) \(book.name == "Psalms" ? "psalms" : "chapters") read")
                            .font(.system(size: 12))
                            .foregroundColor(Color.dn("#8C7B70", "#9C8878"))
                    }
                }
                Spacer(minLength: 0)
            }
        }
        .buttonStyle(.plain)
    }

    private func shelf(title: String, sub: String, books: [BibleBook]) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .firstTextBaseline) {
                Text(title)
                    .font(.mlSerif(24))
                    .foregroundColor(.mlInk)
                Spacer()
                Text(sub)
                    .font(.system(size: 13))
                    .foregroundColor(Color.dn("#8C7B70", "#9C8878"))
            }
            .padding(.horizontal, 24)

            ScrollView(.horizontal, showsIndicators: false) {
                LazyHStack(spacing: 16) {
                    ForEach(books) { book in
                        NavigationLink {
                            BibleBookView(book: book)
                        } label: {
                            BookCover(book: book)
                        }
                        .buttonStyle(CoverPressStyle())
                    }
                }
                .padding(.horizontal, 24)
                .padding(.top, 4)
                .padding(.bottom, 24)
            }
        }
        .padding(.top, 30)
    }

    // MARK: Search area

    private var searchArea: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 10) {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(.mlInkSoft)
                TextField("Try “Psalm 23” or “John”", text: $searchText)
                    .font(.system(size: 17))
                    .foregroundColor(.mlInk)
                    .focused($searchFocused)
                    .autocorrectionDisabled()
                    .textInputAutocapitalization(.words)
                    .submitLabel(.search)
            }
            .padding(.horizontal, 18)
            .frame(height: 52)
            .autoGlass(Capsule())
            .padding(.horizontal, 24)
            .padding(.top, 18)

            let r = results
            VStack(spacing: 10) {
                if let jump = r.jump {
                    NavigationLink {
                        BibleChapterView(book: jump.0, chapter: jump.1)
                    } label: {
                        HStack(spacing: 14) {
                            Image(systemName: "book.pages")
                                .font(.system(size: 18))
                                .foregroundColor(.mlPaper)
                                .frame(width: 46, height: 46)
                                .background(Circle().fill(Color.mlClay))
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Open \(chapterName(jump.0, jump.1))")
                                    .font(.mlSerif(20))
                                    .foregroundColor(.mlInk)
                                Text(MomNotes.title(book: jump.0.name, chapter: jump.1) ?? "Read now")
                                    .font(.system(size: 13))
                                    .foregroundColor(.mlInkSoft)
                            }
                            Spacer()
                            Image(systemName: "chevron.right").foregroundColor(.mlInkSoft)
                        }
                        .padding(14)
                        .background(RoundedRectangle(cornerRadius: 20, style: .continuous).fill(Color.mlClayTint))
                    }
                    .buttonStyle(.plain)
                }

                ForEach(r.books) { book in
                    NavigationLink {
                        BibleBookView(book: book)
                    } label: {
                        HStack(spacing: 14) {
                            BookCover(book: book, width: 40, height: 54, showsTitle: false)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(book.name)
                                    .font(.mlSerif(19))
                                    .foregroundColor(.mlInk)
                                Text("\(book.testament) Testament · \(book.chapterCount) chapter\(book.chapterCount == 1 ? "" : "s")")
                                    .font(.system(size: 13))
                                    .foregroundColor(.mlInkSoft)
                            }
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundColor(Color.dn("#8C7B70", "#9C8878"))
                        }
                        .padding(12)
                        .background(RoundedRectangle(cornerRadius: 20, style: .continuous).fill(Color.mlPaper))
                        .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).strokeBorder(Color.dn("#EFE4D6", "#3E312A")))
                    }
                    .buttonStyle(.plain)
                }

                if !searchText.isEmpty && r.books.isEmpty {
                    Text("No book called “\(searchText)”. Try a shorter name.")
                        .font(.system(size: 15))
                        .foregroundColor(.mlInkSoft)
                        .padding(.top, 30)
                        .frame(maxWidth: .infinity)
                }
            }
            .padding(.horizontal, 24)
            .padding(.top, 18)
        }
    }
}

// MARK: - Small helpers

private struct CoverPressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.96 : 1)
            .animation(.spring(response: 0.25, dampingFraction: 0.7), value: configuration.isPressed)
    }
}

private struct Floating: ViewModifier {
    @State private var up = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    func body(content: Content) -> some View {
        content
            .offset(y: up ? -4 : 0)
            .onAppear {
                guard !reduceMotion else { return }
                withAnimation(.easeInOut(duration: 3).repeatForever(autoreverses: true)) { up = true }
            }
    }
}

extension View {
    func floating() -> some View { modifier(Floating()) }
}

#Preview {
    NavigationStack {
        BibleView()
    }
}
