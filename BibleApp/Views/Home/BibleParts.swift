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

// MARK: - Book catalog (every book gets its own cover)

struct GenrePalette {
    let light: (String, String, String)   // background top, bottom, glyph
    let deep: (String, String, String)
}

struct BookMeta {
    let number: Int
    let genre: String
    let symbol: String     // SF Symbol drawn big on the cover
    let tagline: String
    let about: String      // one or two plain lines about the book
}

struct BookInfo {
    let meta: BookMeta
    let top: Color
    let bottom: Color
    let glyph: Color
    let title: Color
    let small: Color
    let isDeep: Bool

    var tagline: String { meta.tagline }

    static let catalog: [String: BookMeta] = [
        "Genesis": BookMeta(number: 1, genre: "Law", symbol: "sun.horizon", tagline: "In the beginning", about: "God makes the world and everything in it. Then we meet the first families of faith, and God keeps His promises to them."),
        "Exodus": BookMeta(number: 2, genre: "Law", symbol: "water.waves", tagline: "Out of Egypt", about: "God frees His people from slavery. He parts the sea, feeds them in the desert, and gives them His law."),
        "Leviticus": BookMeta(number: 3, genre: "Law", symbol: "flame", tagline: "Holy living", about: "God shows His people how to come close to Him, and how to live set apart for Him."),
        "Numbers": BookMeta(number: 4, genre: "Law", symbol: "tent", tagline: "The long walk", about: "Forty years in the wilderness. God’s people grumble and wander, but He never stops leading them."),
        "Deuteronomy": BookMeta(number: 5, genre: "Law", symbol: "scroll", tagline: "Remember", about: "Moses says goodbye. He reminds God’s people to love the Lord with all their heart, and to teach their children."),
        "Joshua": BookMeta(number: 6, genre: "History", symbol: "flag", tagline: "Be strong", about: "God leads His people into the land He promised. Walls fall and God keeps every word."),
        "Judges": BookMeta(number: 7, genre: "History", symbol: "scalemass", tagline: "A people who forget", about: "God’s people turn away again and again. Each time they cry out, God sends someone to save them."),
        "Ruth": BookMeta(number: 8, genre: "History", symbol: "leaf", tagline: "A mother’s loyal love", about: "Ruth stays with Naomi when it would be easier to leave. God turns their sorrow into a family and a future."),
        "1 Samuel": BookMeta(number: 9, genre: "History", symbol: "hands.sparkles", tagline: "Hannah’s prayer", about: "A mother prays for a son. Then a young shepherd named David is chosen to be king."),
        "2 Samuel": BookMeta(number: 10, genre: "History", symbol: "shield", tagline: "King David", about: "David rules as king. He wins, he fails, he repents, and God stays faithful to him."),
        "1 Kings": BookMeta(number: 11, genre: "History", symbol: "building.columns", tagline: "Wisdom and a temple", about: "Solomon asks God for wisdom and builds the temple. Later the kingdom splits in two."),
        "2 Kings": BookMeta(number: 12, genre: "History", symbol: "cloud.sun", tagline: "Prophets and kings", about: "Elijah and Elisha speak for God. Kings come and go, and God calls His people back to Him."),
        "1 Chronicles": BookMeta(number: 13, genre: "History", symbol: "list.bullet", tagline: "Every name matters", about: "Long family lists show that God remembers every person. Then David gets ready to build God’s house."),
        "2 Chronicles": BookMeta(number: 14, genre: "History", symbol: "building.2", tagline: "Seek the Lord", about: "The kings of Judah, good and bad. When the people humble themselves and pray, God hears."),
        "Ezra": BookMeta(number: 15, genre: "History", symbol: "book", tagline: "Coming home", about: "God’s people return from exile. They rebuild the temple and go back to God’s word."),
        "Nehemiah": BookMeta(number: 16, genre: "History", symbol: "square.stack.3d.up", tagline: "Rebuild the walls", about: "Nehemiah prays, then gets to work. The joy of the Lord is their strength."),
        "Esther": BookMeta(number: 17, genre: "History", symbol: "crown", tagline: "For such a time", about: "A young woman becomes queen and bravely speaks up. God uses her to save her whole people."),
        "Job": BookMeta(number: 18, genre: "Poetry", symbol: "cloud.bolt", tagline: "When life falls apart", about: "Job loses almost everything. He asks hard questions, and God meets him in the storm."),
        "Psalms": BookMeta(number: 19, genre: "Poetry", symbol: "music.note", tagline: "Songs and prayers", about: "150 honest songs and prayers. Happy, sad, scared or thankful, there is a psalm for every day."),
        "Proverbs": BookMeta(number: 20, genre: "Poetry", symbol: "lightbulb", tagline: "Wisdom for home", about: "Short, wise sayings for everyday life. How to speak, work, love and raise a family well."),
        "Ecclesiastes": BookMeta(number: 21, genre: "Poetry", symbol: "hourglass", tagline: "A time for everything", about: "Life is short and full of seasons. Real meaning is found in God, not in getting more."),
        "Song of Solomon": BookMeta(number: 22, genre: "Poetry", symbol: "camera.macro", tagline: "A love song", about: "A poem about the love between a husband and wife. Love is a good gift from God."),
        "Isaiah": BookMeta(number: 23, genre: "Prophets", symbol: "sunrise", tagline: "Comfort ye my people", about: "Big promises about a coming Savior. God comforts His people and carries them like a shepherd."),
        "Jeremiah": BookMeta(number: 24, genre: "Prophets", symbol: "drop", tagline: "The weeping prophet", about: "Jeremiah cries for his people. Even in hard times, God still has plans to give them hope."),
        "Lamentations": BookMeta(number: 25, genre: "Prophets", symbol: "sparkles", tagline: "New every morning", about: "Poems of deep sadness. Right in the middle comes hope: God’s mercies are new every morning."),
        "Ezekiel": BookMeta(number: 26, genre: "Prophets", symbol: "eye", tagline: "Dry bones live", about: "Strange visions and a big promise. God will give His people a new heart and new life."),
        "Daniel": BookMeta(number: 27, genre: "Prophets", symbol: "pawprint", tagline: "Faithful far from home", about: "Daniel prays even when it is dangerous. God shuts the lions’ mouths and shows He is in charge."),
        "Hosea": BookMeta(number: 28, genre: "Prophets", symbol: "heart.circle", tagline: "Love that comes after you", about: "Hosea keeps loving a wife who leaves. It is a picture of how God never gives up on us."),
        "Joel": BookMeta(number: 29, genre: "Prophets", symbol: "cloud.rain", tagline: "Return to Me", about: "After hard times, God calls His people back. He promises to pour out His Spirit."),
        "Amos": BookMeta(number: 30, genre: "Prophets", symbol: "ruler", tagline: "Do what is right", about: "A farmer speaks for God. Care for the poor and let goodness flow like a river."),
        "Obadiah": BookMeta(number: 31, genre: "Prophets", symbol: "mountain.2", tagline: "The shortest book", about: "One chapter about pride and justice. God sees, and God makes things right."),
        "Jonah": BookMeta(number: 32, genre: "Prophets", symbol: "fish", tagline: "A second chance", about: "Jonah runs from God and ends up in a big fish. God gives him, and a whole city, another chance."),
        "Micah": BookMeta(number: 33, genre: "Prophets", symbol: "figure.walk", tagline: "Walk humbly", about: "What does God want? Do justly, love mercy, and walk humbly with Him."),
        "Nahum": BookMeta(number: 34, genre: "Prophets", symbol: "bolt", tagline: "God is strong", about: "A warning to a cruel city. The Lord is good, a strong hold in the day of trouble."),
        "Habakkuk": BookMeta(number: 35, genre: "Prophets", symbol: "binoculars", tagline: "Waiting and watching", about: "A prophet asks God why. He learns to wait, and to rejoice even when the fields are empty."),
        "Zephaniah": BookMeta(number: 36, genre: "Prophets", symbol: "music.quarternote.3", tagline: "He sings over you", about: "After warning comes joy. God rejoices over His people with singing."),
        "Haggai": BookMeta(number: 37, genre: "Prophets", symbol: "hammer", tagline: "Build My house", about: "God’s people stopped building His temple. God says: be strong, I am with you."),
        "Zechariah": BookMeta(number: 38, genre: "Prophets", symbol: "seal", tagline: "Your King is coming", about: "Visions of hope. A humble King will come, riding on a donkey."),
        "Malachi": BookMeta(number: 39, genre: "Prophets", symbol: "sun.max", tagline: "The sun will rise", about: "The last book of the Old Testament. God still loves His people, and the Savior is coming."),
        "Matthew": BookMeta(number: 40, genre: "Gospels", symbol: "star", tagline: "The King has come", about: "Jesus is born, teaches on the mountain, and shows what God’s kingdom is like."),
        "Mark": BookMeta(number: 41, genre: "Gospels", symbol: "figure.run", tagline: "Jesus on the move", about: "The shortest Gospel. Jesus heals, teaches and serves, then gives His life for us."),
        "Luke": BookMeta(number: 42, genre: "Gospels", symbol: "gift", tagline: "Good news for all", about: "The Christmas story and more. Jesus cares for the hurting, the poor, and the ones left out."),
        "John": BookMeta(number: 43, genre: "Gospels", symbol: "sparkle", tagline: "The light of the world", about: "Jesus is the Word, the bread of life, and the good shepherd. Believe and have life in Him."),
        "Acts": BookMeta(number: 44, genre: "History", symbol: "wind", tagline: "The church is born", about: "The Holy Spirit comes. The good news about Jesus spreads from city to city."),
        "Romans": BookMeta(number: 45, genre: "Letters", symbol: "door.left.hand.open", tagline: "No condemnation", about: "How we are made right with God through faith. Nothing can separate us from His love."),
        "1 Corinthians": BookMeta(number: 46, genre: "Letters", symbol: "person.2", tagline: "Love is patient", about: "Help for a messy church. Love is patient, love is kind, and love never fails."),
        "2 Corinthians": BookMeta(number: 47, genre: "Letters", symbol: "bandage", tagline: "Strength in weakness", about: "Paul shares his struggles. God’s grace is enough, and His strength shows up when we are weak."),
        "Galatians": BookMeta(number: 48, genre: "Letters", symbol: "tree", tagline: "Free in Christ", about: "We are saved by grace, not by rules. The Spirit grows good fruit in us."),
        "Ephesians": BookMeta(number: 49, genre: "Letters", symbol: "shield.lefthalf.filled", tagline: "Who you are in Christ", about: "You are chosen and loved. Put on God’s armor and stand strong."),
        "Philippians": BookMeta(number: 50, genre: "Letters", symbol: "face.smiling", tagline: "Joy in every season", about: "Paul writes about joy from prison. Do not worry, pray about everything, and find peace."),
        "Colossians": BookMeta(number: 51, genre: "Letters", symbol: "leaf.circle", tagline: "Rooted in Him", about: "Jesus is over all things. Stay rooted in Him and let your heart be thankful."),
        "1 Thessalonians": BookMeta(number: 52, genre: "Letters", symbol: "cloud", tagline: "Hope for tomorrow", about: "Encouragement for a young church. Jesus is coming back, so comfort one another."),
        "2 Thessalonians": BookMeta(number: 53, genre: "Letters", symbol: "clock", tagline: "Keep going", about: "Stand firm and do not grow weary in doing good."),
        "1 Timothy": BookMeta(number: 54, genre: "Letters", symbol: "checkmark.seal", tagline: "A letter to a young leader", about: "Paul teaches Timothy how to lead with faith, love and a clean heart."),
        "2 Timothy": BookMeta(number: 55, genre: "Letters", symbol: "flag.checkered", tagline: "Finish the race", about: "Paul’s last letter. God has not given us a spirit of fear. Keep the faith."),
        "Titus": BookMeta(number: 56, genre: "Letters", symbol: "signpost.right", tagline: "Do good", about: "How to live well and teach others. God’s kindness changes how we live."),
        "Philemon": BookMeta(number: 57, genre: "Letters", symbol: "envelope", tagline: "Forgive and welcome", about: "A short, kind letter asking a friend to forgive and welcome back a runaway."),
        "Hebrews": BookMeta(number: 58, genre: "Letters", symbol: "sailboat", tagline: "Hold fast", about: "Jesus is better than anything before Him. Hope in Him is an anchor for the soul."),
        "James": BookMeta(number: 59, genre: "Letters", symbol: "bubble.left", tagline: "Faith that works", about: "Real faith shows up in what we do and say. Be quick to hear and slow to speak."),
        "1 Peter": BookMeta(number: 60, genre: "Letters", symbol: "diamond", tagline: "Hope in hard times", about: "When life is hard, you are not forgotten. Cast all your care on Him, for He cares for you."),
        "2 Peter": BookMeta(number: 61, genre: "Letters", symbol: "moon.stars", tagline: "Grow in grace", about: "Keep growing in faith. God is patient and keeps His promises."),
        "1 John": BookMeta(number: 62, genre: "Letters", symbol: "heart", tagline: "God is love", about: "How we know we belong to God. God is love, and we love because He first loved us."),
        "2 John": BookMeta(number: 63, genre: "Letters", symbol: "envelope.open", tagline: "Walk in love", about: "A short letter to a dear lady and her children. Walk in truth and love."),
        "3 John": BookMeta(number: 64, genre: "Letters", symbol: "house", tagline: "Welcome others", about: "A short note of thanks for a friend who opens his home to others."),
        "Jude": BookMeta(number: 65, genre: "Letters", symbol: "shield", tagline: "Keep yourself in God’s love", about: "A short letter to hold on to the faith. God is able to keep you from falling."),
        "Revelation": BookMeta(number: 66, genre: "Prophecy", symbol: "rainbow", tagline: "All things new", about: "Visions of the end of the story. Jesus wins, and God will wipe away every tear."),
    ]

