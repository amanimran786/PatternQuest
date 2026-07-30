//
//  QuizLessonView.swift
//  DSAConqueror
//
//  Multiple choice with an explanation after every answer — the explanation is
//  the point, so it appears whether you were right or wrong.
//

import SwiftUI

struct QuizLessonView: View {

    let items: [QuizItem]
    let onScore: (Int) -> Void

    @State private var questionIndex = 0
    @State private var selection: Int?
    @State private var correctCount = 0
    @State private var isFinished = false

    private var item: QuizItem? { items.indices.contains(questionIndex) ? items[questionIndex] : nil }
    private var hasAnswered: Bool { selection != nil }
    private var score: Int { correctCount * 100 / max(1, items.count) }

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    if isFinished {
                        summary
                    } else if let item {
                        quiz(item)
                    } else {
                        ContentUnavailableView("No questions", systemImage: "questionmark.circle")
                    }
                }
                .padding()
                .frame(maxWidth: 640)
                .frame(maxWidth: .infinity)
            }
            .onChange(of: selection) { _, newValue in
                guard newValue != nil else { return }
                withAnimation(.easeInOut(duration: 0.3)) {
                    proxy.scrollTo(continueID, anchor: .bottom)
                }
            }
        }
    }

    private var continueID: String { "continue" }

    // MARK: - Question

    private func quiz(_ item: QuizItem) -> some View {
        VStack(alignment: .leading, spacing: 20) {
            ProgressView(value: Double(questionIndex), total: Double(items.count)) {
                Text("Question \(questionIndex + 1) of \(items.count)")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
            }

            Text(item.prompt)
                .font(.title3.weight(.semibold))
                .fixedSize(horizontal: false, vertical: true)

            VStack(spacing: 10) {
                ForEach(item.options.indices, id: \.self) { option in
                    optionRow(item: item, option: option)
                }
            }

            if hasAnswered {
                explanation(item)

                Button {
                    advance()
                } label: {
                    Text(questionIndex == items.count - 1 ? "See results" : "Next question")
                        .font(.body.weight(.semibold))
                        .frame(maxWidth: .infinity)
                        .frame(height: 48)
                }
                .buttonStyle(.borderedProminent)
                .id(continueID)
                .padding(.bottom, 8)
            }
        }
    }

    private func optionRow(item: QuizItem, option: Int) -> some View {
        Button {
            guard !hasAnswered else { return }
            withAnimation(.easeInOut(duration: 0.2)) {
                selection = option
                if option == item.answerIndex { correctCount += 1 }
            }
        } label: {
            HStack(alignment: .top, spacing: 12) {
                Image(systemName: symbol(item: item, option: option))
                    .font(.body)
                    .foregroundStyle(iconColor(item: item, option: option))
                    .frame(width: 22)

                Text(item.options[option])
                    .font(.body)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(12)
            .background(background(item: item, option: option), in: RoundedRectangle(cornerRadius: 12))
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(border(item: item, option: option), lineWidth: selection == option ? 2 : 1)
            )
            .contentShape(RoundedRectangle(cornerRadius: 12))
        }
        .buttonStyle(.plain)
        .allowsHitTesting(!hasAnswered)
        .accessibilityLabel(item.options[option])
        .accessibilityHint(hasAnswered ? "" : "Select this answer")
    }

    private func explanation(_ item: QuizItem) -> some View {
        let correct = selection == item.answerIndex

        return VStack(alignment: .leading, spacing: 6) {
            Label(correct ? "Correct" : "Not this time",
                  systemImage: correct ? "checkmark.circle.fill" : "xmark.circle.fill")
                .font(.subheadline.weight(.bold))
                .foregroundStyle(correct ? .green : .orange)

            Text(item.explanation)
                .font(.subheadline)
                .foregroundStyle(.secondary)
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
            Image(systemName: score >= ProgressState.passingScore ? "rosette" : "arrow.clockwise.circle")
                .font(.system(size: 56))
                .foregroundStyle(score >= ProgressState.passingScore ? .green : .orange)

            Text("\(correctCount) of \(items.count) correct")
                .font(.title2.weight(.bold))

            Text("Score \(score)")
                .font(.headline)
                .foregroundStyle(.secondary)
                .monospacedDigit()

            Text(score >= ProgressState.passingScore
                 ? "Cleared. This lesson will come back for review in a day or two."
                 : "You need \(ProgressState.passingScore) to clear this. Read the explanations and run it again.")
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

    private func advance() {
        withAnimation(.easeInOut(duration: 0.25)) {
            if questionIndex == items.count - 1 {
                isFinished = true
                onScore(score)
            } else {
                questionIndex += 1
                selection = nil
            }
        }
    }

    private func restart() {
        withAnimation(.easeInOut(duration: 0.25)) {
            questionIndex = 0
            selection = nil
            correctCount = 0
            isFinished = false
        }
    }

    // MARK: - Styling

    private func symbol(item: QuizItem, option: Int) -> String {
        guard hasAnswered else { return selection == option ? "largecircle.fill.circle" : "circle" }
        if option == item.answerIndex { return "checkmark.circle.fill" }
        return option == selection ? "xmark.circle.fill" : "circle"
    }

    private func iconColor(item: QuizItem, option: Int) -> Color {
        guard hasAnswered else { return .accentColor }
        if option == item.answerIndex { return .green }
        return option == selection ? .orange : .secondary
    }

    private func background(item: QuizItem, option: Int) -> Color {
        guard hasAnswered else {
            return selection == option ? Color.accentColor.opacity(0.15) : Color.secondary.opacity(0.08)
        }
        if option == item.answerIndex { return Color.green.opacity(0.15) }
        return option == selection ? Color.orange.opacity(0.15) : Color.secondary.opacity(0.06)
    }

    private func border(item: QuizItem, option: Int) -> Color {
        guard hasAnswered else {
            return selection == option ? Color.accentColor : Color.secondary.opacity(0.25)
        }
        if option == item.answerIndex { return .green }
        return option == selection ? .orange : Color.secondary.opacity(0.2)
    }
}
