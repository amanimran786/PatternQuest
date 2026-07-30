//
//  EstimationLessonView.swift
//  DSAConqueror
//
//  Back-of-the-envelope drills. Graded on order of magnitude, because that is
//  what the interview is actually testing — and the working is shown either
//  way, since the reasoning is the deliverable.
//

import SwiftUI

struct EstimationLessonView: View {

    let drills: [EstimationDrill]
    let onScore: (Int) -> Void

    @State private var index = 0
    @State private var entry = ""
    @State private var submitted: Double?
    @State private var correctCount = 0
    @State private var isFinished = false

    @FocusState private var isFieldFocused: Bool

    private var drill: EstimationDrill? { drills.indices.contains(index) ? drills[index] : nil }
    private var hasAnswered: Bool { submitted != nil }
    private var score: Int { correctCount * 100 / max(1, drills.count) }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                if isFinished {
                    summary
                } else if let drill {
                    question(drill)
                } else {
                    ContentUnavailableView("No drills", systemImage: "function")
                }
            }
            .padding()
            .frame(maxWidth: 640)
            .frame(maxWidth: .infinity)
        }
    }

    // MARK: - Question

    private func question(_ drill: EstimationDrill) -> some View {
        VStack(alignment: .leading, spacing: 18) {
            ProgressView(value: Double(index), total: Double(drills.count)) {
                Text("Drill \(index + 1) of \(drills.count)")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
            }

            Text(drill.prompt)
                .font(.title3.weight(.semibold))
                .fixedSize(horizontal: false, vertical: true)

            HStack(spacing: 10) {
                TextField("Your estimate", text: $entry)
                    #if os(iOS)
                    .keyboardType(.numbersAndPunctuation)
                    .textInputAutocapitalization(.never)
                    #endif
                    .autocorrectionDisabled()
                    .textFieldStyle(.roundedBorder)
                    .font(.body.monospacedDigit())
                    .focused($isFieldFocused)
                    .onSubmit(submit)
                    .disabled(hasAnswered)
                    .accessibilityLabel("Your estimate in \(drill.unit)")

                Text(drill.unit)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.secondary)
            }

            Text("Shorthand works: 12k, 1.5m, 3e5")
                .font(.caption)
                .foregroundStyle(.secondary)

            if !hasAnswered {
                Button(action: submit) {
                    Text("Check estimate")
                        .font(.body.weight(.semibold))
                        .frame(maxWidth: .infinity)
                        .frame(height: 48)
                }
                .buttonStyle(.borderedProminent)
                .disabled(EstimationInput.parse(entry) == nil)
            }

            if let submitted {
                verdict(drill: drill, guess: submitted)

                Button(action: advance) {
                    Text(index == drills.count - 1 ? "See results" : "Next drill")
                        .font(.body.weight(.semibold))
                        .frame(maxWidth: .infinity)
                        .frame(height: 48)
                }
                .buttonStyle(.borderedProminent)
                .padding(.bottom, 8)
            }
        }
    }

    private func verdict(drill: EstimationDrill, guess: Double) -> some View {
        let accepted = drill.accepts(guess)

        return VStack(alignment: .leading, spacing: 10) {
            Label(accepted ? "Close enough" : "Outside the range",
                  systemImage: accepted ? "checkmark.circle.fill" : "xmark.circle.fill")
                .font(.subheadline.weight(.bold))
                .foregroundStyle(accepted ? .green : .orange)

            HStack {
                Text("You said \(format(guess))")
                Spacer()
                Text("Answer ≈ \(format(drill.answer))")
                    .fontWeight(.semibold)
            }
            .font(.footnote.monospacedDigit())
            .foregroundStyle(.secondary)

            Divider()

            Text(drill.working)
                .font(.subheadline)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 14))
        .transition(.opacity)
    }

    // MARK: - Summary

    private var summary: some View {
        VStack(spacing: 16) {
            Image(systemName: score >= ProgressState.passingScore ? "function" : "arrow.clockwise.circle")
                .font(.system(size: 56))
                .foregroundStyle(score >= ProgressState.passingScore ? .green : .orange)

            Text("\(correctCount) of \(drills.count) within range")
                .font(.title2.weight(.bold))

            Text("Score \(score)")
                .font(.headline)
                .foregroundStyle(.secondary)
                .monospacedDigit()

            Text("Interviewers accept a wide band here. What they will not accept is a number with no reasoning attached.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)

            Button {
                restart()
            } label: {
                Text("Try again")
                    .font(.body.weight(.semibold))
                    .frame(maxWidth: .infinity)
                    .frame(height: 48)
            }
            .buttonStyle(.borderedProminent)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 24)
    }

    // MARK: - Flow

    private func submit() {
        guard let value = EstimationInput.parse(entry), let drill else { return }
        isFieldFocused = false
        withAnimation(.easeInOut(duration: 0.25)) {
            submitted = value
            if drill.accepts(value) { correctCount += 1 }
        }
    }

    private func advance() {
        withAnimation(.easeInOut(duration: 0.25)) {
            if index == drills.count - 1 {
                isFinished = true
                onScore(score)
            } else {
                index += 1
                entry = ""
                submitted = nil
            }
        }
    }

    private func restart() {
        withAnimation(.easeInOut(duration: 0.25)) {
            index = 0
            entry = ""
            submitted = nil
            correctCount = 0
            isFinished = false
        }
    }

    private func format(_ value: Double) -> String {
        let magnitude = abs(value)
        switch magnitude {
        case 1_000_000_000...:
            return String(format: "%.1fB", value / 1_000_000_000)
        case 1_000_000...:
            return String(format: "%.1fM", value / 1_000_000)
        case 1_000...:
            return String(format: "%.1fk", value / 1_000)
        default:
            return String(format: "%.0f", value)
        }
    }
}
