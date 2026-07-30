//
//  CheckpointCard.swift
//  DSAConqueror
//
//  Closing question for a visual level. Watching an animation isn't evidence of
//  understanding, so a level is only scored once its checkpoint is answered.
//

import SwiftUI

struct CheckpointCard: View {

    let question: String
    let choices: [Int]
    let correct: Int
    /// Called once, the first time an answer is submitted.
    let onResolve: (Bool) -> Void

    @State private var picked: Int?

    private var isResolved: Bool { picked != nil }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Checkpoint", systemImage: "flag.checkered")
                .font(.caption.weight(.bold))
                .foregroundStyle(.secondary)

            Text(question)
                .font(.headline)
                .fixedSize(horizontal: false, vertical: true)

            ViewThatFits(in: .horizontal) {
                HStack(spacing: 8) { choiceButtons }
                VStack(spacing: 8) { choiceButtons }
            }

            if let picked {
                Label(
                    picked == correct
                        ? "Correct — the answer is \(correct)."
                        : "Not quite. The answer is \(correct).",
                    systemImage: picked == correct ? "checkmark.circle.fill" : "xmark.circle.fill"
                )
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(picked == correct ? .green : .orange)
                .transition(.opacity)
            }
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 16))
    }

    @ViewBuilder
    private var choiceButtons: some View {
        ForEach(choices, id: \.self) { choice in
            Button {
                guard !isResolved else { return }
                withAnimation(.easeInOut(duration: 0.2)) { picked = choice }
                onResolve(choice == correct)
            } label: {
                Text("\(choice)")
                    .font(.body.weight(.semibold))
                    .monospacedDigit()
                    .frame(maxWidth: .infinity)
                    .frame(height: 44)
            }
            .buttonStyle(.bordered)
            .tint(tint(for: choice))
            // Not `.disabled` — that greys out the whole row and hides which
            // answer was right. Blocking hits keeps the result legible.
            .allowsHitTesting(!isResolved)
            .accessibilityLabel("Answer \(choice)")
            .accessibilityAddTraits(isResolved && choice == correct ? [.isSelected] : [])
        }
    }

    private func tint(for choice: Int) -> Color {
        guard let picked else { return .accentColor }
        if choice == correct { return .green }
        return choice == picked ? .orange : .secondary
    }
}

#Preview {
    CheckpointCard(
        question: "What was the maximum window sum?",
        choices: Checkpoint.choices(correct: 16),
        correct: 16,
        onResolve: { _ in }
    )
    .padding()
}
