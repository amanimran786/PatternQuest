//
//  ArrayWalkthroughs.swift
//  DSAConqueror
//
//  The array-shaped walkthroughs. Each supplies its frames and its drawing;
//  WalkthroughContainer owns stepping, narration, scoring and the checkpoint.
//

import SwiftUI

// MARK: - Sliding window

struct SlidingWindowWalkthrough: View {

    let onScore: (Int) -> Void

    @State private var k = WalkthroughSamples.defaultWindowSize

    private var values: [Int] { WalkthroughSamples.windowValues }
    private var frames: [WindowFrame] { SlidingWindowEngine.frames(values: values, k: k) }

    var body: some View {
        WalkthroughContainer(
            intro: "Find the largest sum of any \(k) neighbouring values. Each step drops the value leaving the window and adds the one entering it — the middle is never re-added.",
            frameCount: frames.count,
            narration: { narration(at: $0) },
            checkpoint: CheckpointSpec(
                question: "Across every window of \(k), what was the largest sum?",
                answer: DSAAlgorithms.maxWindowSum(values: values, k: k) ?? 0
            ),
            onScore: onScore
        ) { index in
            VStack(alignment: .leading, spacing: 14) {
                Stepper(value: $k, in: 1...values.count) {
                    HStack(spacing: 6) {
                        Text("Window size").font(.subheadline)
                        Text("k = \(k)").font(.subheadline.weight(.bold)).monospacedDigit()
                    }
                }
                .accessibilityLabel("Window size k, currently \(k)")

                let frame = frames.indices.contains(index) ? frames[index] : nil

                ArrayStripView(
                    values: values,
                    emphasis: { position in
                        guard let frame, (frame.left...frame.right).contains(position) else { return .idle }
                        return frame.isRecord ? .success : .active
                    },
                    marker: { position in
                        guard let frame else { return "" }
                        if frame.left == frame.right && position == frame.left { return "L R" }
                        if position == frame.left { return "L" }
                        if position == frame.right { return "R" }
                        return ""
                    },
                    focusIndex: frame?.right
                )

                HStack(spacing: 12) {
                    StatTile(
                        title: "Window sum",
                        value: frame.map { "\($0.sum)" } ?? "—",
                        tint: frame?.isRecord == true ? .green : .primary
                    )
                    StatTile(title: "Best so far", value: frame.map { "\($0.bestSoFar)" } ?? "—")
                }
            }
        }
        // A different k is a different question, so the checkpoint restarts.
        .id(k)
    }

    private func narration(at index: Int) -> String {
        guard frames.indices.contains(index) else { return "Choose a window size that fits the array." }
        let frame = frames[index]
        if index == 0 {
            return "Seed the first window: sum the first \(k) values directly. Every later window reuses this total."
        }
        let entering = values[frame.right]
        let leaving = values[frame.left - 1]
        return "Add \(entering) entering on the right, subtract \(leaving) leaving on the left — two operations instead of \(k)."
    }
}

// MARK: - Two pointers

struct TwoPointersWalkthrough: View {

    let onScore: (Int) -> Void

    private var values: [Int] { WalkthroughSamples.pointerValues }
    private var target: Int { WalkthroughSamples.pointerTarget }
    private var frames: [PointerFrame] { TwoPointerEngine.frames(values: values, target: target) }

    var body: some View {
        WalkthroughContainer(
            intro: "The array is sorted, so the sum of the two ends tells you which way to move: too small and L steps right, too large and R steps left.",
            frameCount: frames.count,
            narration: { frames.indices.contains($0) ? frames[$0].verdict.explanation : "" },
            checkpoint: CheckpointSpec(
                question: "How many comparisons did it take to find the pair?",
                answer: frames.count
            ),
            onScore: onScore
        ) { index in
            let frame = frames.indices.contains(index) ? frames[index] : nil

            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    Label("Target \(target)", systemImage: "target")
                        .font(.headline).monospacedDigit()
                    Spacer()
                    if let frame {
                        Text("L + R = \(frame.sum)")
                            .font(.headline).monospacedDigit()
                            .foregroundStyle(frame.verdict == .found ? .green : .secondary)
                            .contentTransition(.numericText())
                    }
                }
                .padding()
                .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 14))

                ArrayStripView(
                    values: values,
                    emphasis: { position in
                        guard let frame else { return .idle }
                        guard position == frame.left || position == frame.right else {
                            return (frame.left...frame.right).contains(position) ? .idle : .eliminated
                        }
                        return frame.verdict == .found ? .success : .active
                    },
                    marker: { position in
                        guard let frame else { return "" }
                        if position == frame.left && position == frame.right { return "L R" }
                        if position == frame.left { return "L" }
                        if position == frame.right { return "R" }
                        return ""
                    },
                    focusIndex: frame?.right
                )
            }
        }
    }
}