    static let palettes: [String: GenrePalette] = [
        "Law": GenrePalette(light: ("#F3DCC9", "#FAEDE2", "#A5543B"), deep: ("#A5543B", "#8A4430", "#FBE3CF")),
        "History": GenrePalette(light: ("#DDE5D2", "#EFF3E9", "#5E7359"), deep: ("#5E7359", "#4B5E47", "#E8EEDD")),
        "Poetry": GenrePalette(light: ("#F4E2BE", "#FBF1DC", "#B07A2A"), deep: ("#C08A3E", "#A0702C", "#FFF0D2")),
        "Prophets": GenrePalette(light: ("#F1D6CC", "#FAEAE5", "#8A4430"), deep: ("#7E3F2B", "#62311F", "#F6D5C8")),
        "Gospels": GenrePalette(light: ("#F8D8C0", "#FDEDE0", "#A5543B"), deep: ("#4A3530", "#33241F", "#F6C98E")),
        "Letters": GenrePalette(light: ("#ECE3C8", "#F7F2E2", "#7A6A2E"), deep: ("#6F6233", "#584D25", "#F2EBCF")),
        "Prophecy": GenrePalette(light: ("#4A3530", "#33241F", "#F6C98E"), deep: ("#4A3530", "#33241F", "#F6C98E")),
    ]

