import Foundation

private var failures: [String] = []

private func expectEqual(_ actual: [Int], _ expected: [Int], _ message: String) {
    if actual != expected {
        failures.append("\(message). Expected \(expected), got \(actual)")
    }
}

private func runTwoSumTests() {
    expectEqual(
        DSAAlgorithms.twoSumBruteForce(nums: [2, 7, 11, 15], target: 9),
        [0, 1],
        "Brute force returns first valid pair"
    )

    expectEqual(
        DSAAlgorithms.twoSumBruteForce(nums: [3, 2, 4], target: 6),
        [1, 2],
        "Brute force handles unsorted input"
    )

    expectEqual(
        DSAAlgorithms.twoSumBruteForce(nums: [1], target: 1),
        [],
        "Brute force handles short array"
    )

    expectEqual(
        DSAAlgorithms.twoSumHashMap(nums: [2, 7, 11, 15], target: 9),
        [0, 1],
        "Hash map returns correct pair"
    )

    expectEqual(
        DSAAlgorithms.twoSumHashMap(nums: [3, 3], target: 6),
        [0, 1],
        "Hash map handles duplicate values"
    )

    expectEqual(
        DSAAlgorithms.twoSumHashMap(nums: [1, 2, 3], target: 10),
        [],
        "Hash map returns empty when no solution"
    )
}

runTwoSumTests()

if failures.isEmpty {
    print("✅ DSA logic tests passed")
} else {
    for failure in failures {
        print("❌ \(failure)")
    }
    fatalError("DSA logic tests failed: \(failures.count)")
}