// MARK: - Binary search

struct BinarySearchWalkthrough: View {

    let onScore: (Int) -> Void

    private var values: [Int] { WalkthroughSamples.searchValues }
    private var target: Int { WalkthroughSamples.searchTarget }
    private var frames: [SearchFrame] { BinarySearchEngine.frames(values: values, target: target) }

    var body: some View {
        WalkthroughContainer(
            intro: "Every comparison against the middle element rules out half of what is left. Ten values need at most four checks.",
            frameCount: frames.count,
            narration: { frames.indices.contains($0) ? frames[$0].verdict.explanation : "" },
            checkpoint: CheckpointSpec(
                question: "How many comparisons did it take to find \(target) among \(values.count) values?",
                answer: frames.count
            ),
            onScore: onScore
        ) { index in
            let frame = frames.indices.contains(index) ? frames[index] : nil

            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    Label("Target \(target)", systemImage: "target")
                        .font(.headline).monospacedDigit()
                    Spacer()
                    if let frame {
                        Text("still in range: \(frame.high - frame.low + 1)")
                            .font(.subheadline.weight(.semibold)).monospacedDigit()
                            .foregroundStyle(.secondary)
                            .contentTransition(.numericText())
                    }
                }
                .padding()
                .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 14))

                ArrayStripView(
                    values: values,
                    emphasis: { position in
                        guard let frame else { return .idle }
                        if frame.isEliminated(position) { return .eliminated }
                        guard position == frame.mid else { return .idle }
                        return frame.verdict == .hit ? .success : .active
                    },
                    marker: { position in
                        guard let frame else { return "" }
                        var parts: [String] = []
                        if position == frame.low { parts.append("lo") }
                        if position == frame.mid { parts.append("mid") }
                        if position == frame.high { parts.append("hi") }
                        return parts.joined(separator: " ")
                    },
                    focusIndex: frame?.mid
                )
            }
        }
    }
}

// MARK: - Prefix sums

struct PrefixSumWalkthrough: View {

    let onScore: (Int) -> Void

    private var values: [Int] { WalkthroughSamples.prefixValues }
    private var lower: Int { WalkthroughSamples.prefixQueryLower }
    private var upper: Int { WalkthroughSamples.prefixQueryUpper }
    private var frames: [PrefixFrame] { PrefixSumEngine.frames(values: values) }

    var body: some View {
        WalkthroughContainer(
            intro: "Build the running totals once. Afterwards any range sum is a single subtraction, no matter how long the range is.",
            frameCount: frames.count,
            narration: { frames.indices.contains($0) ? frames[$0].narration : "" },
            checkpoint: CheckpointSpec(
                question: "Using the finished table, what is the sum of values \(lower) through \(upper)?",
                answer: DSAAlgorithms.rangeSum(values, from: lower, to: upper) ?? 0
            ),
            onScore: onScore
        ) { index in
            let frame = frames.indices.contains(index) ? frames[index] : nil

            VStack(alignment: .leading, spacing: 14) {
                Text("Source").font(.caption.weight(.semibold)).foregroundStyle(.secondary)
                ArrayStripView(
                    values: values,
                    emphasis: { $0 == frame?.absorbing ? .active : .idle },
                    marker: { $0 == frame?.absorbing ? "+" : "" },
                    focusIndex: frame?.absorbing
                )

                Text("Prefix").font(.caption.weight(.semibold)).foregroundStyle(.secondary)
                ArrayStripView(
                    values: frame?.sums ?? [0],
                    emphasis: { position in
                        guard let frame else { return .idle }
                        return position == frame.sums.count - 1 ? .success : .idle
                    },
                    focusIndex: frame.map { $0.sums.count - 1 }
                )

                if index == frames.count - 1,
                   let query = PrefixSumEngine.queryNarration(values: values, from: lower, to: upper) {
                    Text(query)
                        .font(.footnote.weight(.semibold))
                        .monospacedDigit()
                        .padding(10)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Color.green.opacity(0.12), in: RoundedRectangle(cornerRadius: 12))
                }
            }
        }
    }
}

// MARK: - Monotonic stack

struct MonotonicStackWalkthrough: View {

    let onScore: (Int) -> Void

    private var values: [Int] { WalkthroughSamples.monotonicValues }
    private var frames: [MonotonicFrame] { MonotonicStackEngine.frames(values: values) }

