//
//  Structures.swift
//  DSAConqueror
//
//  Value-type stand-ins for the shapes the visualizers draw. Trees, lists and
//  graphs are all modelled as flat arrays with index links rather than
//  reference-typed nodes: they stay Sendable and Equatable, they diff cleanly
//  for SwiftUI, and a frame can name a position with a plain Int.
//

import Foundation

// MARK: - Grid

struct GridPoint: Hashable, Sendable, Comparable {
    let row: Int
    let column: Int

    init(_ row: Int, _ column: Int) {
        self.row = row
        self.column = column
    }

    static func < (lhs: GridPoint, rhs: GridPoint) -> Bool {
        (lhs.row, lhs.column) < (rhs.row, rhs.column)
    }
}

struct Grid: Hashable, Sendable {
    let rows: Int
    let columns: Int
    let walls: Set<GridPoint>
    let start: GridPoint
    let goal: GridPoint

    func contains(_ point: GridPoint) -> Bool {
        point.row >= 0 && point.row < rows && point.column >= 0 && point.column < columns
    }

    func isOpen(_ point: GridPoint) -> Bool {
        contains(point) && !walls.contains(point)
    }

    /// Up, down, left, right — kept in a fixed order so traversals are
    /// deterministic and the tests can assert exact visit sequences.
    func neighbours(of point: GridPoint) -> [GridPoint] {
        [
            GridPoint(point.row - 1, point.column),
            GridPoint(point.row + 1, point.column),
            GridPoint(point.row, point.column - 1),
            GridPoint(point.row, point.column + 1)
        ].filter(isOpen)
    }

    var allPoints: [GridPoint] {
        (0..<rows).flatMap { row in (0..<columns).map { GridPoint(row, $0) } }
    }
}

// MARK: - Binary tree

/// Level-order slots, heap style: slot `i` has children `2i+1` and `2i+2`.
/// A nil slot is an absent node.
struct BinaryTree: Hashable, Sendable {
    let slots: [Int?]

    init(slots: [Int?]) {
        self.slots = slots
    }

    func value(at slot: Int) -> Int? {
        slots.indices.contains(slot) ? slots[slot] : nil
    }

    func exists(_ slot: Int) -> Bool { value(at: slot) != nil }

    func leftChild(of slot: Int) -> Int { 2 * slot + 1 }
    func rightChild(of slot: Int) -> Int { 2 * slot + 2 }

    var occupiedSlots: [Int] {
        slots.indices.filter { slots[$0] != nil }
    }

    /// Depth of the deepest occupied slot, 1-based. Zero for an empty tree.
    var depth: Int {
        guard let deepest = occupiedSlots.max() else { return 0 }
        var level = 0
        var capacity = 1
        var counted = 0
        while counted + capacity <= deepest {
            counted += capacity
            capacity *= 2
            level += 1
        }
        return level + 1
    }

    func level(of slot: Int) -> Int {
        var level = 0
        var index = slot
        while index > 0 {
            index = (index - 1) / 2
            level += 1
        }
        return level
    }
}

enum TreeTraversalOrder: String, CaseIterable, Sendable, Identifiable {
    case preOrder
    case inOrder
    case postOrder
    case levelOrder

    var id: String { rawValue }

    var title: String {
        switch self {
        case .preOrder: "Pre-order"
        case .inOrder: "In-order"
        case .postOrder: "Post-order"
        case .levelOrder: "Level-order"
        }
    }

    var shape: String {
        switch self {
        case .preOrder: "Node, then left subtree, then right — copies a tree."
        case .inOrder: "Left, node, right — reads a BST in sorted order."
        case .postOrder: "Children before the node — frees or folds bottom-up."
        case .levelOrder: "Row by row with a queue — the BFS of trees."
        }
    }
}

enum TreeAlgorithms {

    /// Slot indices in traversal order.
    static func traversal(_ tree: BinaryTree, order: TreeTraversalOrder) -> [Int] {
        switch order {
        case .levelOrder:
            return levelOrder(tree)
        case .preOrder, .inOrder, .postOrder:
            var visits: [Int] = []
            walk(tree, slot: 0, order: order, into: &visits)
            return visits
        }
    }

    private static func walk(
        _ tree: BinaryTree,
        slot: Int,
        order: TreeTraversalOrder,
        into visits: inout [Int]
    ) {
        guard tree.exists(slot) else { return }

        if order == .preOrder { visits.append(slot) }
        walk(tree, slot: tree.leftChild(of: slot), order: order, into: &visits)
        if order == .inOrder { visits.append(slot) }
        walk(tree, slot: tree.rightChild(of: slot), order: order, into: &visits)
        if order == .postOrder { visits.append(slot) }
    }

    private static func levelOrder(_ tree: BinaryTree) -> [Int] {
        guard tree.exists(0) else { return [] }

        var visits: [Int] = []
        var queue = [0]
        var head = 0

        while head < queue.count {
            let slot = queue[head]
            head += 1
            visits.append(slot)
            for child in [tree.leftChild(of: slot), tree.rightChild(of: slot)] where tree.exists(child) {
                queue.append(child)
            }
        }
        return visits
    }

    static func height(_ tree: BinaryTree, from slot: Int = 0) -> Int {
        guard tree.exists(slot) else { return 0 }
        return 1 + max(
            height(tree, from: tree.leftChild(of: slot)),
            height(tree, from: tree.rightChild(of: slot))
        )
    }

    /// Whether the tree satisfies the BST ordering property.
    static func isSearchTree(_ tree: BinaryTree) -> Bool {
        let values = traversal(tree, order: .inOrder).compactMap { tree.value(at: $0) }
        return values == values.sorted() && Set(values).count == values.count
    }
}

