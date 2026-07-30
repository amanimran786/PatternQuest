//
//  StructureWalkthroughs.swift
//  DSAConqueror
//
//  Grid, tree, list and graph walkthroughs.
//

import SwiftUI

// MARK: - Grid search

struct GridSearchWalkthrough: View {

    let breadthFirst: Bool
    let onScore: (Int) -> Void

    private var maze: Grid { WalkthroughSamples.maze }

    private var frames: [TraversalFrame] {
        breadthFirst
            ? GridTraversalEngine.breadthFirstFrames(maze)
            : GridTraversalEngine.depthFirstFrames(maze)
    }

    var body: some View {
        WalkthroughContainer(
            intro: breadthFirst
                ? "BFS takes from the front of the queue, so it finishes every cell at distance d before touching anything at d+1. The first time it reaches the goal, it has taken a shortest route."
                : "DFS takes from the top of the stack, so it commits to one corridor until it dead-ends. It finds a route, but makes no attempt to keep it short — compare the step count with BFS.",
            frameCount: frames.count,
            narration: { frames.indices.contains($0) ? frames[$0].narration : "" },
            checkpoint: breadthFirst
                ? CheckpointSpec(
                    question: "How many steps long was the shortest path BFS found?",
                    answer: WalkthroughSamples.shortestMazePath
                  )
                : CheckpointSpec(
                    question: "How many cells did DFS visit before reaching the goal?",
                    answer: WalkthroughSamples.depthFirstVisits
                  ),
            onScore: onScore
        ) { index in
            let frame = frames.indices.contains(index) ? frames[index] : nil

            VStack(alignment: .leading, spacing: 14) {
                GridBoardView(
                    grid: maze,
                    visited: Set(frame?.visited ?? []),
                    pending: Set(frame?.pending ?? []),
                    path: Set(frame?.pathSoFar ?? []),
                    current: frame?.current
                )

                HStack(spacing: 12) {
                    StatTile(title: "Visited", value: "\(frame?.visited.count ?? 0)")
                    StatTile(
                        title: breadthFirst ? "In queue" : "On stack",
                        value: "\(frame?.pending.count ?? 0)"
                    )
                    StatTile(
                        title: "Path length",
                        value: "\(max(0, (frame?.pathSoFar.count ?? 1) - 1))",
                        tint: frame?.reachedGoal == true ? .green : .primary
                    )
                }
            }
        }
    }
}

// MARK: - Balanced brackets

struct BracketWalkthrough: View {

    let onScore: (Int) -> Void

    private var text: String { WalkthroughSamples.bracketText }
    private var characters: [Character] { Array(text) }
    private var frames: [BracketFrame] { BracketEngine.frames(text) }

    var body: some View {
        WalkthroughContainer(
            intro: "Every opening bracket is pushed; every closing bracket must match the most recent unmatched opener. Leftovers at the end mean something was never closed.",
            frameCount: frames.count,
            narration: { frames.indices.contains($0) ? frames[$0].narration : "" },
            checkpoint: CheckpointSpec(
                question: "What was the deepest the stack ever got?",
                answer: WalkthroughSamples.maxBracketDepth
            ),
            onScore: onScore
        ) { index in
            let frame = frames.indices.contains(index) ? frames[index] : nil

            VStack(alignment: .leading, spacing: 14) {
                HStack(spacing: 6) {
                    ForEach(characters.indices, id: \.self) { position in
                        let isCursor = position == frame?.cursor
                        Text(String(characters[position]))
                            .font(.system(size: 22, weight: .bold, design: .monospaced))
                            .frame(width: 34, height: 44)
                            .background(
                                RoundedRectangle(cornerRadius: 8)
                                    .fill(isCursor
                                          ? (frame?.isFailure == true ? Color.orange.opacity(0.30) : Color.accentColor.opacity(0.25))
                                          : Color.secondary.opacity(0.10))
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 8)
                                    .stroke(isCursor ? (frame?.isFailure == true ? Color.orange : Color.accentColor) : Color.clear,
                                            lineWidth: 2)
                            )
                            .accessibilityLabel("Character \(characters[position])\(isCursor ? ", current" : "")")
                    }
                }
                .animation(.easeInOut(duration: 0.2), value: frame?.cursor)

                StackColumnView(title: "Open brackets", entries: frame?.stack ?? [])
            }
        }
    }
}

// MARK: - Linked list

struct LinkedListWalkthrough: View {

    let onScore: (Int) -> Void

    private var list: LinkedListSpec { WalkthroughSamples.cyclicList }
    private var frames: [ListFrame] { LinkedListEngine.cycleFrames(list) }

