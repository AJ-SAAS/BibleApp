//
//  JourneyStore.swift
//  Bible for Moms
//
//  One place that knows: which journey she is on, which day is next,
//  what she has done today, and her streak (with one grace day a week).
//

import Foundation
import SwiftUI
import Combine

@MainActor
final class JourneyStore: ObservableObject {
    static let shared = JourneyStore()

    private let defaults = UserDefaults.standard
    private let progress = JourneyProgressManager.shared

    private enum Key {
        static let journeyID = "currentJourneyID"
        static let activity = "activityDates"          // [yyyy-MM-dd] days she finished her journey day
        static let verseDone = "verseDoneDate"          // yyyy-MM-dd
        static let actionDone = "actionDoneDate"        // yyyy-MM-dd
        static let lastSeen = "lastOpenedDate"          // yyyy-MM-dd
    }

    @Published private(set) var journeyID: String
    @Published private(set) var journey: Journey?
    @Published private(set) var days: [JourneyDay] = []
    @Published private(set) var activity: Set<String>
    @Published private(set) var verseDoneToday = false
    @Published private(set) var actionDoneToday = false

    private init() {
        let stored = UserDefaults.standard.string(forKey: Key.journeyID)
        journeyID = stored ?? JourneyStore.journeyID(for: UserDefaults.standard.stringArray(forKey: OBKey.moreOf) ?? [])
        activity = Set(UserDefaults.standard.stringArray(forKey: Key.activity) ?? [])
        load()
        refreshToday()
    }

    // MARK: - Which journey

    /// Maps her onboarding answer ("more of…") to a real journey file.
    static func journeyID(for moreOf: [String]) -> String {
        let map: [String: String] = [
            "Peace": "peace_moms", "Patience": "peace_moms", "Gentleness": "peace_moms",
            "Restful nights": "rest_moms",
            "Joy": "joy_moms", "Gratitude": "joy_moms",
            "Strength": "courage_moms", "Courage": "courage_moms",
            "Hope": "hope_moms",
            "Trust in God": "faith_moms", "A closer walk with God": "faith_moms",
            "Confidence as a mom": "assurance_moms",
            "A stronger marriage": "family_moms",
            "Raising kids in faith": "children_moms"
        ]
        for answer in moreOf { if let id = map[answer] { return id } }
        return "peace_moms"
    }

    func switchJourney(to id: String) {
        journeyID = id
        defaults.set(id, forKey: Key.journeyID)
        load()
    }

    private func load() {
        journey = JourneyService.shared.loadJourneys().first { $0.id == journeyID }
        days = JourneyService.shared.loadJourneyDays(for: journeyID).sorted { $0.dayNumber < $1.dayNumber }
    }

    var journeyTitle: String { journey?.title ?? "Your journey" }
    var totalDays: Int { max(journey?.durationDays ?? days.count, 1) }
    var completedCount: Int { progress.completedCount(journeyID: journeyID) }
    var isJourneyFinished: Bool { completedCount >= totalDays }

    // MARK: - Today

    /// The day to show on Today. If she already finished a day today, keep showing that one (done).
    var todaysDay: JourneyDay? {
        if didJourneyToday, let last = lastCompletedDay { return last }
        return nextDay
    }

    var nextDay: JourneyDay? {
        days.first { !progress.isCompleted(journeyID: journeyID, day: $0.dayNumber) } ?? days.last
    }

    private var lastCompletedDay: JourneyDay? {
        days.last { progress.isCompleted(journeyID: journeyID, day: $0.dayNumber) }
    }

    var didJourneyToday: Bool { activity.contains(Self.key(Date())) }
    var allDoneToday: Bool { didJourneyToday && verseDoneToday && actionDoneToday }

    func markVerseDone() {
        defaults.set(Self.key(Date()), forKey: Key.verseDone)
        refreshToday()
    }

    func markActionDone() {
        defaults.set(Self.key(Date()), forKey: Key.actionDone)
        refreshToday()
    }

