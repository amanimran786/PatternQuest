//
//  DSAAlgorithms.swift
//  DSAConqueror
//

import Foundation

enum DSAAlgorithms {
    static let twoSumPrompt = "Given an array and a target, return indices of two numbers that add up to the target."
    static let patternChoices = ["Hash Map", "Two Pointers", "Sliding Window", "Binary Search"]
    static let twoSumPatternAnswer = "Hash Map"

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
}