    var body: some View {
        WalkthroughContainer(
            intro: "Slow moves one node per round, fast moves two. Inside a loop the gap closes by exactly one each round, so a meeting is guaranteed — and reaching nil proves there is no loop.",
            frameCount: frames.count,
            narration: { frames.indices.contains($0) ? frames[$0].narration : "" },
            checkpoint: CheckpointSpec(
                question: "How many rounds passed before the two pointers met?",
                answer: WalkthroughSamples.cycleRounds
            ),
            onScore: onScore
        ) { index in
            let frame = frames.indices.contains(index) ? frames[index] : nil

            VStack(alignment: .leading, spacing: 14) {
                NodeChainView(list: list, slow: frame?.slow ?? 0, fast: frame?.fast)

                HStack(spacing: 12) {
                    StatTile(title: "Slow at", value: "\(frame?.slow ?? 0)")
                    StatTile(title: "Fast at", value: frame?.fast.map(String.init) ?? "nil")
                    StatTile(
                        title: "Met",
                        value: frame?.met == true ? "yes" : "no",
                        tint: frame?.met == true ? .green : .primary
                    )
                }
            }
        }
    }
}

// MARK: - Tree traversal

struct TreeWalkthrough: View {

    let onScore: (Int) -> Void

    @State private var order: TreeTraversalOrder = .inOrder

    private var tree: BinaryTree { WalkthroughSamples.tree }
    private var frames: [TreeFrame] { TreeTraversalEngine.frames(tree, order: order) }

    var body: some View {
        WalkthroughContainer(
            intro: "The same tree under all four traversals. Switch between them and watch which one produces sorted output — this tree is a binary search tree.",
            frameCount: frames.count,
            narration: { frames.indices.contains($0) ? frames[$0].narration : "" },
            checkpoint: CheckpointSpec(
                question: "What is the height of this tree, counting nodes?",
                answer: WalkthroughSamples.treeHeight
            ),
            onScore: onScore
        ) { index in
            let frame = frames.indices.contains(index) ? frames[index] : nil

            VStack(alignment: .leading, spacing: 14) {
                Picker("Traversal", selection: $order) {
                    ForEach(TreeTraversalOrder.allCases) { option in
                        Text(option.title).tag(option)
                    }
                }
                .pickerStyle(.segmented)
                .accessibilityLabel("Traversal order")

                Text(order.shape)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)

                TreeDiagramView(
                    tree: tree,
                    visitedSlots: frame?.visitedSlots ?? [],
                    currentSlot: frame?.slot
                )

                let visited = (frame?.visitedSlots ?? []).compactMap { tree.value(at: $0) }
                Text("Output: " + (visited.isEmpty ? "—" : visited.map(String.init).joined(separator: ", ")))
                    .font(.subheadline.weight(.semibold))
                    .monospacedDigit()
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(10)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(
                        (order == .inOrder && visited == visited.sorted() ? Color.green : Color.secondary).opacity(0.12),
                        in: RoundedRectangle(cornerRadius: 12)
                    )
                    .accessibilityLabel("Output so far: \(visited.map(String.init).joined(separator: ", "))")
            }
        }
        .id(order)
    }
}

// MARK: - Union find

struct UnionFindWalkthrough: View {

    let onScore: (Int) -> Void

    private var frames: [UnionFrame] {
        UnionFindEngine.frames(count: WalkthroughSamples.unionElementCount, unions: WalkthroughSamples.unionPairs)
    }

    var body: some View {
        WalkthroughContainer(
            intro: "Each element points at a parent, and the root names the set. Watch for the union that changes nothing — in an undirected graph, that edge is a cycle.",
            frameCount: frames.count,
            narration: { frames.indices.contains($0) ? frames[$0].narration : "" },
            checkpoint: CheckpointSpec(
                question: "How many separate components were left at the end?",
                answer: WalkthroughSamples.unionComponentsRemaining
            ),
            onScore: onScore
        ) { index in
            let frame = frames.indices.contains(index) ? frames[index] : nil

            VStack(alignment: .leading, spacing: 14) {
                Text("parent[i] — an element pointing at itself is a root")
                    .font(.caption).foregroundStyle(.secondary)

                ArrayStripView(
                    values: frame?.parent ?? [],
                    emphasis: { position in
                        guard let frame else { return .idle }
                        if frame.pair.contains(position) { return frame.didMerge ? .success : .eliminated }
                        return frame.parent.indices.contains(position) && frame.parent[position] == position ? .active : .idle
                    },
                    marker: { position in
                        guard let frame, frame.parent.indices.contains(position) else { return "" }
                        return frame.parent[position] == position ? "root" : ""
                    },
                    focusIndex: frame?.pair.first
                )

                HStack(spacing: 12) {
                    StatTile(title: "Components", value: "\(frame?.componentCount ?? 0)")
                    StatTile(
                        title: "Last union",
                        value: frame.map { $0.pair.isEmpty ? "—" : "\($0.pair[0])–\($0.pair[1])" } ?? "—",
                        tint: frame?.didMerge == false && frame?.pair.isEmpty == false ? .orange : .primary
                    )
                }
            }
        }
    }
}