// MARK: - Linked list

/// Nodes in a flat array; `next` holds the index of the following node, or
/// `LinkedListSpec.terminator` for the end. A cycle is just a back-reference.
struct LinkedListSpec: Hashable, Sendable {
    static let terminator = -1

    let values: [Int]
    let next: [Int]

    func hasNode(_ index: Int) -> Bool { values.indices.contains(index) }

    func nextIndex(after index: Int) -> Int? {
        guard hasNode(index) else { return nil }
        let candidate = next[index]
        return hasNode(candidate) ? candidate : nil
    }

    /// A straight list with no cycle.
    static func chain(_ values: [Int]) -> LinkedListSpec {
        let next = values.indices.map { $0 + 1 < values.count ? $0 + 1 : terminator }
        return LinkedListSpec(values: values, next: next)
    }

    /// A list whose tail points back to `cycleStart`.
    static func cyclic(_ values: [Int], cycleStart: Int) -> LinkedListSpec {
        var next = values.indices.map { $0 + 1 < values.count ? $0 + 1 : terminator }
        if let last = next.indices.last, values.indices.contains(cycleStart) {
            next[last] = cycleStart
        }
        return LinkedListSpec(values: values, next: next)
    }
}

enum LinkedListAlgorithms {

    /// Floyd's cycle detection. Returns the meeting index, or nil when the list
    /// terminates.
    static func cycleMeetingPoint(_ list: LinkedListSpec) -> Int? {
        guard list.hasNode(0) else { return nil }

        var slow = 0
        var fast = 0
        while true {
            guard let slowNext = list.nextIndex(after: slow) else { return nil }
            guard let fastOnce = list.nextIndex(after: fast),
                  let fastTwice = list.nextIndex(after: fastOnce) else { return nil }
            slow = slowNext
            fast = fastTwice
            if slow == fast { return slow }
        }
    }

    static func hasCycle(_ list: LinkedListSpec) -> Bool {
        cycleMeetingPoint(list) != nil
    }

    /// Index of the middle node — the second one when the count is even.
    static func middleIndex(_ list: LinkedListSpec) -> Int? {
        guard list.hasNode(0), !hasCycle(list) else { return nil }

        var slow = 0
        var fast = 0
        while let fastOnce = list.nextIndex(after: fast),
              let fastTwice = list.nextIndex(after: fastOnce),
              let slowNext = list.nextIndex(after: slow) {
            slow = slowNext
            fast = fastTwice
        }
        // Odd counts stop with fast on the last node; even counts need one more
        // half-step to land on the second middle.
        if list.nextIndex(after: fast) != nil, let slowNext = list.nextIndex(after: slow) {
            slow = slowNext
        }
        return slow
    }
}

// MARK: - Graph

struct GraphSpec: Hashable, Sendable {
    let nodeNames: [String]
    /// Directed edges as (from, to) index pairs.
    let edges: [[Int]]

    var nodeCount: Int { nodeNames.count }

    func outgoing(from node: Int) -> [Int] {
        edges.filter { $0.count == 2 && $0[0] == node }.map { $0[1] }.sorted()
    }

    func inDegrees() -> [Int] {
        var degrees = [Int](repeating: 0, count: nodeCount)
        for edge in edges where edge.count == 2 && edge[1] < nodeCount {
            degrees[edge[1]] += 1
        }
        return degrees
    }
}

enum GraphAlgorithms {

    /// Kahn's algorithm. Returns nil when the graph has a cycle, which is the
    /// property that makes topological sort a cycle detector too.
    static func topologicalOrder(_ graph: GraphSpec) -> [Int]? {
        var degrees = graph.inDegrees()
        var ready = (0..<graph.nodeCount).filter { degrees[$0] == 0 }.sorted()
        var order: [Int] = []

        while !ready.isEmpty {
            let node = ready.removeFirst()
            order.append(node)
            for neighbour in graph.outgoing(from: node) {
                degrees[neighbour] -= 1
                if degrees[neighbour] == 0 {
                    ready.append(neighbour)
                    ready.sort()
                }
            }
        }
        return order.count == graph.nodeCount ? order : nil
    }

    static func hasCycle(_ graph: GraphSpec) -> Bool {
        topologicalOrder(graph) == nil
    }
}

// MARK: - Union find

/// Disjoint sets over `0..<count`, with union by size and path compression.
struct UnionFind: Hashable, Sendable {
    private(set) var parent: [Int]
    private(set) var size: [Int]

    init(count: Int) {
        parent = Array(0..<max(0, count))
        size = [Int](repeating: 1, count: max(0, count))
    }

    /// Root of `element`, compressing the path walked.
    mutating func find(_ element: Int) -> Int {
        guard parent.indices.contains(element) else { return element }

        var root = element
        while parent[root] != root { root = parent[root] }

        var current = element
        while parent[current] != root {
            let next = parent[current]
            parent[current] = root
            current = next
        }
        return root
    }

    /// Merges the two sets. False when they were already joined.
    @discardableResult
    mutating func union(_ left: Int, _ right: Int) -> Bool {
        let leftRoot = find(left)
        let rightRoot = find(right)
        guard leftRoot != rightRoot else { return false }

        let (larger, smaller) = size[leftRoot] >= size[rightRoot]
            ? (leftRoot, rightRoot)
            : (rightRoot, leftRoot)
        parent[smaller] = larger
        size[larger] += size[smaller]
        return true
    }

    mutating func componentCount() -> Int {
        Set(parent.indices.map { find($0) }).count
    }

    mutating func isConnected(_ left: Int, _ right: Int) -> Bool {
        find(left) == find(right)
    }
}
