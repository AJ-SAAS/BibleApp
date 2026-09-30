import SwiftUI

// MARK: - BibleBookView (pick a chapter)

struct BibleBookView: View {
    let book: BibleBook
    @Environment(\.dismiss) private var dismiss
    @AppStorage(ReadingPosition.bookKey) private var lastBookName: String = ""
    @AppStorage(ReadingPosition.chapterKey) private var lastChapter: Int = 0
    @State private var shown = false

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 10), count: 5)
    private var info: BookInfo { BookInfo.info(for: book) }
    private var resumeChapter: Int? { lastBookName == book.name && lastChapter > 0 ? lastChapter : nil }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 0) {
                // Header
                ZStack(alignment: .bottomLeading) {
                    PaintedScene(light: .now, showMother: false, crossX: 0.86, hillTop: 0.72, sunY: 0.45,
                                 fadeTo: .mlCream, fadeStart: 0.35)
                        .frame(height: 230)
                    HStack(alignment: .bottom, spacing: 18) {
                        BookCover(book: book, width: 104, height: 140, subtitle: "", showsTitle: false)
                            .floating()
                        VStack(alignment: .leading, spacing: 4) {
                            Text("\(book.testament.uppercased()) TESTAMENT")
                                .font(.system(size: 11, weight: .bold))
                                .tracking(1.6)
                                .foregroundColor(.mlClay)
                            Text(book.name)
                                .font(.mlSerif(34))
                                .foregroundColor(.mlInk)
                                .lineLimit(2)
                                .minimumScaleFactor(0.7)
                            Text(info.tagline.first?.isNumber == true
                                 ? info.tagline
                                 : "\(info.tagline) · \(book.chapterCount) chapter\(book.chapterCount == 1 ? "" : "s")")
                                .font(.system(size: 14))
                                .foregroundColor(.mlInkSoft)
                        }
                        .padding(.bottom, 4)
                    }
                    .padding(.horizontal, 24)
                    .offset(y: 60)
                }
                .padding(.bottom, 60)
                .rise(shown, delay: 0.05)

                if let resume = resumeChapter {
                    NavigationLink {
                        BibleChapterView(book: book, chapter: resume)
                    } label: {
                        HStack(spacing: 12) {
                            Image(systemName: "bookmark.fill")
                                .foregroundColor(.mlClay)
                            Text("Keep reading at \(book.name == "Psalms" ? "Psalm" : "chapter") \(resume)")
                                .font(.system(size: 15.5, weight: .semibold))
                                .foregroundColor(.mlInk)
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundColor(.mlInkSoft)
                        }
                        .padding(.horizontal, 18)
                        .frame(height: 56)
                        .background(RoundedRectangle(cornerRadius: 20, style: .continuous).fill(Color.mlClayTint))
                    }
                    .buttonStyle(.plain)
                    .padding(.horizontal, 24)
                    .padding(.top, 18)
                    .rise(shown, delay: 0.15)
                }

                Text(book.name == "Psalms" ? "PICK A PSALM" : "PICK A CHAPTER")
                    .font(.system(size: 11.5, weight: .bold))
                    .tracking(1.6)
                    .foregroundColor(Color(hex: "#8C7B70"))
                    .padding(.horizontal, 24)
                    .padding(.top, 26)
                    .padding(.bottom, 12)

                LazyVGrid(columns: columns, spacing: 10) {
                    ForEach(1...book.chapterCount, id: \.self) { chapter in
                        let isLast = chapter == resumeChapter
                        let hasNote = MomNotes.title(book: book.name, chapter: chapter) != nil
                        NavigationLink {
                            BibleChapterView(book: book, chapter: chapter)
                        } label: {
                            Text("\(chapter)")
                                .font(.mlSerif(19))
                                .minimumScaleFactor(0.6)
                                .lineLimit(1)
                                .foregroundColor(isLast ? .mlPaper : .mlInk)
                                .frame(maxWidth: .infinity)
                                .aspectRatio(1, contentMode: .fit)
                                .background(RoundedRectangle(cornerRadius: 16, style: .continuous)
                                    .fill(isLast ? Color.mlClay : Color.mlPaper))
                                .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous)
                                    .strokeBorder(isLast ? Color.clear : Color(hex: "#EFE4D6")))
                                .overlay(alignment: .topTrailing) {
                                    if hasNote && !isLast {
                                        Circle().fill(Color.mlGold).frame(width: 6, height: 6).padding(7)
                                    }
                                }
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("\(book.name) chapter \(chapter)")
                    }
                }
                .padding(.horizontal, 24)
                .rise(shown, delay: 0.2)

                if (1...book.chapterCount).contains(where: { MomNotes.title(book: book.name, chapter: $0) != nil }) {
                    HStack(spacing: 8) {
                        Circle().fill(Color.mlGold).frame(width: 6, height: 6)
                        Text("Has a short note for moms")
                            .font(.system(size: 12.5))
                            .foregroundColor(Color(hex: "#8C7B70"))
                    }
                    .padding(.horizontal, 24)
                    .padding(.top, 14)
                }
            }
            .padding(.bottom, 40)
        }
        .background(Color.mlCream.ignoresSafeArea())
        .ignoresSafeArea(edges: .top)
        .toolbar(.hidden, for: .navigationBar)
        .overlay(alignment: .topLeading) {
            Button { dismiss() } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundColor(.mlInk)
                    .frame(width: 46, height: 46)
                    .bfmGlass(Circle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Back")
            .padding(.leading, 18)
            .padding(.top, 6)
        }
        .onAppear { shown = true }
    }
}
