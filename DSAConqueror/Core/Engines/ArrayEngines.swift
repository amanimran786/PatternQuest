//
//  ArrayEngines.swift
//  DSAConqueror
//
//  Every visual walkthrough is a precomputed list of frames rather than pointer
//  state mutated inside a view. A frame list is a pure function of its inputs,
//  which makes each walkthrough replayable and scrubbable, keeps malformed
//  intermediate states unrepresentable, and lets the tests assert that the last
//  frame agrees with the reference algorithm.
//

import Foundation

// MARK: - Which walkthrough

enum VisualizerKind: String, Hashable, Sendable, CaseIterable, Identifiable {
    case slidingWindow
    case twoPointers
    case binarySearch
    case prefixSum
    case monotonicStack
    case heapSiftUp
    case mergeSort
    case bfsGrid
    case dfsGrid
    case balancedBrackets
    case linkedListCycle
    case treeTraversal
    case unionFind
    case topologicalSort
    case dpTable

    var id: String { rawValue }

    var title: String {
        switch self {
        case .slidingWindow: "Sliding window"
        case .twoPointers: "Converging pointers"
        case .binarySearch: "Binary search"
        case .prefixSum: "Prefix sums"
        case .monotonicStack: "Monotonic stack"
        case .heapSiftUp: "Heap sift-up"
        case .mergeSort: "Merge sort"
        case .bfsGrid: "Breadth-first search"
        case .dfsGrid: "Depth-first search"
        case .balancedBrackets: "Bracket matching"
        case .linkedListCycle: "Fast and slow pointers"
        case .treeTraversal: "Tree traversal"
        case .unionFind: "Union find"
        case .topologicalSort: "Topological sort"
        case .dpTable: "DP table"
        }
    }
}

// MARK: - Sliding window

struct WindowFrame: Equatable, Sendable, Identifiable {
    let index: Int
    let left: Int
    let right: Int
    let sum: Int
    let bestSoFar: Int

    var id: Int { index }
    var width: Int { right - left + 1 }

    /// True when this window ties or beats every window before it.
    var isRecord: Bool { sum == bestSoFar }
}

enum SlidingWindowEngine {

    /// Every fixed-size-`k` window over `values`, left to right.
    static func frames(values: [Int], k: Int) -> [WindowFrame] {
        guard k > 0, k <= values.count else { return [] }

        var frames: [WindowFrame] = []
        frames.reserveCapacity(values.count - k + 1)

        var windowSum = values.prefix(k).reduce(0, +)
        var best = windowSum
        frames.append(WindowFrame(index: 0, left: 0, right: k - 1, sum: windowSum, bestSoFar: best))

        var left = 1
        while left + k - 1 < values.count {
            let right = left + k - 1
            // Roll the window: add the entering element, drop the leaving one.
            windowSum += values[right] - values[left - 1]
            best = max(best, windowSum)
            frames.append(
                WindowFrame(index: frames.count, left: left, right: right, sum: windowSum, bestSoFar: best)
            )
            left += 1
        }
        return frames
    }
}

// MARK: - Two pointers

enum PointerVerdict: String, Equatable, Sendable {
    case found
    case sumTooSmall
    case sumTooLarge

    var explanation: String {
        switch self {
        case .found: "Exactly the target — done."
        case .sumTooSmall: "Sum is under target, so move L right to grow it."
        case .sumTooLarge: "Sum is over target, so move R left to shrink it."
        }
    }
}

struct PointerFrame: Equatable, Sendable, Identifiable {
    let index: Int
    let left: Int
    let right: Int
    let sum: Int
    let verdict: PointerVerdict

    var id: Int { index }
}

enum TwoPointerEngine {