    static func info(for book: BibleBook) -> BookInfo {
        let meta = catalog[book.name] ?? BookMeta(number: 0, genre: book.testament == "New" ? "Letters" : "History",
                                                   symbol: "book", tagline: "\(book.chapterCount) chapters", about: "")
        let p = palettes[meta.genre] ?? palettes["History"]!
        // Every third book gets the deep version so the shelf has rhythm
        let deep = meta.genre == "Prophecy" || meta.number % 3 == 2
        let c = deep ? p.deep : p.light
        return BookInfo(meta: meta,
                        top: Color(hex: c.0), bottom: Color(hex: c.1), glyph: Color(hex: c.2),
                        title: deep ? Color(hex: "#FBF6EF") : Color(hex: "#2B2320"),
                        small: deep ? Color(hex: "#FBF6EF").opacity(0.7) : Color(hex: "#2B2320").opacity(0.55),
                        isDeep: deep)
    }

    /// The color used for chapter numbers and progress on the book page.
    var accent: Color {
        switch meta.genre {
        case "History": return .mlSageDeep
        case "Poetry": return Color.dn("#B07A2A", "#E0B067")
        case "Letters": return Color.dn("#7A6A2E", "#D6C27E")
        case "Prophets": return Color.dn("#8A4430", "#E9A184")
        default: return .mlClay
        }
    }

