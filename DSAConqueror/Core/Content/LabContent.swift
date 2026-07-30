//
//  LabContent.swift
//  DSAConqueror
//
//  The approach lab and the checkpoint questions that close out a walkthrough.
//

import Foundation

// MARK: - Approach lab

struct TwoSumCase: Identifiable, Equatable, Sendable {
    let id: Int
    let nums: [Int]
    let target: Int
    let expected: [Int]

    var isSortedAscending: Bool { nums == nums.sorted() }
}

enum TwoSumApproach: String, CaseIterable, Identifiable, Sendable {
    case bruteForce = "Brute force"
    case hashMap = "Hash map"
    case sortedPointers = "Two pointers"

    var id: String { rawValue }

    var complexity: String {
        switch self {
        case .bruteForce: "O(n²) time, O(1) space"
        case .hashMap: "O(n) time, O(n) space"
        case .sortedPointers: "O(n) time, O(1) space"
        }
    }

    var note: String {
        switch self {
        case .bruteForce:
            "Checks every pair. Always correct, but the work grows with the square of the input."
        case .hashMap:
            "One pass, remembering each value's index. Correct on any input order."
        case .sortedPointers:
            "Cheapest on space — but it assumes the array is sorted, and silently returns nothing when it isn't."
        }
    }

    func solve(nums: [Int], target: Int) -> [Int] {
        switch self {
        case .bruteForce: DSAAlgorithms.twoSumBruteForce(nums: nums, target: target)
        case .hashMap: DSAAlgorithms.twoSumHashMap(nums: nums, target: target)
        case .sortedPointers: DSAAlgorithms.twoSumSorted(nums: nums, target: target)
        }
    }
}

enum TwoSumCatalog {

    /// Deliberately mixes sorted and unsorted input so the two-pointer approach
    /// fails visibly rather than looking like a free win.
    static let cases: [TwoSumCase] = [
        TwoSumCase(id: 0, nums: [2, 7, 11, 15], target: 9, expected: [0, 1]),
        TwoSumCase(id: 1, nums: [3, 2, 4], target: 6, expected: [1, 2]),
        TwoSumCase(id: 2, nums: [3, 3], target: 6, expected: [0, 1]),
        TwoSumCase(id: 3, nums: [1, 2, 3, 4, 6], target: 10, expected: [3, 4]),
        TwoSumCase(id: 4, nums: [-1, -2, -3, -4, -5], target: -8, expected: [2, 4]),
        TwoSumCase(id: 5, nums: [1, 5, 9], target: 20, expected: []),
        TwoSumCase(id: 6, nums: [8, 1, 4, 2], target: 6, expected: [2, 3])
    ]

    static func passes(_ approach: TwoSumApproach, _ testCase: TwoSumCase) -> Bool {
        approach.solve(nums: testCase.nums, target: testCase.target) == testCase.expected
    }

    static func passCount(for approach: TwoSumApproach) -> Int {
        cases.filter { passes(approach, $0) }.count
    }

    static func score(for approach: TwoSumApproach) -> Int {
        passCount(for: approach) * 100 / max(1, cases.count)
    }
}

// MARK: - Checkpoints

enum Checkpoint {

    /// Multiple-choice options built around `correct`.
    ///
    /// Deterministic on purpose: no randomness means the tests assert real
    /// values and a lesson always presents the same question.
    static func choices(correct: Int, count: Int = 4) -> [Int] {
        guard count > 0 else { return [] }

        var options: [Int] = [correct]
        var delta = 1
        while options.count < count {
            for candidate in [correct - delta, correct + delta]
            where options.count < count && !options.contains(candidate) {
                options.append(candidate)
            }
            delta += 1
        }
        return options.sorted()
    }
}
