//
//  WalkthroughSamples.swift
//  DSAConqueror
//
//  Inputs for the visual walkthroughs, kept in Core rather than inline in the
//  views so the tests can drive the same data and confirm each checkpoint's
//  answer really is what the algorithm produces.
//

import Foundation

enum WalkthroughSamples {

    // MARK: Arrays

    static let windowValues = [1, 3, -1, -3, 5, 3, 6, 7]
    static let defaultWindowSize = 3

    static let pointerValues = [-4, -1, 2, 5, 8, 11, 14, 19]
    static let pointerTarget = 13

    static let searchValues = [2, 5, 8, 12, 16, 23, 38, 56, 72, 91]
    static let searchTarget = 23

    static let prefixValues = [3, 1, 4, 1, 5, 9, 2, 6]
    static let prefixQueryLower = 2
    static let prefixQueryUpper = 5

    static let monotonicValues = [2, 1, 2, 4, 3]

    static let heapSlots = [50, 30, 40, 10, 20, 35]
    static let heapInsertValue = 45

    static let mergeValues = [38, 27, 43, 3, 9, 82, 10]

    // MARK: Structures

    static let bracketText = "{[()]}"

    /// Six nodes whose tail loops back to index 2.
    static let cyclicList = LinkedListSpec.cyclic([3, 7, 1, 8, 4, 9], cycleStart: 2)

    /// A valid binary search tree, level-order.
    static let tree = BinaryTree(slots: [8, 4, 12, 2, 6, 10, 14])

    static let unionElementCount = 8
    static let unionPairs = [[0, 1], [2, 3], [1, 3], [4, 5], [6, 7], [5, 7], [0, 2]]

    static let courseGraph = GraphSpec(
        nodeNames: ["Intro", "Data Structures", "Algorithms", "Databases", "Distributed", "Capstone"],
        edges: [[0, 1], [0, 3], [1, 2], [2, 4], [3, 4], [4, 5], [2, 5]]
    )

    static let lcsLeft = "ABCBDAB"
    static let lcsRight = "BDCABA"

    // MARK: Grid

    /// One maze shared by BFS and DFS so the two can be compared directly.
    static let maze = Grid(
        rows: 5,
        columns: 7,
        walls: [
            GridPoint(1, 1), GridPoint(2, 1), GridPoint(3, 1),
            GridPoint(1, 3), GridPoint(2, 3), GridPoint(3, 3),
            GridPoint(1, 5), GridPoint(2, 5)
        ],
        start: GridPoint(0, 0),
        goal: GridPoint(4, 6)
    )

    // MARK: Derived checkpoint answers

    /// Each of these is the value the walkthrough asks about at its checkpoint.
    /// Computing them from the engines rather than hard-coding means a change to
    /// an algorithm can never leave a stale answer behind in the UI.

    static var maxWindowSum: Int {
        DSAAlgorithms.maxWindowSum(values: windowValues, k: defaultWindowSize) ?? 0
    }

    static var pointerComparisons: Int {
        TwoPointerEngine.frames(values: pointerValues, target: pointerTarget).count
    }

    static var searchComparisons: Int {
        BinarySearchEngine.frames(values: searchValues, target: searchTarget).count
    }

    static var prefixRangeSum: Int {
        DSAAlgorithms.rangeSum(prefixValues, from: prefixQueryLower, to: prefixQueryUpper) ?? 0
    }

    /// Values that never find a greater element to their right.
    static var monotonicUnanswered: Int {
        DSAAlgorithms.nextGreaterElements(monotonicValues).filter { $0 == nil }.count
    }

    static var heapSwaps: Int {
        HeapEngine.insertFrames(heap: heapSlots, inserting: heapInsertValue).filter(\.didSwap).count
    }

    static var mergeCount: Int {
        MergeSortEngine.frames(values: mergeValues).count
    }

    static var maxBracketDepth: Int {
        BracketEngine.frames(bracketText).map(\.stack.count).max() ?? 0
    }

    static var cycleRounds: Int {
        max(0, LinkedListEngine.cycleFrames(cyclicList).count - 1)
    }

    static var treeHeight: Int {
        TreeAlgorithms.height(tree)
    }

    static var unionComponentsRemaining: Int {
        UnionFindEngine.frames(count: unionElementCount, unions: unionPairs).last?.componentCount ?? 0
    }

    /// Nodes with no prerequisites at all.
    static var topologicalFreeAtStart: Int {
        courseGraph.inDegrees().filter { $0 == 0 }.count
    }

    static var lcsLength: Int {
        DSAAlgorithms.longestCommonSubsequenceLength(lcsLeft, lcsRight)
    }

    static var shortestMazePath: Int {
        GridTraversalEngine.shortestPathLength(maze) ?? 0
    }

    static var depthFirstVisits: Int {
        GridTraversalEngine.depthFirstFrames(maze).count
    }

    // MARK: - Coverage

    /// Number of frames each walkthrough produces with its sample input.
    ///
    /// The views switch on `VisualizerKind` to pick a renderer; this switches on
    /// the same enum to pick an engine. The tests assert every case yields at
    /// least one frame, so a walkthrough can never ship rendering an empty
    /// "nothing to show" state.
    static func frameCount(for kind: VisualizerKind) -> Int {
        switch kind {
        case .slidingWindow:
            SlidingWindowEngine.frames(values: windowValues, k: defaultWindowSize).count
        case .twoPointers:
            TwoPointerEngine.frames(values: pointerValues, target: pointerTarget).count
        case .binarySearch:
            BinarySearchEngine.frames(values: searchValues, target: searchTarget).count
        case .prefixSum:
            PrefixSumEngine.frames(values: prefixValues).count
        case .monotonicStack:
            MonotonicStackEngine.frames(values: monotonicValues).count
        case .heapSiftUp:
            HeapEngine.insertFrames(heap: heapSlots, inserting: heapInsertValue).count
        case .mergeSort:
            MergeSortEngine.frames(values: mergeValues).count
        case .bfsGrid:
            GridTraversalEngine.breadthFirstFrames(maze).count
        case .dfsGrid:
            GridTraversalEngine.depthFirstFrames(maze).count
        case .balancedBrackets:
            BracketEngine.frames(bracketText).count
        case .linkedListCycle:
            LinkedListEngine.cycleFrames(cyclicList).count
        case .treeTraversal:
            TreeTraversalEngine.frames(tree, order: .inOrder).count
        case .unionFind:
            UnionFindEngine.frames(count: unionElementCount, unions: unionPairs).count
        case .topologicalSort:
            TopologicalSortEngine.frames(courseGraph).count
        case .dpTable:
            DPTableEngine.lcsFrames(lcsLeft, lcsRight).count
        }
    }

    /// The value each walkthrough asks for at its checkpoint.
    static func checkpointAnswer(for kind: VisualizerKind) -> Int {
        switch kind {
        case .slidingWindow: maxWindowSum
        case .twoPointers: pointerComparisons
        case .binarySearch: searchComparisons
        case .prefixSum: prefixRangeSum
        case .monotonicStack: monotonicUnanswered
        case .heapSiftUp: heapSwaps
        case .mergeSort: mergeCount
        case .bfsGrid: shortestMazePath
        case .dfsGrid: depthFirstVisits
        case .balancedBrackets: maxBracketDepth
        case .linkedListCycle: cycleRounds
        case .treeTraversal: treeHeight
        case .unionFind: unionComponentsRemaining
        case .topologicalSort: topologicalFreeAtStart
        case .dpTable: lcsLength
        }
    }
}