    /// Soft wash used behind the top of the book page.
    var wash: Color {
        let p = BookInfo.palettes[meta.genre] ?? BookInfo.palettes["History"]!
        return Color.dn(meta.genre == "Prophecy" ? "#EAD9C9" : p.light.0, "#33251F")
    }
}

// MARK: - Book cover

struct BookCover: View {
    let book: BibleBook
    var width: CGFloat = 132
    var height: CGFloat = 178
    var subtitle: String? = nil
    var big: Bool = false
    var showsTitle: Bool = true
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        let info = BookInfo.info(for: book)
        let shape = UnevenRoundedRectangle(topLeadingRadius: 5, bottomLeadingRadius: 5,
                                           bottomTrailingRadius: width * 0.11, topTrailingRadius: width * 0.11,
                                           style: .continuous)
        ZStack(alignment: .topLeading) {
            LinearGradient(colors: [info.top, info.bottom], startPoint: .topLeading, endPoint: .bottomTrailing)

            // The big symbol, top right
            Image(systemName: info.meta.symbol)
                .font(.system(size: width * 0.5, weight: .ultraLight))
                .symbolRenderingMode(.hierarchical)
                .foregroundStyle(info.glyph)
                .frame(width: width * 0.74, height: width * 0.74)
                .position(x: width * 0.6, y: height * 0.1 + width * 0.37)

            PaperGrain()
                .opacity(info.isDeep ? 0.5 : 0.8)
                .blendMode(.multiply)

            // Spine
            HStack(spacing: 0) {
                Rectangle().fill(Color.black.opacity(0.07)).frame(width: 5)
                Rectangle().fill(Color.white.opacity(0.18)).frame(width: 2)
                Spacer()
            }

            if showsTitle {
                Text(String(format: "%02d", info.meta.number))
                    .font(.system(size: big ? 10 : 9, weight: .bold))
                    .tracking(1.4)
                    .foregroundColor(info.small)
                    .padding(.leading, 13)
                    .padding(.top, 11)

                VStack(alignment: .leading, spacing: 3) {
                    Spacer()
                    Text((subtitle ?? info.meta.genre).uppercased())
                        .font(.system(size: big ? 9.5 : 8.5, weight: .bold))
                        .tracking(1.3)
                        .foregroundColor(info.small)
                        .lineLimit(1)
                    Text(book.name)
                        .font(.mlSerif(big ? 25 : (width > 110 ? 21 : 16)))
                        .foregroundColor(info.title)
                        .lineLimit(2)
                        .minimumScaleFactor(0.7)
                }
                .padding(.leading, 13)
                .padding(.trailing, 8)
                .padding(.bottom, 12)
            }
        }
        .frame(width: width, height: height)
        .overlay(Color.black.opacity(scheme == .dark ? 0.18 : 0))   // a little dimmer at night
        .clipShape(shape)
        .shadow(color: Color(hex: "#6B3C28").opacity(0.22), radius: 14, y: 12)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(book.name)
    }
}

