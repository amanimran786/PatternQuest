//
//  Curriculum.swift
//  DSAConqueror
//
//  The content model. Topics and lessons are data, not code, so adding a
//  pattern or a case study means adding a value to a catalog rather than
//  writing another bespoke SwiftUI screen.
//
//  Nothing under Core/ imports SwiftUI or Observation — the whole layer
//  compiles standalone under the logic-test runner.
//

import Foundation

// MARK: - Tracks

enum Track: String, CaseIterable, Codable, Sendable, Identifiable {
    case investigations
    case sql
    case dsa
    case systemDesign

    var id: String { rawValue }

    var title: String {
        switch self {
        case .investigations: "Trust & Safety Investigations"
        case .sql: "SQL"
        case .dsa: "Data Structures & Algorithms"
        case .systemDesign: "System Design"
        }
    }

    var shortTitle: String {
        switch self {
        case .investigations: "Investigations"
        case .sql: "SQL"
        case .dsa: "DSA"
        case .systemDesign: "Design"
        }
    }

    var systemImage: String {
        switch self {
        case .investigations: "magnifyingglass.circle"
        case .sql: "tablecells"
        case .dsa: "chevron.left.forwardslash.chevron.right"
        case .systemDesign: "square.stack.3d.down.right"
        }
    }
}

// MARK: - Difficulty

enum Difficulty: String, CaseIterable, Codable, Sendable, Comparable {
    case foundation
    case core
    case advanced

    var title: String {
        switch self {
        case .foundation: "Foundation"
        case .core: "Core"
        case .advanced: "Advanced"
        }
    }

    private var rank: Int {
        switch self {
        case .foundation: 0
        case .core: 1
        case .advanced: 2
        }
    }

    static func < (lhs: Difficulty, rhs: Difficulty) -> Bool { lhs.rank < rhs.rank }
}

// MARK: - Patterns

enum DSAPattern: String, CaseIterable, Codable, Sendable, Identifiable {
    case hashMap = "Hash Map"
    case twoPointers = "Two Pointers"
    case slidingWindow = "Sliding Window"
    case binarySearch = "Binary Search"
    case prefixSum = "Prefix Sum"
    case stack = "Stack"
    case monotonicStack = "Monotonic Stack"
    case heap = "Heap"
    case linkedList = "Linked List"
    case tree = "Tree"
    case graph = "Graph"
    case backtracking = "Backtracking"
    case dynamicProgramming = "Dynamic Programming"
    case intervals = "Intervals"
    case sorting = "Sorting"
    case unionFind = "Union Find"

    var id: String { rawValue }

    var tagline: String {
        switch self {
        case .hashMap: "Spend memory to buy time — remember what you've already seen."
        case .twoPointers: "Walk inward from both ends of sorted data."
        case .slidingWindow: "Reuse the previous window instead of recomputing it."
        case .binarySearch: "Halve the search space on every comparison."
        case .prefixSum: "Precompute running totals so any range costs one subtraction."
        case .stack: "Match and unwind the most recent item first."
        case .monotonicStack: "Keep the stack ordered to find the next greater element in one pass."
        case .heap: "Keep only the k elements that matter, not the whole sorted array."
        case .linkedList: "Two pointers at different speeds reveal cycles and midpoints."
        case .tree: "Recurse into children, combine what comes back."
        case .graph: "Explore by layers for shortest paths, by depth for reachability."
        case .backtracking: "Choose, explore, undo — enumerate without repeating work."
        case .dynamicProgramming: "Solve each subproblem once and write the answer down."
        case .intervals: "Sort by start, then merge or sweep."
        case .sorting: "Order first; many problems collapse once the data is sorted."
        case .unionFind: "Merge sets in near-constant time to answer connectivity."
        }
    }

