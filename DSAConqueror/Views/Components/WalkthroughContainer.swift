//
//  WalkthroughContainer.swift
//  DSAConqueror
//
//  Shared shell for every visual walkthrough: intro, the visual itself,
//  narration, transport controls, and a closing checkpoint. Each concrete
//  walkthrough supplies only its frame count and its drawing, so adding one is
//  a few lines rather than another copy of this scaffolding.
//

import SwiftUI

struct CheckpointSpec: Equatable, Sendable {
    let question: String
    let answer: Int
}

struct WalkthroughContainer<Visual: View>: View {

    let intro: String
    let frameCount: Int
    let narration: (Int) -> String
    var checkpoint: CheckpointSpec?
    /// Called once with a 0–100 score when the checkpoint is answered, or when
    /// a walkthrough with no checkpoint is played to the end.
    let onScore: (Int) -> Void
    @ViewBuilder let visual: (Int) -> Visual

    @State private var index = 0
    @State private var isPlaying = false
    @State private var hasScored = false

    private var lastIndex: Int { max(0, frameCount - 1) }
    private var isAtEnd: Bool { frameCount > 0 && index == lastIndex }

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    Text(intro)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)

                    if frameCount == 0 {
                        ContentUnavailableView(
                            "Nothing to show",
                            systemImage: "questionmark.square.dashed",
                            description: Text("This walkthrough has no steps for the current input.")
                        )
                    } else {
                        visual(index)

                        narrationCard

                        HStack {
                            StepCounter(index: index, total: frameCount)
                            Spacer()
                        }

                        StepperControls(index: $index, isPlaying: $isPlaying, lastIndex: lastIndex)

                        VStack(spacing: 0) {
                            if isAtEnd, let checkpoint {
                                CheckpointCard(
                                    question: checkpoint.question,
                                    choices: Checkpoint.choices(correct: checkpoint.answer),
                                    correct: checkpoint.answer,
                                    onResolve: award
                                )
                                .transition(.opacity)
                            }
                        }
                        .id(checkpointAnchor)
                    }
                }
                .padding()
                .frame(maxWidth: 640)
                .frame(maxWidth: .infinity)
            }
            .onChange(of: isAtEnd) { _, reachedEnd in
                guard reachedEnd else { return }
                // A walkthrough with no closing question still counts as done
                // once it has been played through.
                if checkpoint == nil { award(isCorrect: true) }
                withAnimation(.easeInOut(duration: 0.3)) {
                    proxy.scrollTo(checkpointAnchor, anchor: .bottom)
                }
            }
        }
        .autoAdvance(isPlaying: $isPlaying, index: $index, lastIndex: lastIndex)
        .onChange(of: frameCount) { _, _ in
            // Input changed shape — restart rather than land on a stale index.
            isPlaying = false
            withAnimation(.easeInOut(duration: 0.2)) { index = 0 }
        }
    }

    private var checkpointAnchor: String { "checkpoint" }

    private var narrationCard: some View {
        Text(narration(min(index, max(0, frameCount - 1))))
            .font(.subheadline.weight(.medium))
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding()
            .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 14))
            .animation(.easeInOut(duration: 0.2), value: index)
            .accessibilityLabel("Step explanation: \(narration(min(index, max(0, frameCount - 1))))")
    }

    private func award(isCorrect: Bool) {
        guard !hasScored else { return }
        hasScored = true
        onScore(isCorrect ? 100 : 40)
    }
}

// MARK: - Small shared pieces

/// A labelled figure used under the visuals, e.g. "Window sum 16".
struct StatTile: View {

    let title: String
    let value: String
    var tint: Color = .primary

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
            Text(value)
                .font(.title3.weight(.bold))
                .monospacedDigit()
                .foregroundStyle(tint)
                .contentTransition(.numericText())
                .lineLimit(1)
                .minimumScaleFactor(0.6)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 14))
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(title): \(value)")
    }
}

/// Vertical stack rendering — the pending column in bracket matching and the
/// monotonic-stack walkthrough.
struct StackColumnView: View {

    let title: String
    let entries: [String]
    var tint: Color = .accentColor

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)

            if entries.isEmpty {
                Text("empty")
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, minHeight: 44)
                    .background(Color.secondary.opacity(0.08), in: RoundedRectangle(cornerRadius: 10))
            } else {
                // Top of the stack drawn at the top.
                VStack(spacing: 4) {
                    ForEach(Array(entries.enumerated().reversed()), id: \.offset) { position, entry in
                        HStack {
                            Text(entry)
                                .font(.body.weight(.semibold))
                                .monospacedDigit()
                            Spacer()
                            if position == entries.count - 1 {
                                Text("top")
                                    .font(.caption2.weight(.bold))
                                    .foregroundStyle(.secondary)
                            }
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(tint.opacity(position == entries.count - 1 ? 0.24 : 0.10),
                                    in: RoundedRectangle(cornerRadius: 10))
                    }
                }
                .animation(.easeInOut(duration: 0.2), value: entries)
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(title): \(entries.isEmpty ? "empty" : entries.joined(separator: ", "))")
    }
}
