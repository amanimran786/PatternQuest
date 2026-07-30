//
//  StepperControls.swift
//  DSAConqueror
//
//  Transport controls and auto-advance shared by the three stepping levels.
//

import SwiftUI

// MARK: - Auto advance

/// Drives `index` forward while `isPlaying` is true.
///
/// Built on `.task(id:)` so SwiftUI owns the task lifetime: flipping the toggle
/// cancels the in-flight loop instead of leaving it running. The previous
/// hand-rolled `Task { }` could stack several loops on top of each other if the
/// switch was toggled quickly, with each one stepping the same state.
private struct AutoAdvance: ViewModifier {

    @Binding var isPlaying: Bool
    @Binding var index: Int
    let lastIndex: Int
    var interval: Duration = .milliseconds(650)

    func body(content: Content) -> some View {
        content.task(id: isPlaying) {
            guard isPlaying, lastIndex > 0 else {
                if isPlaying { isPlaying = false }
                return
            }

            // Replaying from the end starts over rather than doing nothing.
            if index >= lastIndex { index = 0 }

            while !Task.isCancelled, index < lastIndex {
                try? await Task.sleep(for: interval)
                if Task.isCancelled { return }
                withAnimation(.easeInOut(duration: 0.2)) { index += 1 }
            }
            isPlaying = false
        }
    }
}

extension View {
    func autoAdvance(isPlaying: Binding<Bool>, index: Binding<Int>, lastIndex: Int) -> some View {
        modifier(AutoAdvance(isPlaying: isPlaying, index: index, lastIndex: lastIndex))
    }
}

// MARK: - Transport

struct StepperControls: View {

    @Binding var index: Int
    @Binding var isPlaying: Bool
    let lastIndex: Int

    var body: some View {
        HStack(spacing: 12) {
            Button {
                isPlaying = false
                withAnimation(.easeInOut(duration: 0.2)) { index = 0 }
            } label: {
                Label("Reset", systemImage: "arrow.counterclockwise")
                    .labelStyle(.iconOnly)
                    .frame(width: 44, height: 44)
            }
            .buttonStyle(.bordered)
            .disabled(index == 0 && !isPlaying)
            .accessibilityLabel("Reset to the first step")

            Button {
                isPlaying = false
                withAnimation(.easeInOut(duration: 0.2)) { index = max(0, index - 1) }
            } label: {
                Label("Back", systemImage: "chevron.left")
                    .labelStyle(.iconOnly)
                    .frame(width: 44, height: 44)
            }
            .buttonStyle(.bordered)
            .disabled(index == 0)
            .accessibilityLabel("Previous step")

            Button {
                isPlaying = false
                withAnimation(.easeInOut(duration: 0.2)) { index = min(lastIndex, index + 1) }
            } label: {
                Label("Step", systemImage: "chevron.right")
                    .font(.body.weight(.semibold))
                    .frame(maxWidth: .infinity)
                    .frame(height: 44)
            }
            .buttonStyle(.borderedProminent)
            .disabled(index >= lastIndex)
            .accessibilityLabel("Next step")

            Button {
                isPlaying.toggle()
            } label: {
                Label(isPlaying ? "Pause" : "Play", systemImage: isPlaying ? "pause.fill" : "play.fill")
                    .labelStyle(.iconOnly)
                    .frame(width: 44, height: 44)
            }
            .buttonStyle(.bordered)
            .disabled(lastIndex <= 0)
            .accessibilityLabel(isPlaying ? "Pause auto play" : "Auto play")
        }
    }
}

// MARK: - Step counter

struct StepCounter: View {

    let index: Int
    let total: Int

    var body: some View {
        Text("Step \(min(index + 1, total)) of \(total)")
            .font(.caption.weight(.semibold))
            .foregroundStyle(.secondary)
            .monospacedDigit()
            .accessibilityLabel("Step \(min(index + 1, total)) of \(total)")
    }
}
