//
//  OnboardingAnswers.swift
//  Bible for Moms
//
//  Stores every onboarding answer in UserDefaults and turns the answers
//  into the personal bits: her name, reminder time, first verse, plan title.
//

import SwiftUI

enum OBKey {
    static let name      = "UserFirstName"
    static let season    = "UserMotherhoodStage"
    static let support   = "UserSupport"        // multi
    static let days      = "UserDays"
    static let heart     = "UserHeart"          // multi
    static let connect   = "UserConnect"        // multi
    static let obstacles = "UserObstacles"      // multi
    static let minutes   = "UserDailyMinutes"
    static let quietTime = "UserQuietTime"
    static let goal      = "UserStreakGoal"
    static let cares     = "UserGodCares"
    static let faithWalk = "UserFaithWalk"
    static let moreOf    = "UserMoreOf"         // multi
    static let practice  = "UserPractice"       // multi
    static let theme     = "UserVerseTheme"
}

struct OBVerse {
    let text: String
    let reference: String
    let category: String
}

@MainActor
final class OnboardingAnswers: ObservableObject {

    private let defaults = UserDefaults.standard

    @Published var firstName: String {
        didSet { defaults.set(firstName, forKey: OBKey.name) }
    }
    @Published private(set) var single: [String: String] = [:]
    @Published private(set) var multi: [String: [String]] = [:]

    private static let singleKeys = [OBKey.season, OBKey.days, OBKey.minutes, OBKey.quietTime,
                                     OBKey.goal, OBKey.cares, OBKey.faithWalk, OBKey.theme]
    private static let multiKeys = [OBKey.heart, OBKey.support, OBKey.connect, OBKey.obstacles, OBKey.moreOf, OBKey.practice]

    init() {
        firstName = UserDefaults.standard.string(forKey: OBKey.name) ?? ""
        for key in Self.singleKeys {
            if let v = defaults.string(forKey: key) { single[key] = v }
        }
        for key in Self.multiKeys {
            if let v = defaults.stringArray(forKey: key) { multi[key] = v }
        }
    }

    // MARK: Read / write

    func value(_ key: String) -> String? { single[key] }
    func values(_ key: String) -> [String] { multi[key] ?? [] }

    func isSelected(_ key: String, _ option: String, multi isMulti: Bool) -> Bool {
        isMulti ? values(key).contains(option) : value(key) == option
    }

    func setSingle(_ key: String, _ option: String) {
        single[key] = option
        defaults.set(option, forKey: key)
    }

    func toggle(_ key: String, _ option: String) {
        var list = values(key)
        if let i = list.firstIndex(of: option) { list.remove(at: i) } else { list.append(option) }
        multi[key] = list
        defaults.set(list, forKey: key)
    }

    // MARK: Name

    var trimmedName: String { firstName.trimmingCharacters(in: .whitespacesAndNewlines) }
    /// ", Sarah" or ""
    var commaName: String { trimmedName.isEmpty ? "" : ", \(trimmedName)" }

    // MARK: Season

    var seasonPhrase: String {
        switch value(OBKey.season) {
        case "Hoping for a baby": return "For moms waiting and praying"
        case "Expecting": return "For moms expecting a little one"
        case "New baby": return "For moms in the newborn season"
        case "Little ones": return "For moms of little ones"
        case "Big kids and teens": return "For moms of big kids and teens"
        default: return "For every season of motherhood"
        }
    }

    var littleOnes: String {
        switch value(OBKey.season) {
        case "Hoping for a baby": return "the child I'm praying for"
        case "Expecting", "New baby": return "my little one"
        default: return "my children"
        }
    }

    // MARK: Heart note (shown under the feelings question)

    var heartNote: String? {
        let heart = values(OBKey.heart)
        guard !heart.isEmpty else { return nil }
        if heart.contains("Overwhelmed") || heart.contains("Running on empty") {
            let when: String
            switch value(OBKey.season) {
            case "New baby": when = " with a new baby"
            case "Expecting": when = " while you're expecting"
            case "Little ones": when = " with little ones"
            default: when = ""
            }
            return "Tired and stretched thin is so normal\(when). You don't have to hold it all by yourself."
        }
        if heart.contains("Anxious") || heart.contains("Worried for my kids") {
            return "You can bring every worry to God. He cares for you and for them."
        }
        if heart.contains("Lonely") || heart.contains("Far from God")
            || values(OBKey.support).contains("Mostly just me and God right now") {
            return "You are not alone here. God is closer than you think."
        }
        if heart.contains("Mom guilt") {
            return "You are a good mom. His mercies are new every morning, and so is your grace."
        }
        return "Whatever you're carrying, God sees you. You're in the right place."
    }

    // MARK: Time

    var minutesLabel: String {
        switch value(OBKey.minutes) {
        case "3 minutes": return "3 min"
        case "10 minutes": return "10 min"
        case "20 minutes": return "20 min"
        default: return "5 min"
        }
    }

    var reminderHourMinute: (hour: Int, minute: Int) {
        switch value(OBKey.quietTime) {
        case "Early morning": return (7, 0)
        case "Nap time": return (13, 0)
        case "After bedtime": return (20, 30)
        default: return (9, 0)
        }
    }

