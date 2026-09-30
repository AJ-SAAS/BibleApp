//
//  BibleParts.swift
//  Bible for Moms
//
//  Shared pieces for the Bible tab: painted book covers, reading position,
//  her own verse notes, short "notes for moms" on well-loved chapters,
//  and swipe-back that still works when the nav bar is hidden.
//

import SwiftUI
import UIKit

// MARK: - Book info (cover art + tagline)

enum CoverArt { case harp, wheat, rays, crown, lamp, dawn, hills, cross, sun }

struct BookInfo {
    let tagline: String
    let art: CoverArt
    let tint: (Color, Color)

    private static let tints: [(String, String)] = [
        ("#F6DCCB", "#FBEBD8"), ("#F4E4C4", "#FBF2DE"), ("#E3EAD9", "#F1F5EC"),
        ("#F3D9D2", "#FBEDE7"), ("#F1DCC8", "#FAEEE2"), ("#EFE3D0", "#F8F1E6")
    ]

    private static let featured: [String: (String, CoverArt, Int)] = [
        "Genesis": ("In the beginning", .dawn, 2),
        "Ruth": ("A mother’s loyal love", .wheat, 1),
        "1 Samuel": ("Hannah’s prayer", .sun, 3),
        "Esther": ("For such a time", .crown, 3),
        "Psalms": ("Songs and prayers", .harp, 0),
        "Proverbs": ("Wisdom for home", .lamp, 4),
        "Isaiah": ("Comfort ye my people", .dawn, 1),
        "Lamentations": ("New every morning", .sun, 5),
        "Matthew": ("The King has come", .cross, 4),
        "Mark": ("Jesus on the move", .cross, 2),
        "Luke": ("Good news for all", .cross, 0),
        "John": ("The light of the world", .rays, 1),
        "Romans": ("No condemnation", .rays, 3),
        "Philippians": ("Peace that passeth", .sun, 2),
        "James": ("Faith that works", .lamp, 5),
        "1 Peter": ("Hope in hard times", .dawn, 0)
    ]

    static func info(for book: BibleBook) -> BookInfo {
        let seed = book.name.unicodeScalars.reduce(0) { $0 + Int($1.value) }
        if let f = featured[book.name] {
            let t = tints[f.2]
            return BookInfo(tagline: f.0, art: f.1, tint: (Color(hex: t.0), Color(hex: t.1)))
        }
        let arts: [CoverArt] = book.testament == "New" ? [.cross, .rays, .sun, .hills] : [.hills, .dawn, .sun, .lamp]
        let t = tints[seed % tints.count]
        return BookInfo(tagline: "\(book.chapterCount) chapter\(book.chapterCount == 1 ? "" : "s")",
                        art: arts[seed % arts.count],
                        tint: (Color(hex: t.0), Color(hex: t.1)))
    }
}

// MARK: - Painted book cover

struct BookCover: View {
    let book: BibleBook
    var width: CGFloat = 132
    var height: CGFloat = 178
    var subtitle: String? = nil
    var big: Bool = false
    var showsTitle: Bool = true

    var body: some View {
        let info = BookInfo.info(for: book)
        let shape = UnevenRoundedRectangle(topLeadingRadius: 6, bottomLeadingRadius: 6,
                                           bottomTrailingRadius: 16, topTrailingRadius: 16, style: .continuous)
        ZStack(alignment: .bottomLeading) {
            LinearGradient(colors: [info.tint.0, info.tint.1], startPoint: .top, endPoint: .bottom)
            Canvas { ctx, size in
                ctx.scaleBy(x: size.width / 150, y: size.height / 200)
                CoverPainter.draw(info.art, in: &ctx)
            }
            // Spine
            HStack(spacing: 0) {
                Rectangle().fill(Color.black.opacity(0.06)).frame(width: 6)
                Rectangle().fill(Color.white.opacity(0.25)).frame(width: 2)
                Spacer()
            }
            if showsTitle {
            VStack(alignment: .leading, spacing: 2) {
                Text(book.name)
                    .font(.mlSerif(big ? 25 : 19))
                    .foregroundColor(.mlInk)
                    .lineLimit(2)
                    .minimumScaleFactor(0.7)
                Text((subtitle ?? info.tagline).uppercased())
                    .font(.system(size: big ? 10.5 : 9, weight: .bold))
                    .tracking(1.1)
                    .foregroundColor(Color.mlInk.opacity(0.6))
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
            .padding(.leading, 14)
            .padding(.trailing, 8)
            .padding(.bottom, 12)
            }
        }
        .frame(width: width, height: height)
        .clipShape(shape)
        .shadow(color: Color(hex: "#6B3C28").opacity(0.2), radius: 14, y: 12)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(book.name)
    }
}

enum CoverPainter {
    static let sun = Color(hex: "#FFE3AE")
    static let clay = Color(hex: "#A5543B")
    static let clayDeep = Color(hex: "#8A4430")

