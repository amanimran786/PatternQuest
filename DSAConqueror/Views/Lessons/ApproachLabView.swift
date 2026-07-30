//
//  ApproachLabView.swift
//  DSAConqueror
//
//  Pick an implementation and watch it meet the test suite. The suite mixes
//  sorted and unsorted input, so choosing two pointers here scores below
//  passing — the point being that "fastest" and "correct for this input" are
//  different questions.
//

import SwiftUI

struct ApproachLabView: View {

    let onScore: (Int) -> Void

    @State private var approach: TwoSumApproach = .bruteForce
    @State private var hasRun = false

    private var cases: [TwoSumCase] { TwoSumCatalog.cases }
    private var passCount: Int { TwoSumCatalog.passCount(for: approach) }
    private var score: Int { TwoSumCatalog.score(for: approach) }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Text("Given an array and a target, return the indices of two numbers that add up to the target.")
                    .font(.title3.weight(.semibold))
                    .fixedSize(horizontal: false, vertical: true)

                Picker("Approach", selection: $approach) {
                    ForEach(TwoSumApproach.allCases) { option in
                        Text(option.rawValue).tag(option)
                    }
                }
                .pickerStyle(.segmented)
                .onChange(of: approach) { _, _ in
                    // Results belong to the approach that produced them.
                    withAnimation(.easeInOut(duration: 0.2)) { hasRun = false }
                }
                .accessibilityLabel("Solution approach")

                VStack(alignment: .leading, spacing: 6) {
                    Label(approach.complexity, systemImage: "speedometer")
                        .font(.subheadline.weight(.bold))
                        .monospacedDigit()
                    Text(approach.note)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 14))

                Button {
                    withAnimation(.easeInOut(duration: 0.25)) { hasRun = true }
                    onScore(score)
                } label: {
                    Label("Run test suite", systemImage: "play.circle.fill")
                        .font(.body.weight(.semibold))
                        .frame(maxWidth: .infinity)
                        .frame(height: 48)
                }
                .buttonStyle(.borderedProminent)

                if hasRun {
                    HStack {
                        Text("Passed \(passCount)/\(cases.count)")
                            .font(.headline)
                            .monospacedDigit()
                            .foregroundStyle(passCount == cases.count ? .green : .orange)
                        Spacer()
                        Text("Score \(score)")
                            .font(.subheadline.weight(.semibold))
                            .monospacedDigit()
                            .foregroundStyle(.secondary)
                    }
                    .accessibilityElement(children: .combine)

                    VStack(spacing: 8) {
                        ForEach(cases) { testCase in
                            row(for: testCase)
                        }
                    }
                }
            }
            .padding()
            .frame(maxWidth: 640)
            .frame(maxWidth: .infinity)
        }
    }

    private func row(for testCase: TwoSumCase) -> some View {
        let actual = approach.solve(nums: testCase.nums, target: testCase.target)
        let passed = actual == testCase.expected

        return VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 8) {
                Image(systemName: passed ? "checkmark.circle.fill" : "xmark.circle.fill")
                    .foregroundStyle(passed ? .green : .orange)

                Text("\(format(testCase.nums)), target \(testCase.target)")
                    .font(.subheadline.weight(.semibold))
                    .monospacedDigit()
                    .frame(maxWidth: .infinity, alignment: .leading)

                if !testCase.isSortedAscending {
                    Text("unsorted")
                        .font(.caption2.weight(.bold))
                        .padding(.horizontal, 6)
                        .padding(.vertical, 3)
                        .background(Color.orange.opacity(0.18), in: Capsule())
                }
            }

            if !passed {
                Text("expected \(format(testCase.expected)) · got \(format(actual))")
                    .font(.caption)
                    .monospacedDigit()
                    .foregroundStyle(.secondary)
            }
        }
        .padding(10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background((passed ? Color.green : Color.orange).opacity(0.10), in: RoundedRectangle(cornerRadius: 12))
        .accessibilityElement(children: .combine)
        .accessibilityLabel(
            "\(passed ? "Passed" : "Failed"). Input \(format(testCase.nums)), target \(testCase.target). Expected \(format(testCase.expected)), got \(format(actual))."
        )
    }

    private func format(_ values: [Int]) -> String {
        "[" + values.map(String.init).joined(separator: ", ") + "]"
    }
}
