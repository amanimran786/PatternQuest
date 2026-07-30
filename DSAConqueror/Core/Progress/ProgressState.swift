//
//  ProgressState.swift
//  DSAConqueror
//
//  Scoring, mastery, streaks and the spaced-repetition queue.
//
//  Days are passed in as "days since reference" integers rather than read from
//  the clock, so every rule here is a pure function the tests can drive across
//  arbitrary calendars without waiting or stubbing dates.
//

import Foundation

// MARK: - Per-lesson record

struct LessonRecord: Codable, Equatable, Sendable {
    var bestScore: Int
    var attempts: Int
    var lastCompletedDay: Int?
    /// Leitner box; higher means seen correctly more often and scheduled
    /// further out.
    var box: Int

    init(bestScore: Int = 0, attempts: Int = 0, lastCompletedDay: Int? = nil, box: Int = 0) {
        self.bestScore = bestScore
        self.attempts = attempts
        self.lastCompletedDay = lastCompletedDay
        self.box = box
    }
}

// MARK: - Progress

struct ProgressState: Codable, Equatable, Sendable {

    /// Bumped when the stored shape changes; a mismatch is treated as no data
    /// rather than crashing or silently misreading old records.
    static let schemaVersion = 2

    /// Minimum score that counts as clearing a lesson.
    static let passingScore = 60

    /// Days until a lesson in each box comes back around.
    static let boxIntervals = [1, 2, 4, 8, 16]

    private(set) var version: Int
    private(set) var records: [String: LessonRecord]
    /// Days on which at least one lesson was completed.
    private(set) var activeDays: Set<Int>

    init(
        records: [String: LessonRecord] = [:],
        activeDays: Set<Int> = []
    ) {
        self.version = Self.schemaVersion
        self.records = records
        self.activeDays = activeDays
    }

    // MARK: Reading

    func record(for lessonID: String) -> LessonRecord {
        records[lessonID] ?? LessonRecord()
    }

    func bestScore(for lessonID: String) -> Int {
        record(for: lessonID).bestScore
    }

    func hasPassed(_ lessonID: String) -> Bool {
        bestScore(for: lessonID) >= Self.passingScore
    }

    func hasAttempted(_ lessonID: String) -> Bool {
        record(for: lessonID).attempts > 0
    }

    /// One XP per point, over each lesson's best attempt.
    var totalXP: Int {
        records.values.reduce(0) { $0 + $1.bestScore }
    }

    var passedLessonCount: Int {
        records.values.filter { $0.bestScore >= Self.passingScore }.count
    }

    // MARK: Mastery

    /// Share of a topic's lessons that have been cleared, 0...100.
    func mastery(of topic: Topic) -> Int {
        guard !topic.lessons.isEmpty else { return 0 }
        let passed = topic.lessons.filter { hasPassed($0.id) }.count
        return passed * 100 / topic.lessons.count
    }

    func isComplete(_ topic: Topic) -> Bool {
        !topic.lessons.isEmpty && topic.lessons.allSatisfy { hasPassed($0.id) }
    }

    func mastery(of track: Track, in topics: [Topic] = Curriculum.topics) -> Int {
        let lessons = topics.filter { $0.track == track }.flatMap(\.lessons)
        guard !lessons.isEmpty else { return 0 }
        let passed = lessons.filter { hasPassed($0.id) }.count
        return passed * 100 / lessons.count
    }

    /// First lesson not yet cleared, in curriculum order — what the home screen
    /// offers as "continue".
    func nextLesson(in track: Track, topics: [Topic] = Curriculum.topics) -> (topic: Topic, lesson: Lesson)? {
        for topic in topics where topic.track == track {
            for lesson in topic.lessons where !hasPassed(lesson.id) {
                return (topic, lesson)
            }
        }
        return nil
    }

    // MARK: Spaced repetition

    /// Day this lesson next becomes due, or nil when it has never been cleared.
    func dueDay(for lessonID: String) -> Int? {
        let record = record(for: lessonID)
        guard let last = record.lastCompletedDay, record.bestScore >= Self.passingScore else { return nil }
        let interval = Self.boxIntervals[min(max(0, record.box), Self.boxIntervals.count - 1)]
        return last + interval
    }

    func isDue(_ lessonID: String, on day: Int) -> Bool {
        guard let due = dueDay(for: lessonID) else { return false }
        return day >= due
    }

    /// Cleared lessons whose interval has elapsed, most overdue first.
    func dueLessonIDs(on day: Int, in topics: [Topic] = Curriculum.topics) -> [String] {
        topics
            .flatMap(\.lessons)
            .map(\.id)
            .filter { isDue($0, on: day) }
            .sorted { left, right in
                let leftDue = dueDay(for: left) ?? Int.max
                let rightDue = dueDay(for: right) ?? Int.max
                if leftDue != rightDue { return leftDue < rightDue }
                return left < right
            }
    }

    // MARK: Streaks

    /// Consecutive days of activity ending today, or yesterday if today has no
    /// activity yet — a streak shouldn't look broken before the day is over.
    func currentStreak(today: Int) -> Int {
        var day: Int
        if activeDays.contains(today) {
            day = today
        } else if activeDays.contains(today - 1) {
            day = today - 1
        } else {
            return 0
        }

        var length = 0
        while activeDays.contains(day) {
            length += 1
            day -= 1
        }
        return length
    }

    var longestStreak: Int {
        let days = activeDays.sorted()
        guard !days.isEmpty else { return 0 }

        var best = 1
        var run = 1
        for index in 1..<days.count {
            if days[index] == days[index - 1] + 1 {
                run += 1
            } else {
                run = 1
            }
            best = max(best, run)
        }
        return best
    }

    func wasActive(on day: Int) -> Bool { activeDays.contains(day) }

    // MARK: Writing

    /// Records an attempt. Scores are clamped to 0...100 so a caller can't
    /// inflate XP, and the best attempt is what sticks.
    mutating func record(score: Int, for lessonID: String, day: Int) {
        let clamped = min(100, max(0, score))
        var entry = record(for: lessonID)

        entry.bestScore = max(entry.bestScore, clamped)
        entry.attempts += 1
        entry.lastCompletedDay = day
        // Clearing it promotes to a longer interval; missing sends it back to
        // daily review regardless of how well it once went.
        entry.box = clamped >= Self.passingScore
            ? min(entry.box + 1, Self.boxIntervals.count - 1)
            : 0

        records[lessonID] = entry
        activeDays.insert(day)
    }

    mutating func reset() {
        records = [:]
        activeDays = []
        version = Self.schemaVersion
    }

    // MARK: Codable

    /// Decoding is deliberately forgiving about extra or missing keys, but a
    /// version it doesn't recognise is discarded rather than half-read.
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let storedVersion = try container.decodeIfPresent(Int.self, forKey: .version) ?? 1

        guard storedVersion == Self.schemaVersion else {
            self = ProgressState()
            return
        }

        version = storedVersion
        records = try container.decodeIfPresent([String: LessonRecord].self, forKey: .records) ?? [:]
        activeDays = try container.decodeIfPresent(Set<Int>.self, forKey: .activeDays) ?? []
    }
}
