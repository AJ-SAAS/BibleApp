//
//  GuidanceSearch.swift
//  Bible for Moms
//
//  The brain behind "What are you carrying today?":
//  matching her words to a topic, spotting crisis words, the 3-a-day
//  free limit, and remembering what she has brought to God.
//  Everything stays on her phone.
//

import Foundation
import SwiftUI

// MARK: - Matching

enum GuidanceEngine {

    enum Crisis { case selfHarm, beingHurt }

    /// Words that skip search and go straight to help. Never limited, never paywalled.
    private static let selfHarmWords = [
        "kill myself", "killing myself", "suicide", "suicidal", "end my life", "end it all", "want to die",
        "wanna die", "don't want to live", "dont want to live", "don't want to be here", "hurt myself",
        "hurting myself", "self harm", "self-harm", "cut myself", "cutting myself", "no reason to live",
        "better off without me", "better off dead", "overdose", "hurt my baby", "hurt my child", "harm my baby"
    ]
    private static let beingHurtWords = [
        "hits me", "hit me", "beats me", "beat me", "abuse", "abusive", "abused", "he hurts me",
        "afraid of my husband", "afraid of him", "threatens me", "choked me", "not safe at home"
    ]

    static func normalize(_ text: String) -> String {
        text.lowercased()
            .replacingOccurrences(of: "’", with: "'")
            .replacingOccurrences(of: "\n", with: " ")
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }

    static func crisis(in text: String) -> Crisis? {
        let t = normalize(text)
        if selfHarmWords.contains(where: { t.contains($0) }) { return .selfHarm }
        if beingHurtWords.contains(where: { t.contains($0) }) { return .beingHurt }
        return nil
    }

    /// Topics ranked by how well they match. Empty when nothing fits.
    static func match(_ text: String) -> [GuidanceTopic] {
        let t = " " + normalize(text) + " "
        guard t.trimmingCharacters(in: .whitespaces).count >= 2 else { return [] }
        var scored: [(GuidanceTopic, Int)] = []
        for topic in GuidanceTopics.all {
            var score = 0
            for k in topic.keywords where t.contains(k) {
                // Longer phrases are stronger signals; whole words beat parts of words
                score += k.count + (t.contains(" \(k)") ? 4 : 0)
            }
            if normalize(topic.title).contains(normalize(text)) { score += 6 }
            if score > 0 { scored.append((topic, score)) }
        }
        return scored.sorted { $0.1 > $1.1 }.map(\.0)
    }

    /// The best topic for what she typed, or the gentle general one.
    static func best(_ text: String) -> GuidanceTopic {
        match(text).first ?? GuidanceTopics.general
    }

    static func topic(id: String) -> GuidanceTopic? {
        id == GuidanceTopics.general.id ? GuidanceTopics.general : GuidanceTopics.topic(id)
    }
}

// MARK: - Loading the exact KJV words

enum VerseText {
    private static var cache: [String: String] = [:]

    /// The exact words from the app's KJV Bible files.
    static func text(_ ref: VerseRef) -> String {
        if let c = cache[ref.label] { return c }
        guard let verses = BibleLoader.shared.loadChapter(bookName: ref.book, chapter: ref.chapter) else { return "" }
        let text = verses
            .filter { $0.verse >= ref.from && $0.verse <= ref.to }
            .sorted { $0.verse < $1.verse }
            .map { $0.text.trimmingCharacters(in: .whitespacesAndNewlines) }
            .joined(separator: " ")
        cache[ref.label] = text
        return text
    }
}

// MARK: - History and the free limit

struct SearchEntry: Codable, Identifiable, Hashable {
    var id = UUID()
    let text: String
    let topicID: String
    let date: Date
}

@MainActor
final class SearchStore: ObservableObject {
    static let shared = SearchStore()

    static let freePerDay = 3

    private let defaults = UserDefaults.standard
    private enum Key {
        static let history = "guidanceSearchHistory"
        static let countDay = "guidanceSearchCountDay"
        static let count = "guidanceSearchCount"
        static let checkInDay = "guidanceCheckInAnsweredDay"
    }

    @Published private(set) var history: [SearchEntry] = []
    @Published private(set) var usedToday = 0
    @Published private(set) var checkInAnsweredToday = false

    private init() {
        if let data = defaults.data(forKey: Key.history),
           let list = try? JSONDecoder().decode([SearchEntry].self, from: data) {
            history = list
        }
        refreshDay()
    }

    private static func dayKey(_ d: Date = Date()) -> String {
        let f = DateFormatter()
        f.calendar = Calendar(identifier: .gregorian)
        f.dateFormat = "yyyy-MM-dd"
        return f.string(from: d)
    }

    /// Resets the count each morning.
    func refreshDay() {
        let today = Self.dayKey()
        if defaults.string(forKey: Key.countDay) != today {
            defaults.set(today, forKey: Key.countDay)
            defaults.set(0, forKey: Key.count)
        }
        usedToday = defaults.integer(forKey: Key.count)
        checkInAnsweredToday = defaults.string(forKey: Key.checkInDay) == today
    }

    func leftToday(isPremium: Bool) -> Int? {
        isPremium ? nil : max(0, Self.freePerDay - usedToday)
    }

    /// True when this search should be shown in full.
    func canSearch(isPremium: Bool) -> Bool {
        refreshDay()
        return isPremium || usedToday < Self.freePerDay
    }

    /// Call once per new search that was shown in full.
    func countSearch() {
        refreshDay()
        usedToday += 1
        defaults.set(usedToday, forKey: Key.count)
    }

    func remember(_ text: String, topic: GuidanceTopic) {
        let clean = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !clean.isEmpty else { return }
        history.removeAll { $0.text.lowercased() == clean.lowercased() }
        history.insert(SearchEntry(text: clean, topicID: topic.id, date: Date()), at: 0)
        if history.count > 30 { history = Array(history.prefix(30)) }
        if let data = try? JSONEncoder().encode(history) { defaults.set(data, forKey: Key.history) }
    }

    func clearHistory() {
        history = []
        defaults.removeObject(forKey: Key.history)
    }

    /// Her most recent search from yesterday, for the next-morning card.
    var yesterdayEntry: SearchEntry? {
        guard !checkInAnsweredToday,
              let y = Calendar.current.date(byAdding: .day, value: -1, to: Date()) else { return nil }
        let key = Self.dayKey(y)
        return history.first { Self.dayKey($0.date) == key }
    }

    func answerCheckIn() {
        defaults.set(Self.dayKey(), forKey: Key.checkInDay)
        checkInAnsweredToday = true
    }

    /// "Yesterday", "Monday", or a short date.
    static func when(_ date: Date) -> String {
        let cal = Calendar.current
        if cal.isDateInToday(date) { return "Today" }
        if cal.isDateInYesterday(date) { return "Yesterday" }
        if let days = cal.dateComponents([.day], from: date, to: Date()).day, days < 7 {
            return date.formatted(.dateTime.weekday(.wide))
        }
        return date.formatted(.dateTime.month(.abbreviated).day())
    }
}