    static func draw(_ art: CoverArt, in ctx: inout GraphicsContext) {
        switch art {
        case .harp:
            ctx.fill(Circle().path(in: CGRect(x: 45, y: 40, width: 60, height: 60)), with: .color(sun))
            var frame = Path()
            frame.move(to: CGPoint(x: 50, y: 130))
            frame.addCurve(to: CGPoint(x: 108, y: 40), control1: CGPoint(x: 50, y: 70), control2: CGPoint(x: 100, y: 50))
            frame.move(to: CGPoint(x: 50, y: 130))
            frame.addLine(to: CGPoint(x: 108, y: 130))
            ctx.stroke(frame, with: .color(clayDeep), style: StrokeStyle(lineWidth: 2.5, lineCap: .round))
            var strings = Path()
            for (x, top) in [(60.0, 95.0), (70, 82), (80, 72), (90, 62), (100, 52)] {
                strings.move(to: CGPoint(x: x, y: 128)); strings.addLine(to: CGPoint(x: x, y: top))
            }
            ctx.stroke(strings, with: .color(clay.opacity(0.8)), lineWidth: 1.2)

        case .wheat:
            ctx.fill(Circle().path(in: CGRect(x: 92, y: 32, width: 36, height: 36)), with: .color(sun))
            var field = Path()
            field.move(to: CGPoint(x: 0, y: 140))
            field.addCurve(to: CGPoint(x: 150, y: 126), control1: CGPoint(x: 40, y: 128), control2: CGPoint(x: 100, y: 136))
            field.addLine(to: CGPoint(x: 150, y: 200)); field.addLine(to: CGPoint(x: 0, y: 200)); field.closeSubpath()
            ctx.fill(field, with: .color(Color(hex: "#E7C98E")))
            var stalks = Path()
            for x in [30.0, 55, 80, 105] {
                stalks.move(to: CGPoint(x: x, y: 150))
                stalks.addCurve(to: CGPoint(x: x + 2, y: 84), control1: CGPoint(x: x, y: 120), control2: CGPoint(x: x + 4, y: 100))
                for (i, y) in [90.0, 98, 106, 114].enumerated() {
                    stalks.move(to: CGPoint(x: x + 2, y: y))
                    stalks.addLine(to: CGPoint(x: x + 2 + (i % 2 == 0 ? -5 : 5), y: y - 6))
                }
            }
            ctx.stroke(stalks, with: .color(Color(hex: "#A8844A")), style: StrokeStyle(lineWidth: 1.6, lineCap: .round))

        case .rays:
            var rays = Path()
            for i in 0..<18 {
                let a = Double(i) / 9 * .pi, b = (Double(i) + 0.4) / 9 * .pi
                rays.move(to: CGPoint(x: 75, y: 80))
                rays.addLine(to: CGPoint(x: 75 + 90 * cos(a), y: 80 + 90 * sin(a)))
                rays.addLine(to: CGPoint(x: 75 + 90 * cos(b), y: 80 + 90 * sin(b)))
                rays.closeSubpath()
            }
            ctx.fill(rays, with: .color(Color(hex: "#FFF1D2").opacity(0.9)))
            ctx.fill(Circle().path(in: CGRect(x: 53, y: 58, width: 44, height: 44)), with: .color(sun))
            ctx.fill(Circle().path(in: CGRect(x: 63, y: 68, width: 24, height: 24)), with: .color(Color(hex: "#FFF7E6")))

        case .crown:
            var crown = Path()
            crown.addLines([CGPoint(x: 45, y: 100), CGPoint(x: 55, y: 70), CGPoint(x: 68, y: 92), CGPoint(x: 75, y: 62),
                            CGPoint(x: 82, y: 92), CGPoint(x: 95, y: 70), CGPoint(x: 105, y: 100)])
            crown.closeSubpath()
            ctx.fill(crown, with: .color(Color(hex: "#E0B25C")))
            ctx.fill(RoundedRectangle(cornerRadius: 2).path(in: CGRect(x: 45, y: 100, width: 60, height: 10)), with: .color(Color(hex: "#C9973F")))
            for (x, y, r) in [(75.0, 62.0, 4.0), (55, 70, 3), (95, 70, 3)] {
                ctx.fill(Circle().path(in: CGRect(x: x - r, y: y - r, width: r * 2, height: r * 2)), with: .color(Color(hex: "#F6D5C8")))
            }

        case .lamp:
            ctx.fill(Circle().path(in: CGRect(x: 49, y: 66, width: 52, height: 52)), with: .color(sun.opacity(0.4)))
            var bowl = Path()
            bowl.move(to: CGPoint(x: 60, y: 120))
            bowl.addCurve(to: CGPoint(x: 90, y: 120), control1: CGPoint(x: 60, y: 100), control2: CGPoint(x: 90, y: 100))
            bowl.closeSubpath()
            ctx.fill(bowl, with: .color(Color(hex: "#C98A4E")))
            var base = Path()
            base.addLines([CGPoint(x: 52, y: 122), CGPoint(x: 98, y: 122), CGPoint(x: 94, y: 130), CGPoint(x: 56, y: 130)])
            base.closeSubpath()
            ctx.fill(base, with: .color(clay))
            var flame = Path()
            flame.move(to: CGPoint(x: 75, y: 100))
            flame.addCurve(to: CGPoint(x: 75, y: 72), control1: CGPoint(x: 68, y: 88), control2: CGPoint(x: 72, y: 80))
            flame.addCurve(to: CGPoint(x: 75, y: 100), control1: CGPoint(x: 78, y: 80), control2: CGPoint(x: 82, y: 88))
            ctx.fill(flame, with: .color(Color(hex: "#FFD9A0")))

        case .dawn, .hills, .sun, .cross:
            let sunY: CGFloat = art == .sun ? 70 : 92
            let r: CGFloat = art == .sun ? 30 : 26
            ctx.fill(Circle().path(in: CGRect(x: 75 - r, y: sunY - r, width: r * 2, height: r * 2)), with: .color(sun))
            if art == .sun {
                var rays = Path()
                for i in 0..<12 {
                    let a = Double(i) / 6 * .pi
                    rays.move(to: CGPoint(x: 75 + 38 * cos(a), y: 70 + 38 * sin(a)))
                    rays.addLine(to: CGPoint(x: 75 + 48 * cos(a), y: 70 + 48 * sin(a)))
                }
                ctx.stroke(rays, with: .color(Color(hex: "#E8B77A")), style: StrokeStyle(lineWidth: 2, lineCap: .round))
            }
            var back = Path()
            back.move(to: CGPoint(x: 0, y: 116))
            back.addCurve(to: CGPoint(x: 150, y: 108), control1: CGPoint(x: 40, y: 100), control2: CGPoint(x: 100, y: 124))
            back.addLine(to: CGPoint(x: 150, y: 200)); back.addLine(to: CGPoint(x: 0, y: 200)); back.closeSubpath()
            ctx.fill(back, with: .color(Color(hex: art == .dawn ? "#B7C29C" : "#C6D0B8")))
            var front = Path()
            front.move(to: CGPoint(x: 0, y: 136))
            front.addCurve(to: CGPoint(x: 150, y: 128), control1: CGPoint(x: 50, y: 124), control2: CGPoint(x: 100, y: 144))
            front.addLine(to: CGPoint(x: 150, y: 200)); front.addLine(to: CGPoint(x: 0, y: 200)); front.closeSubpath()
            ctx.fill(front, with: .color(Color(hex: "#93A583")))
            if art == .cross {
                ctx.fill(RoundedRectangle(cornerRadius: 1).path(in: CGRect(x: 102, y: 96, width: 3.5, height: 30)), with: .color(Color(hex: "#6A5448")))
                ctx.fill(RoundedRectangle(cornerRadius: 1).path(in: CGRect(x: 96, y: 103, width: 15.5, height: 3.5)), with: .color(Color(hex: "#6A5448")))
            }
        }
    }
}

// MARK: - Where she stopped reading

enum ReadingPosition {
    static let bookKey = "lastReadBook"
    static let chapterKey = "lastReadChapter"