    static func frames(values: [Int], target: Int) -> [PointerFrame] {
        guard values.count > 1 else { return [] }

        var frames: [PointerFrame] = []
        var low = 0
        var high = values.count - 1

        while low < high {
            let sum = values[low] + values[high]
            let verdict: PointerVerdict =
                sum == target ? .found : (sum < target ? .sumTooSmall : .sumTooLarge)

            frames.append(
                PointerFrame(index: frames.count, left: low, right: high, sum: sum, verdict: verdict)
            )

            if verdict == .found { break }
            if verdict == .sumTooSmall { low += 1 } else { high -= 1 }
        }
        return frames
    }
}

// MARK: - Binary search

enum SearchVerdict: String, Equatable, Sendable {
    case hit
    case goRight
    case goLeft

    var explanation: String {
        switch self {
        case .hit: "mid is the target — found it."
        case .goRight: "mid is too small, so discard mid and everything left of it."
        case .goLeft: "mid is too large, so discard mid and everything right of it."
        }
    }
}

struct SearchFrame: Equatable, Sendable, Identifiable {
    let index: Int
    let low: Int
    let mid: Int
    let high: Int
    let verdict: SearchVerdict

    var id: Int { index }

    func isEliminated(_ position: Int) -> Bool { position < low || position > high }
}

enum BinarySearchEngine {

    static func frames(values: [Int], target: Int) -> [SearchFrame] {
        var frames: [SearchFrame] = []
        var low = 0
        var high = values.count - 1

        while low <= high {
            let mid = low + (high - low) / 2
            let verdict: SearchVerdict =
                values[mid] == target ? .hit : (values[mid] < target ? .goRight : .goLeft)

            frames.append(
                SearchFrame(index: frames.count, low: low, mid: mid, high: high, verdict: verdict)
            )

            if verdict == .hit { break }
            if verdict == .goRight { low = mid + 1 } else { high = mid - 1 }
        }
        return frames
    }
}

// MARK: - Prefix sums

struct PrefixFrame: Equatable, Sendable, Identifiable {
    let index: Int
    /// Index in the source array being folded in, or nil for the seeded zero.
    let absorbing: Int?
    let sums: [Int]
    let narration: String

    var id: Int { index }
}

enum PrefixSumEngine {

    static func frames(values: [Int]) -> [PrefixFrame] {
        var frames: [PrefixFrame] = [
            PrefixFrame(
                index: 0,
                absorbing: nil,
                sums: [0],
                narration: "Seed with 0 so every range is one subtraction, with no special case for ranges starting at 0."
            )
        ]

        var sums = [0]
        for (position, value) in values.enumerated() {
            sums.append(sums[sums.count - 1] + value)
            frames.append(
                PrefixFrame(
                    index: frames.count,
                    absorbing: position,
                    sums: sums,
                    narration: "prefix[\(position + 1)] = prefix[\(position)] + \(value) = \(sums[sums.count - 1])"
                )
            )
        }
        return frames
    }

    /// The two lookups that answer an inclusive range query.
    static func queryNarration(values: [Int], from lower: Int, to upper: Int) -> String? {
        guard let total = DSAAlgorithms.rangeSum(values, from: lower, to: upper) else { return nil }
        let sums = DSAAlgorithms.prefixSums(values)
        return "sum(\(lower)…\(upper)) = prefix[\(upper + 1)] − prefix[\(lower)] = \(sums[upper + 1]) − \(sums[lower]) = \(total)"
    }
}

// MARK: - Monotonic stack

struct MonotonicFrame: Equatable, Sendable, Identifiable {
    let index: Int
    let cursor: Int
    /// Indices held on the stack, bottom first.
    let stack: [Int]
    let resolved: [Int?]
    let narration: String

    var id: Int { index }
}

enum MonotonicStackEngine {