// MARK: - Topological sort

struct TopologicalWalkthrough: View {

    let onScore: (Int) -> Void

    private var graph: GraphSpec { WalkthroughSamples.courseGraph }
    private var frames: [TopologicalFrame] { TopologicalSortEngine.frames(graph) }

    var body: some View {
        WalkthroughContainer(
            intro: "Repeatedly take a course with no unmet prerequisites, emit it, and remove its edges. If anything is left when nothing is free, the prerequisites form a cycle.",
            frameCount: frames.count,
            narration: { frames.indices.contains($0) ? frames[$0].narration : "" },
            checkpoint: CheckpointSpec(
                question: "How many courses had no prerequisites at the start?",
                answer: WalkthroughSamples.topologicalFreeAtStart
            ),
            onScore: onScore
        ) { index in
            let frame = frames.indices.contains(index) ? frames[index] : nil

            VStack(alignment: .leading, spacing: 10) {
                ForEach(0..<graph.nodeCount, id: \.self) { node in
                    row(node: node, frame: frame)
                }

                if let frame, !frame.emitted.isEmpty {
                    Text("Order so far: " + frame.emitted.map { graph.nodeNames[$0] }.joined(separator: " → "))
                        .font(.footnote.weight(.semibold))
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(10)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Color.green.opacity(0.12), in: RoundedRectangle(cornerRadius: 12))
                }
            }
        }
    }

    private func row(node: Int, frame: TopologicalFrame?) -> some View {
        let emitted = frame?.emitted.contains(node) ?? false
        let ready = frame?.ready.contains(node) ?? false
        let degree = frame?.degrees.indices.contains(node) == true ? frame!.degrees[node] : 0

        return HStack(spacing: 10) {
            Image(systemName: emitted ? "checkmark.circle.fill" : (ready ? "circle.circle" : "circle.dashed"))
                .foregroundStyle(emitted ? .green : (ready ? .accentColor : .secondary))

            Text(graph.nodeNames[node])
                .font(.subheadline.weight(emitted ? .semibold : .regular))
                .strikethrough(emitted, color: .secondary)
                .frame(maxWidth: .infinity, alignment: .leading)

            Text(emitted ? "done" : "waiting on \(degree)")
                .font(.caption.weight(.semibold))
                .monospacedDigit()
                .foregroundStyle(.secondary)
        }
        .padding(10)
        .background(
            (emitted ? Color.green : (ready ? Color.accentColor : Color.secondary)).opacity(0.10),
            in: RoundedRectangle(cornerRadius: 12)
        )
        .animation(.easeInOut(duration: 0.2), value: emitted)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(graph.nodeNames[node]), \(emitted ? "emitted" : "waiting on \(degree) prerequisites")")
    }
}

// MARK: - DP table

struct DPTableWalkthrough: View {

    let onScore: (Int) -> Void

    private var left: String { WalkthroughSamples.lcsLeft }
    private var right: String { WalkthroughSamples.lcsRight }
    private var frames: [DPFrame] { DPTableEngine.lcsFrames(left, right) }

    var body: some View {
        WalkthroughContainer(
            intro: "Longest common subsequence of \"\(left)\" and \"\(right)\". On a match take the diagonal and add one; otherwise carry the better of above and left.",
            frameCount: frames.count,
            narration: { frames.indices.contains($0) ? frames[$0].narration : "" },
            checkpoint: CheckpointSpec(
                question: "What is the length of the longest common subsequence?",
                answer: WalkthroughSamples.lcsLength
            ),
            onScore: onScore
        ) { index in
            let frame = frames.indices.contains(index) ? frames[index] : nil

            VStack(alignment: .leading, spacing: 12) {
                if let frame {
                    DPGridView(
                        table: frame.table,
                        rowLabels: ["∅"] + Array(left).map(String.init),
                        columnLabels: ["∅"] + Array(right).map(String.init),
                        filling: frame.filling,
                        dependencies: frame.dependencies
                    )

                    HStack(spacing: 12) {
                        StatTile(
                            title: "Current cell",
                            value: frame.filling.map { "\($0.value)" } ?? "—",
                            tint: frame.isMatch ? .green : .primary
                        )
                        StatTile(title: "Answer so far", value: "\(frame.table.last?.last ?? 0)")
                    }
                }
            }
        }
    }
}