    var reminderTimeLabel: String {
        var c = DateComponents()
        c.hour = reminderHourMinute.hour
        c.minute = reminderHourMinute.minute
        let date = Calendar.current.date(from: c) ?? Date()
        return date.formatted(date: .omitted, time: .shortened)
    }

    var reminderIsEvening: Bool { reminderHourMinute.hour >= 17 }

    var goalDays: Int {
        switch value(OBKey.goal) {
        case "3 days in a row": return 3
        case "30 days in a row": return 30
        default: return 7
        }
    }

    // MARK: Focus word (paywall headline + plan title)

    static func focusWord(from moreOf: [String]) -> String {
        let map: [String: String] = [
            "Peace": "peace", "Patience": "patience", "Restful nights": "rest", "Joy": "joy",
            "Strength": "strength", "Hope": "hope", "Trust in God": "trust", "Gratitude": "gratitude",
            "Confidence as a mom": "confidence", "A stronger marriage": "love", "Courage": "courage",
            "Gentleness": "gentleness", "Raising kids in faith": "faith", "A closer walk with God": "faith"
        ]
        for item in moreOf { if let w = map[item] { return w } }
        return "peace"
    }

    var focusWord: String { Self.focusWord(from: values(OBKey.moreOf)) }

    /// Benefits shown on the paywall. The second one uses what she wants more of.
    var paywallBenefits: [String] {
        let word = focusWord == "faith" ? "peace" : focusWord
        return ["Feel closer to God", "More \(word) each day", "Strength for the hard days", "Words when you can't pray"]
    }
    var journeyTitle: String { "30 Days of \(focusWord.capitalized)" }

    /// For screens outside onboarding (like the paywall opened from a locked journey).
    static var storedFocusWord: String {
        focusWord(from: UserDefaults.standard.stringArray(forKey: OBKey.moreOf) ?? [])
    }
    static var storedCommaName: String {
        let n = (UserDefaults.standard.string(forKey: OBKey.name) ?? "").trimmingCharacters(in: .whitespaces)
        return n.isEmpty ? "" : ", \(n)"
    }

    // MARK: First verse (all KJV)

    var firstVerse: OBVerse {
        let heart = values(OBKey.heart)
        let pick = ["Overwhelmed", "Running on empty", "Anxious", "Worried for my kids", "Mom guilt",
                    "Lonely", "Far from God", "Hopeful", "Grateful"].first { heart.contains($0) }
        switch pick {
        case "Overwhelmed":
            return OBVerse(text: "Thou wilt keep him in perfect peace, whose mind is stayed on thee: because he trusteth in thee.",
                           reference: "Isaiah 26:3", category: "Overwhelmed")
        case "Running on empty":
            return OBVerse(text: "He giveth power to the faint; and to them that have no might he increaseth strength.",
                           reference: "Isaiah 40:29", category: "Weariness")
        case "Anxious":
            return OBVerse(text: "Be careful for nothing; but in every thing by prayer and supplication with thanksgiving let your requests be made known unto God.",
                           reference: "Philippians 4:6", category: "Worry")
        case "Worried for my kids":
            return OBVerse(text: "And all thy children shall be taught of the LORD; and great shall be the peace of thy children.",
                           reference: "Isaiah 54:13", category: "Worry")
        case "Mom guilt":
            return OBVerse(text: "It is of the LORD's mercies that we are not consumed, because his compassions fail not. They are new every morning: great is thy faithfulness.",
                           reference: "Lamentations 3:22-23", category: "Mom Guilt")
        case "Lonely":
            return OBVerse(text: "And the LORD, he it is that doth go before thee; he will be with thee, he will not fail thee, neither forsake thee: fear not, neither be dismayed.",
                           reference: "Deuteronomy 31:8", category: "Encouragement")
        case "Far from God":
            return OBVerse(text: "Draw nigh to God, and he will draw nigh to you.",
                           reference: "James 4:8", category: "Faith")
        case "Hopeful":
            return OBVerse(text: "For I know the thoughts that I think toward you, saith the LORD, thoughts of peace, and not of evil, to give you an expected end.",
                           reference: "Jeremiah 29:11", category: "Hope")
        case "Grateful":
            return OBVerse(text: "O give thanks unto the LORD, for he is good: for his mercy endureth for ever.",
                           reference: "Psalm 107:1", category: "Joy")
        default:
            return OBVerse(text: "Be still, and know that I am God.", reference: "Psalm 46:10", category: "Peace")
        }
    }

    var firstPrayer: String {
        let heart = values(OBKey.heart)
        let time = reminderIsEvening ? "tonight" : "today"
        if heart.contains("Anxious") || heart.contains("Worried for my kids") {
            return "Lord, I give You every worry I'm holding. Watch over \(littleOnes) and quiet my heart \(time). Amen."
        }
        if heart.contains("Lonely") || heart.contains("Far from God") || heart.contains("Mom guilt") {
            return "Lord, thank You that You never leave me. Draw me close \(time), and help me rest in Your grace. Amen."
        }
        if heart.contains("Hopeful") || heart.contains("Grateful") {
            return "Lord, thank You for every good gift, and for \(littleOnes). Fill my heart with Your joy \(time). Amen."
        }
        return "Lord, I am tired. Hold my heart and \(littleOnes) \(time). Give me Your peace. Amen."
    }
}
