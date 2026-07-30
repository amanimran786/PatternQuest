//
//  StructureEngines.swift
//  DSAConqueror
//
//  Walkthroughs for the pointer-shaped structures: stacks, linked lists, trees
//  and DP tables.
//

import Foundation

// MARK: - Balanced brackets

struct BracketFrame: Equatable, Sendable, Identifiable {
    let index: Int
    let cursor: Int
    let stack: [String]
    let isFailure: Bool
    let narration: String

    var id: Int { index }
}

enum BracketEngine {

    static func frames(_ text: String) -> [BracketFrame] {
        let closers: [Character: Character] = [")": "(", "]": "[", "}": "{"]
        let characters = Array(text)

        var frames: [BracketFrame] = []
        var stack: [Character] = []

        for (position, character) in characters.enumerated() {
            if "([{".contains(character) {
                stack.append(character)
                frames.append(
                    BracketFrame(
                        index: frames.count,
                        cursor: position,
                        stack: stack.map(String.init),
                        isFailure: false,
                        narration: "Opening \(character) — push it and remember we owe a match."
                    )
                )
            } else if let expected = closers[character] {
                let top = stack.popLast()
                let matched = top == expected
                frames.append(
                    BracketFrame(
                        index: frames.count,
                        cursor: position,
                        stack: stack.map(String.init),
                        isFailure: !matched,
                        narration: matched
                            ? "Closing \(character) matches the most recent \(expected) — pop it."
                            : (top == nil
                                ? "Closing \(character) with nothing open — unbalanced."
                                : "Closing \(character) does not match \(top!) — brackets must nest, not overlap.")
                    )
                )
                if !matched { return frames }
            }
        }

        frames.append(
            BracketFrame(
                index: frames.count,
                cursor: max(0, characters.count - 1),
                stack: stack.map(String.init),
                isFailure: !stack.isEmpty,
                narration: stack.isEmpty
                    ? "End of input with an empty stack — balanced."
                    : "End of input but \(stack.count) bracket(s) never closed — unbalanced."
            )
        )
        return frames
    }
}

// MARK: - Fast and slow pointers

struct ListFrame: Equatable, Sendable, Identifiable {
    let index: Int
    let slow: Int
    let fast: Int?
    let met: Bool
    let narration: String

    var id: Int { index }
}

enum LinkedListEngine {

    /// Floyd's cycle detection, one frame per round.
    static func cycleFrames(_ list: LinkedListSpec) -> [ListFrame] {
        guard list.hasNode(0) else { return [] }

        var frames: [ListFrame] = [
            ListFrame(
                index: 0,
                slow: 0,
                fast: 0,
                met: false,
                narration: "Both pointers start at the head. Slow takes one step per round, fast takes two."
            )
        ]

        var slow = 0
        var fast = 0

        while true {
            guard let slowNext = list.nextIndex(after: slow) else {
                frames.append(
                    ListFrame(
                        index: frames.count,
                        slow: slow,
                        fast: nil,
                        met: false,
                        narration: "A pointer ran off the end. Reaching nil proves there is no cycle."
                    )
                )
                return frames
            }
            guard let once = list.nextIndex(after: fast),
                  let twice = list.nextIndex(after: once) else {
                frames.append(
                    ListFrame(
                        index: frames.count,
                        slow: slowNext,
                        fast: nil,
                        met: false,
                        narration: "Fast ran off the end. Reaching nil proves there is no cycle."
                    )
                )
                return frames
            }

            slow = slowNext
            fast = twice

            let met = slow == fast
            frames.append(
                ListFrame(
                    index: frames.count,
                    slow: slow,
                    fast: fast,
                    met: met,
                    narration: met
                        ? "The pointers landed on the same node. In a loop the gap closes by one each round, so a meeting is guaranteed — there is a cycle."
                        : "Slow is at \(slow), fast at \(fast). The gap between them changes by one every round."
                )
            )
            if met { return frames }
        }
    }
}

// MARK: - Tree traversal

struct TreeFrame: Equatable, Sendable, Identifiable {
    let index: Int
    let slot: Int
    let visitedSlots: [Int]
    let narration: String

    var id: Int { index }
}

enum TreeTraversalEngine {

    static func frames(_ tree: BinaryTree, order: TreeTraversalOrder) -> [TreeFrame] {
        let visits = TreeAlgorithms.traversal(tree, order: order)

        return visits.enumerated().map { position, slot in
            TreeFrame(
                index: position,
                slot: slot,
                visitedSlots: Array(visits.prefix(position + 1)),
                narration: narration(for: order, tree: tree, slot: slot, position: position, total: visits.count)
            )
        }
    }