    static func save(book: String, chapter: Int) {
        UserDefaults.standard.set(book, forKey: bookKey)
        UserDefaults.standard.set(chapter, forKey: chapterKey)
    }
}

// MARK: - Her own notes on verses

final class VerseNotes: ObservableObject {
    static let shared = VerseNotes()
    private let key = "verseNotes"
    @Published private(set) var notes: [String: String]

    private init() {
        notes = UserDefaults.standard.dictionary(forKey: key) as? [String: String] ?? [:]
    }

    private func id(_ book: String, _ chapter: Int, _ verse: Int) -> String { "\(book)|\(chapter)|\(verse)" }

    func note(_ book: String, _ chapter: Int, _ verse: Int) -> String? {
        let n = notes[id(book, chapter, verse)]
        return (n?.isEmpty ?? true) ? nil : n
    }

    func set(_ text: String, _ book: String, _ chapter: Int, _ verse: Int) {
        let t = text.trimmingCharacters(in: .whitespacesAndNewlines)
        if t.isEmpty { notes.removeValue(forKey: id(book, chapter, verse)) } else { notes[id(book, chapter, verse)] = t }
        UserDefaults.standard.set(notes, forKey: key)
    }
}

// MARK: - Short notes for moms on well-loved chapters

enum MomNotes {
    /// Key: "Book|chapter". Value: (after verse, title for the chapter, note)
    private static let all: [String: (verse: Int, title: String?, note: String)] = [
        "Psalms|23": (4, "The Shepherd’s Psalm", "“Thou art with me” is the turning point. David stops talking about God and starts talking to Him, right in the valley."),
        "Psalms|46": (10, "God Is Our Refuge", "“Be still” can feel impossible with little ones. It can be one slow breath at the kitchen sink. God meets you there too."),
        "Psalms|91": (4, "Under His Wings", "A mother bird covers her babies with her wings. That is how God covers you and yours."),
        "Psalms|121": (4, "My Help", "God never sleeps. On the long nights, He is awake with you."),
        "Psalms|127": (3, nil, "Children are a gift from God. Even on the loud days. Even on the hard ones."),
        "Psalms|139": (14, "Fearfully Made", "God made you with care. He made your children with care too. Nothing about them surprises Him."),
        "Proverbs|31": (30, "A Woman of Strength", "This chapter is not a checklist to feel bad about. It is a picture of a woman who loves God. That part is for you today."),
        "Isaiah|40": (11, "Comfort", "“Those that are with young” means mothers with little ones. God leads you gently. He does not rush you."),
        "Lamentations|3": (23, nil, "Yesterday is done. God’s mercy for today is brand new, and it is already here."),
        "Matthew|11": (28, nil, "Jesus does not say “try harder.” He says “come.” Rest starts by coming to Him just as you are."),
        "John|14": (27, nil, "Jesus said this the night before the cross. His peace holds even when everything around you shakes."),
        "Romans|8": (28, nil, "Not every thing is good. But God can work all things together for good. That includes the hard days."),
        "Philippians|4": (6, nil, "Paul wrote this from prison. Peace does not wait for life to be calm. It comes when you hand your worries to God, one by one."),
        "Ruth|1": (16, "Ruth and Naomi", "Ruth stayed when it would have been easier to leave. Her loyal love became part of the story that led to Jesus."),
        "1 Samuel|1": (27, "Hannah’s Prayer", "Hannah prayed for years for her son. Your prayers for your children matter too. God hears every one.")
    ]

    static func note(book: String, chapter: Int, verse: Int) -> String? {
        guard let n = all["\(book)|\(chapter)"], n.verse == verse else { return nil }
        return n.note
    }

    static func title(book: String, chapter: Int) -> String? { all["\(book)|\(chapter)"]?.title }
}

// MARK: - Swipe back still works when the nav bar is hidden

extension UINavigationController: UIGestureRecognizerDelegate {
    override open func viewDidLoad() {
        super.viewDidLoad()
        interactivePopGestureRecognizer?.delegate = self
    }

    public func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
        viewControllers.count > 1
    }
}