    /// Next strictly greater element to the right, one frame per stack change.
    static func frames(values: [Int]) -> [MonotonicFrame] {
        var frames: [MonotonicFrame] = []
        var stack: [Int] = []
        var resolved = [Int?](repeating: nil, count: values.count)

        for (position, value) in values.enumerated() {
            while let top = stack.last, values[top] < value {
                resolved[top] = value
                stack.removeLast()
                frames.append(
                    MonotonicFrame(
                        index: frames.count,
                        cursor: position,
                        stack: stack,
                        resolved: resolved,
                        narration: "\(value) is greater than \(values[top]), so index \(top) is answered and pops."
                    )
                )
            }
            stack.append(position)
            frames.append(
                MonotonicFrame(
                    index: frames.count,
                    cursor: position,
                    stack: stack,
                    resolved: resolved,
                    narration: "Push index \(position) (value \(value)) and wait for something larger."
                )
            )
        }

        if !stack.isEmpty {
            frames.append(
                MonotonicFrame(
                    index: frames.count,
                    cursor: values.count - 1,
                    stack: stack,
                    resolved: resolved,
                    narration: "Nothing larger ever arrived for the \(stack.count) index(es) left on the stack — they have no next greater element."
                )
            )
        }
        return frames
    }
}

// MARK: - Heap sift-up

struct HeapFrame: Equatable, Sendable, Identifiable {
    let index: Int
    let slots: [Int]
    let active: Int
    let comparedWith: Int?
    let didSwap: Bool
    let narration: String

    var id: Int { index }
}

enum HeapEngine {

    /// Inserting `value` into an existing max-heap, one frame per comparison.
    static func insertFrames(heap: [Int], inserting value: Int) -> [HeapFrame] {
        var slots = heap
        slots.append(value)
        var current = slots.count - 1

        var frames: [HeapFrame] = [
            HeapFrame(
                index: 0,
                slots: slots,
                active: current,
                comparedWith: nil,
                didSwap: false,
                narration: "Append \(value) at the end — the only spot that keeps the tree complete."
            )
        ]

        while current > 0 {
            let parent = (current - 1) / 2
            if slots[current] > slots[parent] {
                slots.swapAt(current, parent)
                frames.append(
                    HeapFrame(
                        index: frames.count,
                        slots: slots,
                        active: parent,
                        comparedWith: current,
                        didSwap: true,
                        narration: "\(value) beats parent \(slots[current]) — swap and keep climbing."
                    )
                )
                current = parent
            } else {
                frames.append(
                    HeapFrame(
                        index: frames.count,
                        slots: slots,
                        active: current,
                        comparedWith: parent,
                        didSwap: false,
                        narration: "Parent \(slots[parent]) is already larger — the heap property holds, stop."
                    )
                )
                break
            }
        }
        return frames
    }
}

// MARK: - Merge sort

struct MergeFrame: Equatable, Sendable, Identifiable {
    let index: Int
    let depth: Int
    let range: [Int]
    let leftHalf: [Int]
    let rightHalf: [Int]
    let merged: [Int]
    let narration: String

    var id: Int { index }
}

enum MergeSortEngine {

    /// One frame per merge, deepest first — the order the work actually happens.
    static func frames(values: [Int]) -> [MergeFrame] {
        var frames: [MergeFrame] = []

        @discardableResult
        func sort(_ slice: [Int], depth: Int) -> [Int] {
            guard slice.count > 1 else { return slice }

            let middle = slice.count / 2
            let left = sort(Array(slice[..<middle]), depth: depth + 1)
            let right = sort(Array(slice[middle...]), depth: depth + 1)
            let merged = DSAAlgorithms.mergeSorted(left, right)

            frames.append(
                MergeFrame(
                    index: frames.count,
                    depth: depth,
                    range: slice,
                    leftHalf: left,
                    rightHalf: right,
                    merged: merged,
                    narration: "Merge \(format(left)) and \(format(right)) — both are already sorted, so one pass suffices."
                )
            )
            return merged
        }

        sort(values, depth: 0)
        return frames
    }

    private static func format(_ values: [Int]) -> String {
        "[" + values.map(String.init).joined(separator: ", ") + "]"
    }
}