    var systemImage: String {
        switch self {
        case .hashMap: "tablecells"
        case .twoPointers: "arrow.left.and.right"
        case .slidingWindow: "rectangle.split.3x1"
        case .binarySearch: "arrow.triangle.branch"
        case .prefixSum: "sum"
        case .stack: "square.stack.3d.up"
        case .monotonicStack: "chart.bar.fill"
        case .heap: "triangle"
        case .linkedList: "link"
        case .tree: "point.topleft.down.curvedto.point.bottomright.up"
        case .graph: "point.3.connected.trianglepath.dotted"
        case .backtracking: "arrow.uturn.backward"
        case .dynamicProgramming: "square.grid.3x3.fill"
        case .intervals: "calendar.day.timeline.left"
        case .sorting: "arrow.up.arrow.down"
        case .unionFind: "circle.hexagongrid"
        }
    }
}

// MARK: - Content blocks

/// A renderable chunk of a concept lesson.
enum ContentBlock: Hashable, Sendable {
    case heading(String)
    case paragraph(String)
    case bullets([String])
    case code(String)
    case callout(icon: String, text: String)
    case complexity([ComplexityRow])
}

struct ComplexityRow: Hashable, Sendable {
    let operation: String
    let time: String
    let space: String

    init(_ operation: String, time: String, space: String) {
        self.operation = operation
        self.time = time
        self.space = space
    }
}

// MARK: - Quiz

struct QuizItem: Identifiable, Hashable, Sendable {
    let id: String
    let prompt: String
    let options: [String]
    let answerIndex: Int
    let explanation: String

    var answer: String? {
        options.indices.contains(answerIndex) ? options[answerIndex] : nil
    }

    /// True when the item is internally consistent — the content tests assert
    /// this across the whole curriculum so a typo can't ship a broken question.
    var isWellFormed: Bool {
        options.count >= 2
            && options.indices.contains(answerIndex)
            && Set(options).count == options.count
            && !prompt.isEmpty
            && !explanation.isEmpty
    }
}

// MARK: - Estimation drills

/// Back-of-the-envelope practice. Interviewers care about the order of
/// magnitude and the reasoning, not the exact figure, so grading is done on a
/// log scale rather than by equality.
struct EstimationDrill: Identifiable, Hashable, Sendable {
    let id: String
    let prompt: String
    let unit: String
    let answer: Double
    /// Accepted spread, as a multiplicative factor either side of `answer`.
    let toleranceFactor: Double
    let working: String

    init(
        id: String,
        prompt: String,
        unit: String,
        answer: Double,
        toleranceFactor: Double = 3,
        working: String
    ) {
        self.id = id
        self.prompt = prompt
        self.unit = unit
        self.answer = answer
        self.toleranceFactor = toleranceFactor
        self.working = working
    }

    /// Whether a guess lands inside the accepted band.
    func accepts(_ guess: Double) -> Bool {
        guard answer > 0, guess > 0, toleranceFactor >= 1 else { return false }
        return guess >= answer / toleranceFactor && guess <= answer * toleranceFactor
    }

    var acceptedRange: ClosedRange<Double> {
        (answer / toleranceFactor)...(answer * toleranceFactor)
    }
}

/// Parses what people actually type when estimating: "12000", "12k", "1.5 M",
/// "3e5", "12,000". Estimation is about magnitude, so the input should not be
/// the hard part.
enum EstimationInput {

    private static let multipliers: [(suffix: String, factor: Double)] = [
        ("k", 1_000),
        ("m", 1_000_000),
        ("b", 1_000_000_000),
        ("t", 1_000_000_000_000)
    ]

    static func parse(_ text: String) -> Double? {
        var cleaned = text
            .lowercased()
            .replacingOccurrences(of: ",", with: "")
            .replacingOccurrences(of: " ", with: "")
            .replacingOccurrences(of: "_", with: "")
        guard !cleaned.isEmpty else { return nil }

        var factor: Double = 1
        for entry in multipliers where cleaned.hasSuffix(entry.suffix) {
            // Scientific notation ends in a digit, so a trailing letter here is
            // unambiguously a magnitude suffix.
            cleaned.removeLast()
            factor = entry.factor
            break
        }

        guard !cleaned.isEmpty, let value = Double(cleaned), value.isFinite else { return nil }
        return value * factor
    }
}

