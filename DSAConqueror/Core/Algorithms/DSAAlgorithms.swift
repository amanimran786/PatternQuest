//
//  DSAAlgorithms.swift
//  DSAConqueror
//
//  Reference implementations for every pattern in the curriculum. These are the
//  answers the visualizers are checked against: each step engine replays an
//  algorithm frame by frame, and the tests assert the final frame agrees with
//  the direct implementation here. A visualizer that drifts from the algorithm
//  it claims to show fails the suite.
//

import Foundation

enum DSAAlgorithms {

    // MARK: - Hash map

    static func twoSumBruteForce(nums: [Int], target: Int) -> [Int] {
        guard nums.count > 1 else { return [] }

        for firstIndex in 0..<nums.count {
            for secondIndex in (firstIndex + 1)..<nums.count where nums[firstIndex] + nums[secondIndex] == target {
                return [firstIndex, secondIndex]
            }
        }
        return []
    }

    static func twoSumHashMap(nums: [Int], target: Int) -> [Int] {
        guard nums.count > 1 else { return [] }

        var seenIndexByValue = [Int: Int]()
        for (index, value) in nums.enumerated() {
            if let pairIndex = seenIndexByValue[target - value] {
                return [pairIndex, index]
            }
            seenIndexByValue[value] = index
        }
        return []
    }

    /// Only correct when `nums` is sorted ascending — the Two Sum lab leans on
    /// that precondition to show why approach choice matters.
    static func twoSumSorted(nums: [Int], target: Int) -> [Int] {
        guard nums.count > 1 else { return [] }

        var low = 0
        var high = nums.count - 1
        while low < high {
            let sum = nums[low] + nums[high]
            if sum == target { return [low, high] }
            if sum < target { low += 1 } else { high -= 1 }
        }
        return []
    }

    static func firstDuplicate(_ values: [Int]) -> Int? {
        var seen = Set<Int>()
        for value in values {
            if seen.contains(value) { return value }
            seen.insert(value)
        }
        return nil
    }

    // MARK: - Sliding window

    static func maxWindowSum(values: [Int], k: Int) -> Int? {
        guard k > 0, k <= values.count else { return nil }

        var windowSum = values.prefix(k).reduce(0, +)
        var best = windowSum
        for right in k..<values.count {
            windowSum += values[right] - values[right - k]
            best = max(best, windowSum)
        }
        return best
    }

    static func longestUniqueRunLength(_ text: String) -> Int {
        var lastIndexByCharacter = [Character: Int]()
        var windowStart = 0
        var best = 0

        for (index, character) in Array(text).enumerated() {
            if let seenAt = lastIndexByCharacter[character], seenAt >= windowStart {
                windowStart = seenAt + 1
            }
            lastIndexByCharacter[character] = index
            best = max(best, index - windowStart + 1)
        }
        return best
    }

    /// Shortest run of `values` summing to at least `target`, or 0 when none.
    /// The window here is variable — it grows right and shrinks left.
    static func shortestSubarrayAtLeast(_ target: Int, in values: [Int]) -> Int {
        var start = 0
        var total = 0
        var best = Int.max

        for (end, value) in values.enumerated() {
            total += value
            while total >= target {
                best = min(best, end - start + 1)
                total -= values[start]
                start += 1
            }
        }
        return best == Int.max ? 0 : best
    }

    // MARK: - Binary search

    static func binarySearch(values: [Int], target: Int) -> Int? {
        var low = 0
        var high = values.count - 1

        while low <= high {
            // Written this way rather than (low + high) / 2 to avoid overflow.
            let mid = low + (high - low) / 2
            if values[mid] == target { return mid }
            if values[mid] < target { low = mid + 1 } else { high = mid - 1 }
        }
        return nil
    }

    /// Leftmost index where `target` could be inserted and keep order.
    static func lowerBound(values: [Int], target: Int) -> Int {
        var low = 0
        var high = values.count

        while low < high {
            let mid = low + (high - low) / 2
            if values[mid] < target { low = mid + 1 } else { high = mid }
        }
        return low
    }

    // MARK: - Prefix sum

    /// `result[i]` is the sum of the first `i` values, so `result[0]` is 0 and
    /// the array is one longer than the input.
    static func prefixSums(_ values: [Int]) -> [Int] {
        var sums = [0]
        sums.reserveCapacity(values.count + 1)
        for value in values {
            sums.append(sums[sums.count - 1] + value)
        }
        return sums
    }

    /// Inclusive range sum via two lookups.
    static func rangeSum(_ values: [Int], from lower: Int, to upper: Int) -> Int? {
        guard lower <= upper, values.indices.contains(lower), values.indices.contains(upper) else {
            return nil
        }
        let sums = prefixSums(values)
        return sums[upper + 1] - sums[lower]
    }

    // MARK: - Stack

