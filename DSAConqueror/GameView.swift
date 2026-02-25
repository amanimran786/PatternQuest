//
//  GameView.swift
//  DSAConqueror
//

import SwiftUI

struct GameView: View {
    var body: some View {
        NavigationStack {
            List {
                Section("Levels") {
                    NavigationLink {
                        PatternRecognitionView()
                    } label: {
                        Label("Level 1: Pattern Recognition", systemImage: "1.circle")
                    }

                    NavigationLink {
                        TwoSumChoiceView()
                    } label: {
                        Label("Level 2: Two Sum (Choice)", systemImage: "2.circle")
                    }

                    NavigationLink {
                        SlidingWindowDemo()
                            .navigationTitle("Level 3: Sliding Window")
                    } label: {
                        Label("Level 3: Sliding Window", systemImage: "3.circle")
                    }
                }
            }
            .listStyle(.insetGrouped)
            .navigationTitle("DSA Game")
        }
    }
}

// MARK: - Level 1: Pattern Recognition (diagnostic)

struct PatternRecognitionView: View {
    @State private var selected: String = ""
    @State private var feedback: String = ""

    private let prompt = "Given an array and a target, return indices of two numbers that add up to the target."
    private let choices = ["Hash Map", "Two Pointers", "Sliding Window", "Binary Search"]
    private let answer = "Hash Map"

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Pattern Radar").font(.title.bold())
            Text(prompt).font(.title3)

            Picker("Which pattern fits best?", selection: $selected) {
                ForEach(choices, id: \.self) { Text($0) }
            }
            .pickerStyle(.inline)

            Button {
                if selected.isEmpty {
                    feedback = "Pick an option"
                } else if selected == answer {
                    feedback = "✅ Correct: \(answer)"
                } else {
                    feedback = "⚠️ Try again"
                }
            } label: {
                Text("Check")
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.accentColor)
                    .foregroundColor(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
            }

            if !feedback.isEmpty {
                Text(feedback).foregroundStyle(feedback.hasPrefix("✅") ? .green : .orange)
            }
            Spacer()
        }
        .padding()
        .navigationTitle("Level 1")
    }
}
// MARK: - Level 2: Two Sum (choice-of-approach)

struct TwoSumChoiceView: View {
    enum Solution: String, CaseIterable, Identifiable { case bruteForce, hashMap; var id: String { rawValue } }
    @State private var solution: Solution = .hashMap
    @State private var result: (passed: Int, total: Int)?

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Two Sum").font(.title.bold())

            Picker("Solution", selection: $solution) {
                ForEach(Solution.allCases) { s in
                    Text(s.rawValue.capitalized).tag(s)
                }
            }
            .pickerStyle(.segmented)

            Button("Run Tests") { result = runTests() }
                .buttonStyle(.borderedProminent)

            if let r = result {
                Text("Passed: \(r.passed)/\(r.total)")
                    .font(.headline)
                    .foregroundStyle(r.passed == r.total ? .green : .orange)
            }
            Spacer()
        }
        .padding()
        .navigationTitle("Level 2")
    }

    func runTests() -> (passed: Int, total: Int) {
        let tests: [([Int], Int, [Int])] = [
            ([2,7,11,15], 9, [0,1]),
            ([3,2,4], 6, [1,2]),
            ([3,3], 6, [0,1])
        ]
        var passed = 0
        for (nums, target, expected) in tests {
            let res = solve(nums: nums, target: target)
            if res == expected { passed += 1 }
        }
        return (passed, tests.count)
    }

    func solve(nums: [Int], target: Int) -> [Int] {
        switch solution {
        case .bruteForce:
            for i in 0..<nums.count {
                for j in (i+1)..<nums.count where nums[i] + nums[j] == target {
                    return [i, j]
                }
            }
            return []
        case .hashMap:
            var map = [Int: Int]()
            for (i, n) in nums.enumerated() {
                if let j = map[target - n] { return [j, i] }
                map[n] = i
            }
            return []
        }
    }
}