    private static func narration(
        for order: TreeTraversalOrder,
        tree: BinaryTree,
        slot: Int,
        position: Int,
        total: Int
    ) -> String {
        let value = tree.value(at: slot).map(String.init) ?? "?"

        if position == 0 {
            switch order {
            case .preOrder: return "Visit \(value) on the way down, before either subtree."
            case .inOrder: return "Descend left as far as possible first — \(value) is the leftmost node."
            case .postOrder: return "Both children are done before a node is visited, so the deepest-left node \(value) comes first."
            case .levelOrder: return "Start at the root \(value) and work down one level at a time."
            }
        }
        if position == total - 1 {
            switch order {
            case .preOrder: return "Last node: \(value). Pre-order output can rebuild the tree."
            case .inOrder: return "Last node: \(value). For a BST this output is sorted."
            case .postOrder: return "Last node: \(value) — the root, visited only once everything below it is done."
            case .levelOrder: return "Last node: \(value), the deepest and rightmost."
            }
        }
        return "Visit \(value)."
    }
}

// MARK: - DP table

struct DPCell: Equatable, Sendable {
    let row: Int
    let column: Int
    let value: Int
}

struct DPFrame: Equatable, Sendable, Identifiable {
    let index: Int
    let table: [[Int]]
    let filling: DPCell?
    /// Cells the current one was computed from.
    let dependencies: [DPCell]
    let isMatch: Bool
    let narration: String

    var id: Int { index }
}

enum DPTableEngine {

    /// Longest common subsequence, one frame per cell filled.
    static func lcsFrames(_ left: String, _ right: String) -> [DPFrame] {
        let a = Array(left)
        let b = Array(right)
        guard !a.isEmpty, !b.isEmpty else { return [] }

        var table = [[Int]](repeating: [Int](repeating: 0, count: b.count + 1), count: a.count + 1)
        var frames: [DPFrame] = [
            DPFrame(
                index: 0,
                table: table,
                filling: nil,
                dependencies: [],
                isMatch: false,
                narration: "Row 0 and column 0 stay 0: an empty string shares nothing with anything."
            )
        ]

        for row in 1...a.count {
            for column in 1...b.count {
                let matched = a[row - 1] == b[column - 1]
                let dependencies: [DPCell]

                if matched {
                    table[row][column] = table[row - 1][column - 1] + 1
                    dependencies = [DPCell(row: row - 1, column: column - 1, value: table[row - 1][column - 1])]
                } else {
                    table[row][column] = max(table[row - 1][column], table[row][column - 1])
                    dependencies = [
                        DPCell(row: row - 1, column: column, value: table[row - 1][column]),
                        DPCell(row: row, column: column - 1, value: table[row][column - 1])
                    ]
                }

                frames.append(
                    DPFrame(
                        index: frames.count,
                        table: table,
                        filling: DPCell(row: row, column: column, value: table[row][column]),
                        dependencies: dependencies,
                        isMatch: matched,
                        narration: matched
                            ? "'\(a[row - 1])' matches '\(b[column - 1])' — take the diagonal and add 1."
                            : "'\(a[row - 1])' ≠ '\(b[column - 1])' — carry the better of above and left."
                    )
                )
            }
        }
        return frames
    }

    /// House robber: a 1D table where each cell asks "take this one or skip it?"
    static func maxNonAdjacentFrames(_ values: [Int]) -> [DPFrame] {
        guard !values.isEmpty else { return [] }

        var best = [Int](repeating: 0, count: values.count)
        var frames: [DPFrame] = []

        for position in values.indices {
            let skip = position >= 1 ? best[position - 1] : 0
            let take = values[position] + (position >= 2 ? best[position - 2] : 0)
            best[position] = max(skip, take)

            var dependencies: [DPCell] = []
            if position >= 1 { dependencies.append(DPCell(row: 0, column: position - 1, value: best[position - 1])) }
            if position >= 2 { dependencies.append(DPCell(row: 0, column: position - 2, value: best[position - 2])) }

            frames.append(
                DPFrame(
                    index: frames.count,
                    table: [best],
                    filling: DPCell(row: 0, column: position, value: best[position]),
                    dependencies: dependencies,
                    isMatch: take >= skip,
                    narration: take >= skip
                        ? "Take \(values[position]) plus best from \(position - 2 < 0 ? 0 : best[position - 2]) = \(take), which beats skipping (\(skip))."
                        : "Skipping keeps \(skip), better than taking \(values[position]) for \(take)."
                )
            )
        }
        return frames
    }
}