// MARK: - First line of each chapter (for the book page)

final class BookText {
    static let shared = BookText()
    private var cache: [String: [String]] = [:]
    private let lock = NSLock()

    /// First verse of every chapter in a book. Reads the book's JSON once.
    func firstLines(_ bookName: String) -> [String] {
        lock.lock(); if let c = cache[bookName] { lock.unlock(); return c }; lock.unlock()
        let file = bookName.replacingOccurrences(of: " ", with: "")
        guard let url = Bundle.main.url(forResource: file, withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let root = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let chapters = root["chapters"] as? [[String: Any]] else { return [] }
        let lines = chapters.map { ch -> String in
            let verses = ch["verses"] as? [[String: Any]] ?? []
            return (verses.first?["text"] as? String ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        }
        lock.lock(); cache[bookName] = lines; lock.unlock()
        return lines
    }
}

// MARK: - Where she stopped reading

enum ReadingPosition {
    static let bookKey = "lastReadBook"
    static let chapterKey = "lastReadChapter"

    static let readKey = "readChapters"

    static func save(book: String, chapter: Int) {
        UserDefaults.standard.set(book, forKey: bookKey)
        UserDefaults.standard.set(chapter, forKey: chapterKey)
        var read = Set(UserDefaults.standard.stringArray(forKey: readKey) ?? [])
        read.insert("\(book)|\(chapter)")
        UserDefaults.standard.set(Array(read), forKey: readKey)
    }

    static func readChapters(in book: String) -> Set<Int> {
        let all = UserDefaults.standard.stringArray(forKey: readKey) ?? []
        return Set(all.compactMap { item in
            let parts = item.split(separator: "|")
            return parts.count == 2 && parts[0] == book ? Int(parts[1]) : nil
        })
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