    var body: some View {
        WalkthroughContainer(
            intro: "Find the next strictly greater value to the right of every element. Indices wait on the stack until something bigger arrives and answers them.",
            frameCount: frames.count,
            narration: { frames.indices.contains($0) ? frames[$0].narration : "" },
            checkpoint: CheckpointSpec(
                question: "How many values ended with no greater element to their right?",
                answer: WalkthroughSamples.monotonicUnanswered
            ),
            onScore: onScore
        ) { index in
            let frame = frames.indices.contains(index) ? frames[index] : nil

            VStack(alignment: .leading, spacing: 14) {
                ArrayStripView(
                    values: values,
                    emphasis: { position in
                        guard let frame else { return .idle }
                        if frame.resolved.indices.contains(position), frame.resolved[position] != nil { return .success }
                        if frame.stack.contains(position) { return .active }
                        return .idle
                    },
                    marker: { position in
                        guard let frame, position == frame.cursor else { return "" }
                        return "▲"
                    },
                    focusIndex: frame?.cursor
                )

                StackColumnView(
                    title: "Waiting on the stack (index: value)",
                    entries: (frame?.stack ?? []).map { "\($0): \(values[$0])" }
                )

                if let frame {
                    Text("Answers so far: " + frame.resolved.enumerated()
                        .map { "\(values[$0.offset])→\($0.element.map(String.init) ?? "—")" }
                        .joined(separator: "  "))
                        .font(.footnote.weight(.medium))
                        .monospacedDigit()
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
    }
}

// MARK: - Heap

struct HeapWalkthrough: View {

    let onScore: (Int) -> Void

    private var frames: [HeapFrame] {
        HeapEngine.insertFrames(heap: WalkthroughSamples.heapSlots, inserting: WalkthroughSamples.heapInsertValue)
    }

    var body: some View {
        WalkthroughContainer(
            intro: "Inserting \(WalkthroughSamples.heapInsertValue) into a max-heap. It goes at the end to keep the tree complete, then climbs while it beats its parent.",
            frameCount: frames.count,
            narration: { frames.indices.contains($0) ? frames[$0].narration : "" },
            checkpoint: CheckpointSpec(
                question: "How many swaps did the new value need?",
                answer: WalkthroughSamples.heapSwaps
            ),
            onScore: onScore
        ) { index in
            let frame = frames.indices.contains(index) ? frames[index] : nil

            VStack(alignment: .leading, spacing: 14) {
                Text("Heap as an array — index i has parent (i−1)/2")
                    .font(.caption).foregroundStyle(.secondary)

                ArrayStripView(
                    values: frame?.slots ?? [],
                    emphasis: { position in
                        guard let frame else { return .idle }
                        if position == frame.active { return frame.didSwap ? .success : .active }
                        if position == frame.comparedWith { return .active }
                        return .idle
                    },
                    marker: { position in
                        guard let frame else { return "" }
                        if position == frame.active { return "new" }
                        if position == frame.comparedWith { return "cmp" }
                        return ""
                    },
                    focusIndex: frame?.active
                )

                if let frame {
                    TreeDiagramView(
                        tree: BinaryTree(slots: frame.slots.map { Optional($0) }),
                        visitedSlots: [],
                        currentSlot: frame.active
                    )
                }
            }
        }
    }
}

// MARK: - Merge sort

struct MergeSortWalkthrough: View {

    let onScore: (Int) -> Void

    private var frames: [MergeFrame] { MergeSortEngine.frames(values: WalkthroughSamples.mergeValues) }

    var body: some View {
        WalkthroughContainer(
            intro: "Split until every piece has one element, then merge sorted halves back together. Each merge is a single linear pass because both inputs are already ordered.",
            frameCount: frames.count,
            narration: { frames.indices.contains($0) ? frames[$0].narration : "" },
            checkpoint: CheckpointSpec(
                question: "How many merge operations did sorting \(WalkthroughSamples.mergeValues.count) values take?",
                answer: WalkthroughSamples.mergeCount
            ),
            onScore: onScore
        ) { index in
            let frame = frames.indices.contains(index) ? frames[index] : nil

            VStack(alignment: .leading, spacing: 12) {
                if let frame {
                    Text("Depth \(frame.depth)")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(.secondary)

                    Text("Left").font(.caption).foregroundStyle(.secondary)
                    ArrayStripView(values: frame.leftHalf, emphasis: { _ in .active })

                    Text("Right").font(.caption).foregroundStyle(.secondary)
                    ArrayStripView(values: frame.rightHalf, emphasis: { _ in .active })

                    Text("Merged").font(.caption).foregroundStyle(.secondary)
                    ArrayStripView(values: frame.merged, emphasis: { _ in .success })
                }
            }
        }
    }
}