// MARK: - System design case studies

struct DesignOption: Hashable, Sendable {
    let label: String
    let isSound: Bool
    let critique: String
}

struct DesignDecision: Identifiable, Hashable, Sendable {
    let id: String
    let title: String
    let prompt: String
    let options: [DesignOption]
    let takeaway: String

    var soundOptionCount: Int { options.filter(\.isSound).count }

    /// Every decision needs at least one defensible answer and at least one
    /// that isn't, or it teaches nothing.
    var isWellFormed: Bool {
        options.count >= 2
            && soundOptionCount >= 1
            && soundOptionCount < options.count
            && options.allSatisfy { !$0.critique.isEmpty }
    }
}

struct CaseStudy: Hashable, Sendable {
    let scenario: String
    let functionalRequirements: [String]
    let constraints: [String]
    let decisions: [DesignDecision]
    let referenceArchitecture: [String]
}

// MARK: - Lessons

enum LessonKind: Hashable, Sendable {
    case concept([ContentBlock])
    case quiz([QuizItem])
    case visualizer(VisualizerKind)
    case estimation([EstimationDrill])
    case caseStudy(CaseStudy)
    /// Pick an implementation and watch it meet a test suite.
    case approachLab
    /// Step a SQL query through its logical execution order.
    case query(QueryScenario)

    var label: String {
        switch self {
        case .concept: "Concept"
        case .quiz: "Quiz"
        case .visualizer: "Walkthrough"
        case .estimation: "Estimation"
        case .caseStudy: "Case study"
        case .approachLab: "Lab"
        case .query: "Query"
        }
    }

    var systemImage: String {
        switch self {
        case .concept: "book"
        case .quiz: "checklist"
        case .visualizer: "play.rectangle"
        case .estimation: "function"
        case .caseStudy: "building.2"
        case .approachLab: "flask"
        case .query: "tablecells"
        }
    }
}

struct Lesson: Identifiable, Hashable, Sendable {
    let id: String
    let title: String
    let kind: LessonKind

    var label: String { kind.label }
}

// MARK: - Topics

struct Topic: Identifiable, Hashable, Sendable {
    let id: String
    let track: Track
    let title: String
    let summary: String
    let pattern: DSAPattern?
    let difficulty: Difficulty
    let lessons: [Lesson]

    init(
        id: String,
        track: Track,
        title: String,
        summary: String,
        pattern: DSAPattern? = nil,
        difficulty: Difficulty,
        lessons: [Lesson]
    ) {
        self.id = id
        self.track = track
        self.title = title
        self.summary = summary
        self.pattern = pattern
        self.difficulty = difficulty
        self.lessons = lessons
    }

    /// DSA topics carry a pattern icon; other tracks fall back to their own
    /// icon rather than borrowing System Design's.
    var systemImage: String { pattern?.systemImage ?? track.systemImage }
}

// MARK: - Catalog

enum Curriculum {

    static let topics: [Topic] =
        InvestigationsCurriculum.topics
        + SQLCurriculum.topics
        + DSACurriculum.topics
        + SystemDesignCurriculum.topics

    static func topics(in track: Track) -> [Topic] {
        topics.filter { $0.track == track }
    }

    static func topic(id: String) -> Topic? {
        topics.first { $0.id == id }
    }

    static var allLessons: [Lesson] {
        topics.flatMap(\.lessons)
    }

    /// Reverse lookup so progress records (which key on lesson id) can be
    /// rendered with their owning topic.
    static func topic(forLessonID lessonID: String) -> Topic? {
        topics.first { $0.lessons.contains { $0.id == lessonID } }
    }

    static func lesson(id: String) -> Lesson? {
        allLessons.first { $0.id == id }
    }
}