    static func isBalanced(_ text: String) -> Bool {
        let closers: [Character: Character] = [")": "(", "]": "[", "}": "{"]
        var stack: [Character] = []

        for character in text {
            if "([{".contains(character) {
                stack.append(character)
            } else if let expected = closers[character] {
                guard stack.popLast() == expected else { return false }
            }
        }
        return stack.isEmpty
    }

    /// For each position, the next strictly greater value to its right, or nil.
    static func nextGreaterElements(_ values: [Int]) -> [Int?] {
        var result = [Int?](repeating: nil, count: values.count)
        var stack: [Int] = []   // indices, values decreasing

        for (index, value) in values.enumerated() {
            while let top = stack.last, values[top] < value {
                result[top] = value
                stack.removeLast()
            }
            stack.append(index)
        }
        return result
    }

    // MARK: - Heap

    /// The `k` largest values, descending. Mirrors what a bounded min-heap
    /// would keep.
    static func topK(_ values: [Int], k: Int) -> [Int] {
        guard k > 0 else { return [] }
        return Array(values.sorted(by: >).prefix(k))
    }

    /// Sift a value up an array-backed binary heap, returning the index path
    /// walked. Max-heap.
    static func siftUpPath(_ heap: [Int], from index: Int) -> [Int] {
        guard heap.indices.contains(index) else { return [] }

        var working = heap
        var current = index
        var path = [current]

        while current > 0 {
            let parent = (current - 1) / 2
            guard working[current] > working[parent] else { break }
            working.swapAt(current, parent)
            current = parent
            path.append(current)
        }
        return path
    }

    // MARK: - Intervals

    static func mergeIntervals(_ intervals: [ClosedRange<Int>]) -> [ClosedRange<Int>] {
        guard !intervals.isEmpty else { return [] }

        let sorted = intervals.sorted { $0.lowerBound < $1.lowerBound }
        var merged: [ClosedRange<Int>] = [sorted[0]]

        for interval in sorted.dropFirst() {
            let last = merged[merged.count - 1]
            if interval.lowerBound <= last.upperBound {
                merged[merged.count - 1] = last.lowerBound...max(last.upperBound, interval.upperBound)
            } else {
                merged.append(interval)
            }
        }
        return merged
    }

    // MARK: - Dynamic programming

    /// Maximum total from non-adjacent values.
    static func maxNonAdjacentSum(_ values: [Int]) -> Int {
        var skip = 0   // best using nothing up to the previous index
        var take = 0   // best using values up to the previous index

        for value in values {
            let newTake = skip + value
            skip = max(skip, take)
            take = newTake
        }
        return max(skip, take)
    }

    static func climbStairsWays(_ steps: Int) -> Int {
        guard steps >= 0 else { return 0 }
        guard steps > 1 else { return 1 }

        var previous = 1
        var current = 1
        for _ in 2...steps {
            (previous, current) = (current, previous + current)
        }
        return current
    }

    /// Classic 2D table — the walkthrough fills exactly this grid.
    static func longestCommonSubsequenceTable(_ left: String, _ right: String) -> [[Int]] {
        let a = Array(left)
        let b = Array(right)
        var table = [[Int]](repeating: [Int](repeating: 0, count: b.count + 1), count: a.count + 1)

        guard !a.isEmpty, !b.isEmpty else { return table }

        for row in 1...a.count {
            for column in 1...b.count {
                if a[row - 1] == b[column - 1] {
                    table[row][column] = table[row - 1][column - 1] + 1
                } else {
                    table[row][column] = max(table[row - 1][column], table[row][column - 1])
                }
            }
        }
        return table
    }

    static func longestCommonSubsequenceLength(_ left: String, _ right: String) -> Int {
        longestCommonSubsequenceTable(left, right).last?.last ?? 0
    }

    // MARK: - Backtracking

    static func subsets(_ values: [Int]) -> [[Int]] {
        var result: [[Int]] = []
        var current: [Int] = []

        func explore(_ index: Int) {
            guard index < values.count else {
                result.append(current)
                return
            }
            // Skip this value.
            explore(index + 1)
            // Take it, then undo the choice.
            current.append(values[index])
            explore(index + 1)
            current.removeLast()
        }

        explore(0)
        return result
    }

    // MARK: - Sorting

    static func mergeSorted(_ left: [Int], _ right: [Int]) -> [Int] {
        var merged: [Int] = []
        merged.reserveCapacity(left.count + right.count)

        var leftIndex = 0
        var rightIndex = 0
        while leftIndex < left.count && rightIndex < right.count {
            if left[leftIndex] <= right[rightIndex] {
                merged.append(left[leftIndex])
                leftIndex += 1
            } else {
                merged.append(right[rightIndex])
                rightIndex += 1
            }
        }
        merged.append(contentsOf: left[leftIndex...])
        merged.append(contentsOf: right[rightIndex...])
        return merged
    }

    static func mergeSort(_ values: [Int]) -> [Int] {
        guard values.count > 1 else { return values }
        let middle = values.count / 2
        return mergeSorted(
            mergeSort(Array(values[..<middle])),
            mergeSort(Array(values[middle...]))
        )
    }
}