    func completeDay(_ day: JourneyDay) {
        progress.markComplete(journeyID: day.journeyID, day: day.dayNumber)
        activity.insert(Self.key(Date()))
        defaults.set(Array(activity), forKey: Key.activity)
        objectWillChange.send()
        // She's done for today: skip tonight's reminder and move the next ones along
        Task { await Reminders.refresh() }
    }

    func refreshToday() {
        let today = Self.key(Date())
        verseDoneToday = defaults.string(forKey: Key.verseDone) == today
        actionDoneToday = defaults.string(forKey: Key.actionDone) == today
    }

    /// True the first time she opens the app after missing yesterday (and she has a streak worth saving).
    func consumeWelcomeBack() -> Bool {
        let today = Self.key(Date())
        let last = defaults.string(forKey: Key.lastSeen)
        defaults.set(today, forKey: Key.lastSeen)
        guard last != today, !activity.isEmpty, !didJourneyToday else { return false }
        let yesterday = Self.key(Calendar.current.date(byAdding: .day, value: -1, to: Date())!)
        return !activity.contains(yesterday)
    }

    // MARK: - Streak with grace days

    /// Consecutive days with God. One missed day per 7 days is forgiven (a grace day).
    var streak: Int {
        let cal = Calendar.current
        var date = didJourneyToday ? Date() : cal.date(byAdding: .day, value: -1, to: Date())!
        var count = 0
        var graceDates: [Date] = []
        while true {
            if activity.contains(Self.key(date)) {
                count += 1
            } else {
                let recentGrace = graceDates.contains { abs(cal.dateComponents([.day], from: $0, to: date).day ?? 99) < 7 }
                // A grace day only bridges a gap if the day before it was done
                let before = cal.date(byAdding: .day, value: -1, to: date)!
                if !recentGrace && activity.contains(Self.key(before)) {
                    graceDates.append(date)
                } else {
                    break
                }
            }
            date = cal.date(byAdding: .day, value: -1, to: date)!
            if count > 3650 { break }
        }
        return count
    }

    enum Dot { case done, grace, today, missed, future }

    /// Monday to Sunday of this week.
    var week: [(label: String, dot: Dot)] {
        var cal = Calendar.current
        cal.firstWeekday = 2
        let today = cal.startOfDay(for: Date())
        let start = cal.dateInterval(of: .weekOfYear, for: today)?.start ?? today
        let f = DateFormatter()
        f.dateFormat = "EEEEE"
        var graceUsed = false
        return (0..<7).map { i in
            let d = cal.date(byAdding: .day, value: i, to: start)!
            let label = f.string(from: d)
            if activity.contains(Self.key(d)) { return (label, .done) }
            if d == today { return (label, .today) }
            if d > today { return (label, .future) }
            let before = cal.date(byAdding: .day, value: -1, to: d)!
            if !graceUsed && activity.contains(Self.key(before)) { graceUsed = true; return (label, .grace) }
            return (label, .missed)
        }
    }

    var graceDayUsedThisWeek: Bool { week.contains { $0.dot == .grace } }

    var totalQuietTimes: Int { activity.count }

    // MARK: - Helpers

    static func key(_ date: Date) -> String {
        let f = DateFormatter()
        f.calendar = Calendar(identifier: .gregorian)
        f.dateFormat = "yyyy-MM-dd"
        return f.string(from: date)
    }
}

// MARK: - A verse for each day of the month (KJV)

enum DailyVerse {
    static let all: [(text: String, reference: String)] = [
        ("Be still, and know that I am God: I will be exalted among the heathen, I will be exalted in the earth.", "Psalm 46:10"),
        ("It is of the LORD’s mercies that we are not consumed, because his compassions fail not. They are new every morning: great is thy faithfulness.", "Lamentations 3:22-23"),
        ("But they that wait upon the LORD shall renew their strength; they shall mount up with wings as eagles; they shall run, and not be weary; and they shall walk, and not faint.", "Isaiah 40:31"),
        ("The LORD is my shepherd; I shall not want.", "Psalm 23:1"),
        ("I can do all things through Christ which strengtheneth me.", "Philippians 4:13"),
        ("Trust in the LORD with all thine heart; and lean not unto thine own understanding.", "Proverbs 3:5"),
        ("Come unto me, all ye that labour and are heavy laden, and I will give you rest.", "Matthew 11:28"),
        ("This is the day which the LORD hath made; we will rejoice and be glad in it.", "Psalm 118:24"),
        ("Fear thou not; for I am with thee: be not dismayed; for I am thy God: I will strengthen thee; yea, I will help thee; yea, I will uphold thee with the right hand of my righteousness.", "Isaiah 41:10"),
        ("The LORD is nigh unto them that are of a broken heart; and saveth such as be of a contrite spirit.", "Psalm 34:18"),
        ("And we know that all things work together for good to them that love God, to them who are the called according to his purpose.", "Romans 8:28"),
        ("Have not I commanded thee? Be strong and of a good courage; be not afraid, neither be thou dismayed: for the LORD thy God is with thee whithersoever thou goest.", "Joshua 1:9"),
        ("My help cometh from the LORD, which made heaven and earth.", "Psalm 121:2"),
        ("And he said unto me, My grace is sufficient for thee: for my strength is made perfect in weakness.", "2 Corinthians 12:9"),
        ("The LORD thy God in the midst of thee is mighty; he will save, he will rejoice over thee with joy; he will rest in his love, he will joy over thee with singing.", "Zephaniah 3:17"),
        ("What time I am afraid, I will trust in thee.", "Psalm 56:3"),
        ("Thou wilt keep him in perfect peace, whose mind is stayed on thee: because he trusteth in thee.", "Isaiah 26:3"),
        ("Weeping may endure for a night, but joy cometh in the morning.", "Psalm 30:5"),
        ("The joy of the LORD is your strength.", "Nehemiah 8:10"),
        ("Casting all your care upon him; for he careth for you.", "1 Peter 5:7"),
        ("Lo, children are an heritage of the LORD: and the fruit of the womb is his reward.", "Psalm 127:3"),
        ("Peace I leave with you, my peace I give unto you: not as the world giveth, give I unto you. Let not your heart be troubled, neither let it be afraid.", "John 14:27"),
        ("Thou wilt shew me the path of life: in thy presence is fulness of joy; at thy right hand there are pleasures for evermore.", "Psalm 16:11"),
        ("I will never leave thee, nor forsake thee.", "Hebrews 13:5"),
        ("I will both lay me down in peace, and sleep: for thou, LORD, only makest me dwell in safety.", "Psalm 4:8"),
        ("And the peace of God, which passeth all understanding, shall keep your hearts and minds through Christ Jesus.", "Philippians 4:7"),
        ("For he shall give his angels charge over thee, to keep thee in all thy ways.", "Psalm 91:11"),
        ("And let us not be weary in well doing: for in due season we shall reap, if we faint not.", "Galatians 6:9"),
        ("Commit thy way unto the LORD; trust also in him; and he shall bring it to pass.", "Psalm 37:5"),
        ("The LORD bless thee, and keep thee: The LORD make his face shine upon thee, and be gracious unto thee: The LORD lift up his countenance upon thee, and give thee peace.", "Numbers 6:24-26"),
        ("And the LORD, he it is that doth go before thee; he will be with thee, he will not fail thee, neither forsake thee: fear not, neither be dismayed.", "Deuteronomy 31:8")
    ]

    static var today: (text: String, reference: String) {
        let d = Calendar.current.component(.day, from: Date())
        return all[(d - 1) % all.count]
    }

    /// A short first line for small spaces.
    static func short(_ text: String) -> String {
        if let r = text.range(of: ":") ?? text.range(of: ";") { return String(text[..<r.lowerBound]) + "." }
        return text
    }
}
