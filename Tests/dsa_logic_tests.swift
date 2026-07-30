//
//  dsa_logic_tests.swift
//  DSAConqueror
//
//  Standalone logic suite. Compiled together with the Core/ sources, so it runs
//  on any machine with a toolchain and needs no simulator, no signing, and no
//  test target.
//
//  Everything the app scores, schedules or draws is a pure function of its
//  inputs, which is what makes that possible — the views hold no algorithm
//  state of their own.
//

import Foundation

// MARK: - Harness

private var failures: [String] = []
private var assertions = 0

private func expect<T: Equatable>(_ actual: T, _ expected: T, _ message: String) {
    assertions += 1
    if actual != expected {
        failures.append("\(message). Expected \(expected), got \(actual)")
    }
}

private func expectTrue(_ condition: Bool, _ message: String) {
    assertions += 1
    if !condition { failures.append(message) }
}

// MARK: - Hash map

private func runHashMapTests() {
    expect(DSAAlgorithms.twoSumBruteForce(nums: [2, 7, 11, 15], target: 9), [0, 1],
           "Brute force returns first valid pair")
    expect(DSAAlgorithms.twoSumBruteForce(nums: [3, 2, 4], target: 6), [1, 2],
           "Brute force handles unsorted input")
    expect(DSAAlgorithms.twoSumBruteForce(nums: [1], target: 1), [], "Brute force handles short array")
    expect(DSAAlgorithms.twoSumBruteForce(nums: [], target: 0), [], "Brute force handles empty array")

    expect(DSAAlgorithms.twoSumHashMap(nums: [2, 7, 11, 15], target: 9), [0, 1], "Hash map returns correct pair")
    expect(DSAAlgorithms.twoSumHashMap(nums: [3, 3], target: 6), [0, 1], "Hash map handles duplicates")
    expect(DSAAlgorithms.twoSumHashMap(nums: [1, 2, 3], target: 10), [], "Hash map returns empty when no solution")
    expect(DSAAlgorithms.twoSumHashMap(nums: [-1, -2, -3, -4, -5], target: -8), [2, 4],
           "Hash map handles negatives")
    // Storing before checking would let a value pair with itself.
    expect(DSAAlgorithms.twoSumHashMap(nums: [5, 1], target: 10), [],
           "A value must not pair with itself")

    expect(DSAAlgorithms.twoSumSorted(nums: [2, 7, 11, 15], target: 9), [0, 1],
           "Two pointers finds the pair in sorted input")
    expect(DSAAlgorithms.twoSumSorted(nums: [1, 5, 9], target: 20), [], "Two pointers returns empty when none")
    expect(DSAAlgorithms.twoSumSorted(nums: [3, 2, 4], target: 6), [],
           "Two pointers misses the pair on unsorted input — the precondition the lab teaches")

    expect(DSAAlgorithms.firstDuplicate([1, 2, 3, 2, 1]), 2, "First duplicate by first repeat")
    expect(DSAAlgorithms.firstDuplicate([1, 2, 3]), nil, "No duplicate returns nil")
}

// MARK: - Sliding window

private func runSlidingWindowTests() {
    expect(DSAAlgorithms.maxWindowSum(values: [1, 3, -1, -3, 5, 3, 6, 7], k: 3), 16, "Max window sum")
    expect(DSAAlgorithms.maxWindowSum(values: [5], k: 1), 5, "Single element window")
    expect(DSAAlgorithms.maxWindowSum(values: [2, 4], k: 2), 6, "Whole-array window")
    expect(DSAAlgorithms.maxWindowSum(values: [1, 2, 3], k: 0), nil, "k of zero has no window")
    expect(DSAAlgorithms.maxWindowSum(values: [1, 2, 3], k: 4), nil, "Oversized k has no window")
    expect(DSAAlgorithms.maxWindowSum(values: [], k: 1), nil, "Empty array has no window")
    expect(DSAAlgorithms.maxWindowSum(values: [-5, -2, -8], k: 2), -7, "All-negative input")

    expect(DSAAlgorithms.longestUniqueRunLength("abcabcbb"), 3, "Longest unique run in abcabcbb")
    expect(DSAAlgorithms.longestUniqueRunLength("bbbbb"), 1, "Longest unique run in bbbbb")
    expect(DSAAlgorithms.longestUniqueRunLength("pwwkew"), 3, "Longest unique run in pwwkew")
    expect(DSAAlgorithms.longestUniqueRunLength(""), 0, "Empty string")
    expect(DSAAlgorithms.longestUniqueRunLength("abba"), 2,
           "Left edge never moves backwards when a repeat is behind the window")

    expect(DSAAlgorithms.shortestSubarrayAtLeast(7, in: [2, 3, 1, 2, 4, 3]), 2, "Shortest subarray at least 7")
    expect(DSAAlgorithms.shortestSubarrayAtLeast(100, in: [1, 2, 3]), 0, "Unreachable target returns 0")
    expect(DSAAlgorithms.shortestSubarrayAtLeast(3, in: [3]), 1, "Single element suffices")

    let values = [1, 3, -1, -3, 5, 3, 6, 7]
    let frames = SlidingWindowEngine.frames(values: values, k: 3)

    expect(frames.count, 6, "One frame per window position")
    expect(frames.map(\.sum), [3, -1, 1, 5, 14, 16], "Rolling sums match a direct recompute")
    expect(frames.map(\.bestSoFar), [3, 3, 3, 5, 14, 16], "Best-so-far never decreases")
    expect(frames.last?.bestSoFar, DSAAlgorithms.maxWindowSum(values: values, k: 3),
           "Final frame agrees with the direct maximum")

    // The regression that motivated the frame rewrite: the old stepper let the
    // window shrink below k at the end of the array and then stick there.
    expectTrue(frames.allSatisfy { $0.width == 3 }, "Every frame is exactly k wide")
    expectTrue(frames.allSatisfy { $0.left >= 0 && $0.right < values.count },
               "Every frame stays inside the array")
    expect(frames.last?.right, values.count - 1, "The last frame reaches the end")
    expect(frames.first?.left, 0, "The first frame starts at the beginning")

    for (position, frame) in frames.enumerated() {
        expect(frame.index, position, "Frame index matches its position")
        expect(frame.sum, values[frame.left...frame.right].reduce(0, +), "Frame \(position) sum matches its slice")
    }
    expect(frames.filter(\.isRecord).map(\.index), [0, 3, 4, 5], "Records flagged where a new best appears")

    expect(SlidingWindowEngine.frames(values: values, k: 0).count, 0, "k of zero yields no frames")
    expect(SlidingWindowEngine.frames(values: values, k: 99).count, 0, "Oversized k yields no frames")
    expect(SlidingWindowEngine.frames(values: [], k: 1).count, 0, "Empty input yields no frames")
    expect(SlidingWindowEngine.frames(values: values, k: values.count).count, 1, "Whole-array window is one frame")
}

// MARK: - Two pointers

private func runTwoPointerTests() {
    let values = [-4, -1, 2, 5, 8, 11, 14, 19]
    let frames = TwoPointerEngine.frames(values: values, target: 13)

    expect(frames.count, 3, "Converges in three comparisons")
    expect(frames.map(\.verdict), [.sumTooLarge, .sumTooSmall, .found], "Verdicts drive which pointer moves")
    expect(frames.last?.left, 1, "Left settles on index 1")
    expect(frames.last?.right, 6, "Right settles on index 6")
    expect(frames.last?.sum, 13, "Final sum equals the target")

    for frame in frames {
        expect(frame.sum, values[frame.left] + values[frame.right], "Frame sum matches the values under the pointers")
        expectTrue(frame.left < frame.right, "Pointers never cross")
    }

    expectTrue(TwoPointerEngine.frames(values: values, target: 1000).allSatisfy { $0.verdict != .found },
               "No frame claims a match when the target is absent")
    expect(TwoPointerEngine.frames(values: [1], target: 2).count, 0, "Single element yields no frames")
    expect(TwoPointerEngine.frames(values: [], target: 0).count, 0, "Empty input yields no frames")
}

// MARK: - Binary search

private func runBinarySearchTests() {
    let values = [2, 5, 8, 12, 16, 23, 38, 56, 72, 91]

    expect(DSAAlgorithms.binarySearch(values: values, target: 23), 5, "Finds a middle value")
    expect(DSAAlgorithms.binarySearch(values: values, target: 2), 0, "Finds the first value")
    expect(DSAAlgorithms.binarySearch(values: values, target: 91), 9, "Finds the last value")
    expect(DSAAlgorithms.binarySearch(values: values, target: 24), nil, "Reports a missing value")
    expect(DSAAlgorithms.binarySearch(values: [], target: 1), nil, "Handles an empty array")

    for (position, value) in values.enumerated() {
        expect(DSAAlgorithms.binarySearch(values: values, target: value), position,
               "Every element findable at its own index")
    }

    expect(DSAAlgorithms.lowerBound(values: values, target: 23), 5, "Lower bound on a present value")
    expect(DSAAlgorithms.lowerBound(values: values, target: 24), 6, "Lower bound on a missing value")
    expect(DSAAlgorithms.lowerBound(values: values, target: 0), 0, "Lower bound before the start")
    expect(DSAAlgorithms.lowerBound(values: values, target: 999), values.count, "Lower bound past the end")
    expect(DSAAlgorithms.lowerBound(values: [], target: 1), 0, "Lower bound on empty")
    expect(DSAAlgorithms.lowerBound(values: [1, 1, 1], target: 1), 0, "Lower bound is leftmost among duplicates")

    let frames = BinarySearchEngine.frames(values: values, target: 23)
    expect(frames.count, 3, "Finds 23 in three comparisons")
    expect(frames.map(\.mid), [4, 7, 5], "Midpoints halve the range")
    expect(frames.map(\.verdict), [.goRight, .goLeft, .hit], "Verdicts follow the comparisons")
    expectTrue(frames.allSatisfy { $0.low <= $0.mid && $0.mid <= $0.high }, "mid sits inside the live range")
    expect(frames.map { $0.high - $0.low + 1 }, [10, 5, 2], "The live range shrinks every step")
    expectTrue(BinarySearchEngine.frames(values: values, target: 24).allSatisfy { $0.verdict != .hit },
               "No frame claims a hit for a missing value")
    expect(BinarySearchEngine.frames(values: [], target: 1).count, 0, "Empty input yields no frames")
    expectTrue(frames[0].isEliminated(-1), "Positions before the range are eliminated")
    expectTrue(!frames[0].isEliminated(0), "Positions inside the range are live")
}

// MARK: - Prefix sums

private func runPrefixSumTests() {
    expect(DSAAlgorithms.prefixSums([3, 1, 4]), [0, 3, 4, 8], "Prefix array is seeded with zero")
    expect(DSAAlgorithms.prefixSums([]), [0], "Empty input still has the sentinel")
    expect(DSAAlgorithms.rangeSum([3, 1, 4, 1, 5], from: 1, to: 3), 6, "Inclusive range sum")
    expect(DSAAlgorithms.rangeSum([3, 1, 4], from: 0, to: 2), 8, "Whole-array range")
    expect(DSAAlgorithms.rangeSum([3, 1, 4], from: 2, to: 1), nil, "Reversed range is rejected")
    expect(DSAAlgorithms.rangeSum([3, 1, 4], from: 0, to: 9), nil, "Out-of-bounds range is rejected")

    let values = [3, 1, 4, 1, 5, 9, 2, 6]
    let frames = PrefixSumEngine.frames(values: values)
    expect(frames.count, values.count + 1, "One frame per value plus the seed")
    expect(frames.first?.sums, [0], "First frame is the sentinel alone")
    expect(frames.last?.sums, DSAAlgorithms.prefixSums(values), "Final frame matches a direct build")
    expectTrue(frames.first?.absorbing == nil, "The seed frame absorbs nothing")

    for (position, frame) in frames.enumerated() where position > 0 {
        expect(frame.sums.count, position + 1, "Frame \(position) has one more entry than the last")
    }
}

// MARK: - Stack

private func runStackTests() {
    expectTrue(DSAAlgorithms.isBalanced("([]{})"), "Nested brackets are balanced")
    expectTrue(DSAAlgorithms.isBalanced(""), "Empty string is balanced")
    expectTrue(!DSAAlgorithms.isBalanced("([)]"), "Interleaved brackets are unbalanced")
    expectTrue(!DSAAlgorithms.isBalanced("(("), "Unclosed brackets are unbalanced")
    expectTrue(!DSAAlgorithms.isBalanced(")("), "A closer with nothing open is unbalanced")

    let frames = BracketEngine.frames("{[()]}")
    expectTrue(frames.last?.isFailure == false, "A balanced string ends without failure")
    expect(frames.last?.stack.count, 0, "A balanced string ends with an empty stack")
    expect(frames.map(\.stack.count).max(), 3, "Deepest nesting is three")

    let failing = BracketEngine.frames("([)]")
    expectTrue(failing.last?.isFailure == true, "A mismatch is reported as a failure")
    expectTrue(failing.count < 5, "The walkthrough stops at the mismatch instead of running on")

    let unclosed = BracketEngine.frames("((")
    expectTrue(unclosed.last?.isFailure == true, "Leftovers at the end are a failure")

    expect(DSAAlgorithms.nextGreaterElements([2, 1, 2, 4, 3]).map { $0 ?? -1 }, [4, 2, 4, -1, -1],
           "Next greater element")
    expect(DSAAlgorithms.nextGreaterElements([]).count, 0, "Empty input")
    expect(DSAAlgorithms.nextGreaterElements([3, 2, 1]).compactMap { $0 }.count, 0,
           "A decreasing run has no answers")

    let monotonic = MonotonicStackEngine.frames(values: [2, 1, 2, 4, 3])
    expect(monotonic.last?.resolved.map { $0 ?? -1 }, [4, 2, 4, -1, -1],
           "The walkthrough ends at the same answers as the direct pass")
    expectTrue(monotonic.count > 5, "Frames cover both pushes and pops")
}

// MARK: - Heap

private func runHeapTests() {
    expect(DSAAlgorithms.topK([5, 1, 9, 3, 7], k: 3), [9, 7, 5], "Top 3 descending")
    expect(DSAAlgorithms.topK([5, 1], k: 5), [5, 1], "k larger than the input")
    expect(DSAAlgorithms.topK([5, 1], k: 0), [], "k of zero")

    let frames = HeapEngine.insertFrames(heap: [50, 30, 40, 10, 20, 35], inserting: 45)
    expect(frames.first?.slots.count, 7, "The value is appended first")
    expect(frames.first?.slots.last, 45, "Appended at the end to keep the tree complete")
    expect(frames.filter(\.didSwap).count, 1, "45 climbs past 40 and stops under 50")
    expect(frames.last?.slots, [50, 30, 45, 10, 20, 35, 40], "Final heap after the insert")

    // A value smaller than its parent never moves.
    let noClimb = HeapEngine.insertFrames(heap: [50, 30, 40], inserting: 5)
    expect(noClimb.filter(\.didSwap).count, 0, "A small value needs no swaps")

    // The root case: a new maximum must reach index 0.
    let toRoot = HeapEngine.insertFrames(heap: [50, 30, 40], inserting: 99)
    expect(toRoot.last?.slots.first, 99, "A new maximum climbs to the root")

    expect(DSAAlgorithms.siftUpPath([50, 30, 40], from: 0), [0], "Sifting the root goes nowhere")
}

// MARK: - Linked list

private func runLinkedListTests() {
    let chain = LinkedListSpec.chain([1, 2, 3, 4])
    expectTrue(!LinkedListAlgorithms.hasCycle(chain), "A terminating list has no cycle")
    expect(LinkedListAlgorithms.cycleMeetingPoint(chain), nil, "No meeting point without a cycle")

    let cyclic = LinkedListSpec.cyclic([3, 7, 1, 8, 4, 9], cycleStart: 2)
    expectTrue(LinkedListAlgorithms.hasCycle(cyclic), "A looped list has a cycle")
    expectTrue(LinkedListAlgorithms.cycleMeetingPoint(cyclic) != nil, "The pointers meet inside the loop")

    expect(LinkedListAlgorithms.middleIndex(LinkedListSpec.chain([1, 2, 3])), 1, "Middle of an odd list")
    expect(LinkedListAlgorithms.middleIndex(LinkedListSpec.chain([1, 2, 3, 4])), 2,
           "Middle of an even list is the second one")
    expect(LinkedListAlgorithms.middleIndex(LinkedListSpec.chain([1])), 0, "Single element list")
    expect(LinkedListAlgorithms.middleIndex(cyclic), nil, "No middle in a cyclic list")

    let frames = LinkedListEngine.cycleFrames(cyclic)
    expectTrue(frames.last?.met == true, "The walkthrough ends with the pointers meeting")
    expectTrue(frames.count > 1, "More than the seeding frame")

    let chainFrames = LinkedListEngine.cycleFrames(chain)
    expectTrue(chainFrames.last?.met == false, "A terminating list never reports a meeting")
    expectTrue(chainFrames.last?.fast == nil, "Fast reaching nil is how termination is shown")

    expect(LinkedListEngine.cycleFrames(LinkedListSpec.chain([])).count, 0, "Empty list yields no frames")
}

// MARK: - Trees

private func runTreeTests() {
    let tree = BinaryTree(slots: [8, 4, 12, 2, 6, 10, 14])

    expect(TreeAlgorithms.traversal(tree, order: .inOrder).compactMap { tree.value(at: $0) },
           [2, 4, 6, 8, 10, 12, 14], "In-order of a BST is sorted")
    expect(TreeAlgorithms.traversal(tree, order: .preOrder).compactMap { tree.value(at: $0) },
           [8, 4, 2, 6, 12, 10, 14], "Pre-order visits the node first")
    expect(TreeAlgorithms.traversal(tree, order: .postOrder).compactMap { tree.value(at: $0) },
           [2, 6, 4, 10, 14, 12, 8], "Post-order visits the root last")
    expect(TreeAlgorithms.traversal(tree, order: .levelOrder).compactMap { tree.value(at: $0) },
           [8, 4, 12, 2, 6, 10, 14], "Level-order reads row by row")

    for order in TreeTraversalOrder.allCases {
        expect(TreeAlgorithms.traversal(tree, order: order).count, 7,
               "\(order.title) visits every node exactly once")
        expect(Set(TreeAlgorithms.traversal(tree, order: order)).count, 7,
               "\(order.title) visits no node twice")
    }

    expect(TreeAlgorithms.height(tree), 3, "Height counts nodes on the longest path")
    expect(TreeAlgorithms.height(BinaryTree(slots: [])), 0, "Empty tree has height 0")
    expect(TreeAlgorithms.height(BinaryTree(slots: [1])), 1, "Single node has height 1")
    expectTrue(TreeAlgorithms.isSearchTree(tree), "The sample tree is a valid BST")

    // A node that beats its parent but violates an ancestor — the classic trap.
    expectTrue(!TreeAlgorithms.isSearchTree(BinaryTree(slots: [8, 4, 12, 2, 9])),
               "A descendant violating an ancestor's bound is not a BST")

    expect(tree.depth, 3, "Depth of a full three-level tree")
    expect(tree.level(of: 0), 0, "Root is level 0")
    expect(tree.level(of: 3), 2, "Slot 3 is on level 2")
    expect(BinaryTree(slots: []).depth, 0, "Empty tree has depth 0")

    let frames = TreeTraversalEngine.frames(tree, order: .inOrder)
    expect(frames.count, 7, "One frame per node")
    expect(frames.last?.visitedSlots.count, 7, "The final frame has visited everything")
    expect(frames.first?.visitedSlots.count, 1, "The first frame has visited one node")
}

// MARK: - Graphs

private func runGraphTests() {
    let graph = WalkthroughSamples.courseGraph

    guard let order = GraphAlgorithms.topologicalOrder(graph) else {
        failures.append("The course graph should be acyclic and orderable")
        return
    }
    expect(order.count, graph.nodeCount, "Every node appears in the order")
    expect(Set(order).count, graph.nodeCount, "No node appears twice")
    expectTrue(!GraphAlgorithms.hasCycle(graph), "The course graph has no cycle")

    // Every edge must point forwards in the emitted order.
    for edge in graph.edges where edge.count == 2 {
        guard let from = order.firstIndex(of: edge[0]), let to = order.firstIndex(of: edge[1]) else {
            failures.append("Edge endpoints missing from the order")
            continue
        }
        expectTrue(from < to, "Prerequisite \(graph.nodeNames[edge[0]]) precedes \(graph.nodeNames[edge[1]])")
    }

    let cyclic = GraphSpec(nodeNames: ["A", "B", "C"], edges: [[0, 1], [1, 2], [2, 0]])
    expect(GraphAlgorithms.topologicalOrder(cyclic), nil, "A cyclic graph has no topological order")
    expectTrue(GraphAlgorithms.hasCycle(cyclic), "The cycle is detected")

    let cyclicFrames = TopologicalSortEngine.frames(cyclic)
    expectTrue(cyclicFrames.last?.emitted.count != cyclic.nodeCount,
               "The walkthrough shows a cyclic graph never finishing")

    let frames = TopologicalSortEngine.frames(graph)
    expect(frames.last?.emitted.count, graph.nodeCount, "The walkthrough emits every node")
    expect(frames.last?.emitted, order, "The walkthrough matches the direct algorithm")
    expect(graph.inDegrees().filter { $0 == 0 }.count, 1, "Only Intro has no prerequisites")
}

// MARK: - Grid traversal

private func runGridTests() {
    let maze = WalkthroughSamples.maze

    let bfs = GridTraversalEngine.breadthFirstFrames(maze)
    let dfs = GridTraversalEngine.depthFirstFrames(maze)

    expectTrue(!bfs.isEmpty, "BFS produces frames")
    expectTrue(!dfs.isEmpty, "DFS produces frames")
    expectTrue(bfs.last?.reachedGoal == true, "BFS reaches the goal")
    expectTrue(dfs.last?.reachedGoal == true, "DFS reaches the goal")

    guard let shortest = GridTraversalEngine.shortestPathLength(maze) else {
        failures.append("The maze should have a reachable goal")
        return
    }

    // Manhattan distance is a lower bound on any path in a 4-connected grid.
    let manhattan = abs(maze.goal.row - maze.start.row) + abs(maze.goal.column - maze.start.column)
    expectTrue(shortest >= manhattan, "No path can be shorter than the Manhattan distance")

    let bfsPath = bfs.last?.pathSoFar ?? []
    expect(bfsPath.first, maze.start, "The path starts at the start")
    expect(bfsPath.last, maze.goal, "The path ends at the goal")
    expectTrue(bfsPath.allSatisfy { maze.isOpen($0) }, "The path never crosses a wall")

    // Consecutive path cells must be adjacent.
    for index in 1..<max(1, bfsPath.count) {
        let step = abs(bfsPath[index].row - bfsPath[index - 1].row)
            + abs(bfsPath[index].column - bfsPath[index - 1].column)
        expect(step, 1, "Path step \(index) moves exactly one cell")
    }

    // The property the lesson claims: DFS finds a route, but not a shortest one.
    let dfsPathLength = max(0, (dfs.last?.pathSoFar.count ?? 1) - 1)
    expectTrue(dfsPathLength >= shortest, "DFS never beats BFS on path length")

    expectTrue(bfs.allSatisfy { $0.visited.count == Set($0.visited).count },
               "BFS never visits the same cell twice")
    expectTrue(dfs.allSatisfy { $0.visited.count == Set($0.visited).count },
               "DFS never visits the same cell twice")

    // A walled-off goal must be reported, not looped on.
    let sealed = Grid(
        rows: 3, columns: 3,
        walls: [GridPoint(0, 1), GridPoint(1, 1), GridPoint(2, 1)],
        start: GridPoint(0, 0), goal: GridPoint(0, 2)
    )
    expect(GridTraversalEngine.shortestPathLength(sealed), nil, "An unreachable goal has no path")
    expectTrue(GridTraversalEngine.breadthFirstFrames(sealed).allSatisfy { !$0.reachedGoal },
               "BFS never claims to reach a walled-off goal")
}

// MARK: - Union find

private func runUnionFindTests() {
    var structure = UnionFind(count: 5)
    expect(structure.componentCount(), 5, "Every element starts alone")
    expectTrue(structure.union(0, 1), "A fresh union merges")
    expectTrue(!structure.union(0, 1), "Repeating a union changes nothing")
    expectTrue(structure.isConnected(0, 1), "Merged elements are connected")
    expectTrue(!structure.isConnected(0, 2), "Unmerged elements are not")
    expect(structure.componentCount(), 4, "One merge means one fewer component")

    structure.union(2, 3)
    structure.union(1, 3)
    expectTrue(structure.isConnected(0, 3), "Connectivity is transitive")
    expect(structure.componentCount(), 2, "Two components remain")

    // Path compression must not change what the structure means.
    var compressed = UnionFind(count: 6)
    for pair in [[0, 1], [1, 2], [2, 3], [3, 4], [4, 5]] {
        compressed.union(pair[0], pair[1])
    }
    expect(compressed.componentCount(), 1, "A chain of unions gives one component")
    let root = compressed.find(0)
    expectTrue((0..<6).allSatisfy { compressed.find($0) == root }, "Everything shares one root")

    let frames = UnionFindEngine.frames(count: 8, unions: WalkthroughSamples.unionPairs)
    expect(frames.first?.componentCount, 8, "The walkthrough starts with every element alone")
    expectTrue(frames.contains { !$0.didMerge && !$0.pair.isEmpty },
               "At least one union is a no-op — the cycle-detection case the lesson calls out")
    expect(frames.last?.componentCount, WalkthroughSamples.unionComponentsRemaining,
           "Final component count matches the published checkpoint answer")

    var empty = UnionFind(count: 0)
    expect(empty.componentCount(), 0, "An empty structure has no components")
}

// MARK: - DP

private func runDynamicProgrammingTests() {
    expect(DSAAlgorithms.maxNonAdjacentSum([2, 7, 9, 3, 1]), 12, "House robber classic")
    expect(DSAAlgorithms.maxNonAdjacentSum([]), 0, "Empty input")
    expect(DSAAlgorithms.maxNonAdjacentSum([5]), 5, "Single value")
    expect(DSAAlgorithms.maxNonAdjacentSum([2, 1, 1, 2]), 4, "Skipping the middle wins")

    expect(DSAAlgorithms.climbStairsWays(0), 1, "One way to climb nothing")
    expect(DSAAlgorithms.climbStairsWays(1), 1, "One way to climb one step")
    expect(DSAAlgorithms.climbStairsWays(5), 8, "Climbing 5 steps is the 6th Fibonacci number")
    expect(DSAAlgorithms.climbStairsWays(-1), 0, "Negative input")

    expect(DSAAlgorithms.longestCommonSubsequenceLength("ABCBDAB", "BDCABA"), 4, "Classic LCS length")
    expect(DSAAlgorithms.longestCommonSubsequenceLength("abc", "abc"), 3, "Identical strings")
    expect(DSAAlgorithms.longestCommonSubsequenceLength("abc", "xyz"), 0, "No common subsequence")
    expect(DSAAlgorithms.longestCommonSubsequenceLength("", "abc"), 0, "Empty input")

    let table = DSAAlgorithms.longestCommonSubsequenceTable("ABCBDAB", "BDCABA")
    expect(table.count, 8, "One row per character plus the empty prefix")
    expect(table[0].count, 7, "One column per character plus the empty prefix")
    expectTrue(table[0].allSatisfy { $0 == 0 }, "Row 0 is all zeros")
    expectTrue(table.allSatisfy { $0[0] == 0 }, "Column 0 is all zeros")

    // The table is monotonic: no cell can be smaller than the one above or left.
    for row in 1..<table.count {
        for column in 1..<table[row].count {
            expectTrue(table[row][column] >= table[row - 1][column], "LCS table never decreases downwards")
            expectTrue(table[row][column] >= table[row][column - 1], "LCS table never decreases rightwards")
        }
    }

    let frames = DPTableEngine.lcsFrames("ABCBDAB", "BDCABA")
    expect(frames.count, 7 * 6 + 1, "One frame per cell plus the seeded table")
    expect(frames.last?.table.last?.last, 4, "The walkthrough ends at the right answer")
    expect(DPTableEngine.lcsFrames("", "abc").count, 0, "Empty input yields no frames")

    let robber = DPTableEngine.maxNonAdjacentFrames([2, 7, 9, 3, 1])
    expect(robber.count, 5, "One frame per value")
    expect(robber.last?.table.first?.last, 12, "The 1D walkthrough ends at the right answer")

    expect(DSAAlgorithms.subsets([1, 2, 3]).count, 8, "A 3-element set has 8 subsets")
    expect(DSAAlgorithms.subsets([]).count, 1, "The empty set has one subset")
    expect(Set(DSAAlgorithms.subsets([1, 2, 3]).map { $0.sorted() }).count, 8, "All subsets are distinct")
}

// MARK: - Intervals and sorting

private func runIntervalAndSortTests() {
    expect(DSAAlgorithms.mergeIntervals([1...3, 2...6, 8...10]).map { [$0.lowerBound, $0.upperBound] },
           [[1, 6], [8, 10]], "Overlapping intervals merge")
    expect(DSAAlgorithms.mergeIntervals([]).count, 0, "Empty input")
    // The max() case: a contained interval must not truncate the range.
    expect(DSAAlgorithms.mergeIntervals([1...10, 2...3]).map { [$0.lowerBound, $0.upperBound] },
           [[1, 10]], "A contained interval does not shorten the merge")
    expect(DSAAlgorithms.mergeIntervals([5...6, 1...2]).map { [$0.lowerBound, $0.upperBound] },
           [[1, 2], [5, 6]], "Unsorted input is sorted first")

    expect(DSAAlgorithms.mergeSorted([1, 3, 5], [2, 4, 6]), [1, 2, 3, 4, 5, 6], "Merging sorted halves")
    expect(DSAAlgorithms.mergeSorted([], [1, 2]), [1, 2], "Merging with an empty half")
    expect(DSAAlgorithms.mergeSort([38, 27, 43, 3, 9, 82, 10]), [3, 9, 10, 27, 38, 43, 82], "Merge sort")
    expect(DSAAlgorithms.mergeSort([]), [], "Sorting an empty array")
    expect(DSAAlgorithms.mergeSort([1]), [1], "Sorting a single element")

    let values = [38, 27, 43, 3, 9, 82, 10]
    let frames = MergeSortEngine.frames(values: values)
    expect(frames.count, values.count - 1, "Merging n elements takes n-1 merges")
    expect(frames.last?.merged, values.sorted(), "The final merge is the sorted array")
    expectTrue(frames.allSatisfy { $0.merged == ($0.leftHalf + $0.rightHalf).sorted() },
               "Every merge output is the sorted union of its inputs")
    expectTrue(frames.allSatisfy { $0.merged.count == $0.leftHalf.count + $0.rightHalf.count },
               "No element is lost or duplicated in a merge")
    expect(MergeSortEngine.frames(values: [1]).count, 0, "A single element needs no merges")
}

// MARK: - Approach lab

private func runApproachLabTests() {
    expect(TwoSumCatalog.score(for: .bruteForce), 100, "Brute force clears the whole suite")
    expect(TwoSumCatalog.score(for: .hashMap), 100, "Hash map clears the whole suite")

    let pointerScore = TwoSumCatalog.score(for: .sortedPointers)
    expect(pointerScore, 57, "Two pointers fails the unsorted cases")
    expectTrue(pointerScore < ProgressState.passingScore, "Picking two pointers must not clear the lesson")

    expectTrue(TwoSumCatalog.cases.contains { !$0.isSortedAscending }, "The suite includes unsorted input")
    expectTrue(TwoSumCatalog.cases.contains { $0.expected.isEmpty }, "The suite includes a case with no answer")

    for testCase in TwoSumCatalog.cases {
        expect(DSAAlgorithms.twoSumBruteForce(nums: testCase.nums, target: testCase.target),
               testCase.expected, "Case \(testCase.id) expectation matches a brute-force recompute")
    }
}

// MARK: - Progress

private func runProgressTests() {
    var state = ProgressState()

    expect(state.bestScore(for: "anything"), 0, "Unplayed lessons score zero")
    expect(state.totalXP, 0, "A fresh profile has no XP")
    expectTrue(!state.hasAttempted("anything"), "A fresh profile has attempted nothing")

    state.record(score: 80, for: "a", day: 100)
    expect(state.bestScore(for: "a"), 80, "Records a score")
    expectTrue(state.hasPassed("a"), "80 clears the passing bar")
    expectTrue(state.hasAttempted("a"), "The attempt is counted")
    expect(state.record(for: "a").attempts, 1, "One attempt recorded")

    state.record(score: 50, for: "a", day: 101)
    expect(state.bestScore(for: "a"), 80, "A worse attempt does not overwrite the best")
    expect(state.record(for: "a").attempts, 2, "Attempts still accumulate")

    state.record(score: 95, for: "a", day: 102)
    expect(state.bestScore(for: "a"), 95, "A better attempt replaces the best")

    state.record(score: 250, for: "b", day: 102)
    expect(state.bestScore(for: "b"), 100, "Scores are clamped at 100")

    state.record(score: -40, for: "c", day: 102)
    expect(state.bestScore(for: "c"), 0, "Negative scores are clamped at 0")

    expect(state.totalXP, 195, "XP sums each lesson's best attempt")
    expect(state.passedLessonCount, 2, "Two lessons cleared")

    state.reset()
    expect(state.totalXP, 0, "Reset clears every score")
    expect(state.currentStreak(today: 102), 0, "Reset clears the streak")
}

private func runMasteryTests() {
    var state = ProgressState()

    guard let topic = Curriculum.topics.first(where: { $0.lessons.count > 1 }) else {
        failures.append("Expected a topic with more than one lesson")
        return
    }

    expect(state.mastery(of: topic), 0, "An untouched topic is at 0%")
    expectTrue(!state.isComplete(topic), "An untouched topic is incomplete")

    state.record(score: 100, for: topic.lessons[0].id, day: 1)
    expectTrue(state.mastery(of: topic) > 0, "Clearing a lesson raises mastery")
    expectTrue(state.mastery(of: topic) < 100, "One lesson is not the whole topic")

    for lesson in topic.lessons {
        state.record(score: 100, for: lesson.id, day: 1)
    }
    expect(state.mastery(of: topic), 100, "Clearing every lesson gives 100%")
    expectTrue(state.isComplete(topic), "The topic reports complete")

    // A failing score must not count toward mastery.
    var failing = ProgressState()
    failing.record(score: ProgressState.passingScore - 1, for: topic.lessons[0].id, day: 1)
    expect(failing.mastery(of: topic), 0, "A sub-passing score does not raise mastery")

    let fresh = ProgressState()
    expectTrue(fresh.nextLesson(in: .dsa) != nil, "A fresh profile has a next DSA lesson")
    expect(fresh.nextLesson(in: .dsa)?.lesson.id, Curriculum.topics(in: .dsa).first?.lessons.first?.id,
           "The next lesson is the first uncleared one in order")
}

private func runStreakTests() {
    var state = ProgressState()
    expect(state.currentStreak(today: 10), 0, "No activity means no streak")

    state.record(score: 100, for: "a", day: 10)
    expect(state.currentStreak(today: 10), 1, "Activity today is a streak of one")

    state.record(score: 100, for: "b", day: 9)
    state.record(score: 100, for: "c", day: 8)
    expect(state.currentStreak(today: 10), 3, "Three consecutive days")

    // A gap breaks the run.
    state.record(score: 100, for: "d", day: 6)
    expect(state.currentStreak(today: 10), 3, "A gap at day 7 stops the count")

    // Yesterday still counts — the day is not over yet.
    var yesterdayOnly = ProgressState()
    yesterdayOnly.record(score: 100, for: "a", day: 9)
    expect(yesterdayOnly.currentStreak(today: 10), 1, "Yesterday keeps the streak alive")
    expect(yesterdayOnly.currentStreak(today: 11), 0, "Two days idle breaks it")

    expect(state.longestStreak, 3, "Longest streak spans the longest run")
    expect(ProgressState().longestStreak, 0, "No activity means no longest streak")
    expectTrue(state.wasActive(on: 10), "Active days are recorded")
    expectTrue(!state.wasActive(on: 7), "Idle days are not")
}

private func runReviewTests() {
    var state = ProgressState()

    state.record(score: 100, for: "a", day: 10)
    // Box 1 after one clear, so the first interval is one day.
    expect(state.dueDay(for: "a"), 10 + ProgressState.boxIntervals[1], "First interval after clearing")
    expectTrue(!state.isDue("a", on: 10), "Not due the same day")
    expectTrue(state.isDue("a", on: 12), "Due once the interval elapses")

    // Clearing again promotes to a longer interval.
    state.record(score: 100, for: "a", day: 12)
    expect(state.record(for: "a").box, 2, "A second clear promotes the box")
    expectTrue(!state.isDue("a", on: 13), "The longer interval has not elapsed")

    // Missing it drops straight back to daily.
    state.record(score: 10, for: "a", day: 14)
    expect(state.record(for: "a").box, 0, "A miss resets the box")

    // A lesson that was never cleared is not scheduled at all.
    var never = ProgressState()
    never.record(score: 20, for: "b", day: 5)
    expect(never.dueDay(for: "b"), nil, "An uncleared lesson is never due")
    expectTrue(!never.isDue("b", on: 999), "An uncleared lesson never appears in review")

    // The queue is ordered most-overdue first.
    var queue = ProgressState()
    let lessons = Array(Curriculum.allLessons.prefix(3))
    guard lessons.count == 3 else {
        failures.append("Expected at least three lessons in the curriculum")
        return
    }
    queue.record(score: 100, for: lessons[0].id, day: 1)
    queue.record(score: 100, for: lessons[1].id, day: 5)
    queue.record(score: 100, for: lessons[2].id, day: 3)

    let due = queue.dueLessonIDs(on: 50)
    expect(due.count, 3, "All three are overdue by day 50")
    expect(due.first, lessons[0].id, "The most overdue comes first")

    expect(ProgressState().dueLessonIDs(on: 100).count, 0, "A fresh profile has nothing due")
}

private func runPersistenceTests() {
    var state = ProgressState()
    state.record(score: 70, for: "a", day: 10)
    state.record(score: 100, for: "b", day: 11)

    guard let data = try? JSONEncoder().encode(state),
          let restored = try? JSONDecoder().decode(ProgressState.self, from: data) else {
        failures.append("ProgressState failed to round-trip through JSON")
        return
    }

    expect(restored, state, "Progress survives an encode/decode round trip")
    expect(restored.totalXP, 170, "Restored XP matches")
    expect(restored.currentStreak(today: 11), 2, "Restored streak matches")
    expect(restored.record(for: "a").box, 1, "Restored review boxes match")

    // An unrecognised schema version is discarded rather than half-read.
    let stale = Data(#"{"version":1,"bestScoreByLevel":{"old":100}}"#.utf8)
    guard let migrated = try? JSONDecoder().decode(ProgressState.self, from: stale) else {
        failures.append("A stale schema should decode to an empty state, not throw")
        return
    }
    expect(migrated.totalXP, 0, "A stale schema version starts fresh")
    expect(migrated.version, ProgressState.schemaVersion, "The fresh state carries the current version")
}

// MARK: - Estimation

private func runEstimationTests() {
    expect(EstimationInput.parse("12000"), 12_000, "Plain digits")
    expect(EstimationInput.parse("12,000"), 12_000, "Thousands separators are ignored")
    expect(EstimationInput.parse("12k"), 12_000, "k suffix")
    expect(EstimationInput.parse("1.5m"), 1_500_000, "m suffix with a decimal")
    expect(EstimationInput.parse("2B"), 2_000_000_000, "Uppercase B suffix")
    expect(EstimationInput.parse("3e5"), 300_000, "Scientific notation")
    expect(EstimationInput.parse(" 12 k "), 12_000, "Whitespace is ignored")
    expect(EstimationInput.parse(""), nil, "Empty input")
    expect(EstimationInput.parse("abc"), nil, "Non-numeric input")
    expect(EstimationInput.parse("k"), nil, "A bare suffix is not a number")

    let drill = EstimationDrill(
        id: "t", prompt: "p", unit: "u", answer: 1_000, toleranceFactor: 3, working: "w"
    )
    expectTrue(drill.accepts(1_000), "The exact answer is accepted")
    expectTrue(drill.accepts(3_000), "The top of the band is accepted")
    expectTrue(drill.accepts(334), "The bottom of the band is accepted")
    expectTrue(!drill.accepts(3_001), "Just outside the top is rejected")
    expectTrue(!drill.accepts(100), "An order of magnitude out is rejected")
    expectTrue(!drill.accepts(0), "Zero is rejected")
    expectTrue(!drill.accepts(-1_000), "A negative guess is rejected")
}

// MARK: - Curriculum integrity

private func runCurriculumTests() {
    let topics = Curriculum.topics
    let lessons = Curriculum.allLessons

    expectTrue(!topics.isEmpty, "The curriculum has topics")
    expect(Set(topics.map(\.id)).count, topics.count, "Topic ids are unique")
    expect(Set(lessons.map(\.id)).count, lessons.count, "Lesson ids are unique across the whole curriculum")

    expectTrue(!Curriculum.topics(in: .dsa).isEmpty, "The DSA track has topics")
    expectTrue(!Curriculum.topics(in: .systemDesign).isEmpty, "The system design track has topics")

    for topic in topics {
        expectTrue(!topic.lessons.isEmpty, "\(topic.id) has at least one lesson")
        expectTrue(!topic.title.isEmpty, "\(topic.id) has a title")
        expectTrue(!topic.summary.isEmpty, "\(topic.id) has a summary")
        expect(Curriculum.topic(id: topic.id)?.id, topic.id, "\(topic.id) is addressable by id")

        for lesson in topic.lessons {
            expectTrue(!lesson.title.isEmpty, "\(lesson.id) has a title")
            expect(Curriculum.lesson(id: lesson.id)?.id, lesson.id, "\(lesson.id) is addressable by id")
            expect(Curriculum.topic(forLessonID: lesson.id)?.id, topic.id,
                   "\(lesson.id) resolves back to its owning topic")
        }
    }

    expect(Curriculum.topic(id: "nope"), nil, "An unknown topic id resolves to nil")
    expect(Curriculum.lesson(id: "nope"), nil, "An unknown lesson id resolves to nil")

    // Every DSA topic should name the pattern it teaches.
    for topic in Curriculum.topics(in: .dsa) {
        expectTrue(topic.pattern != nil, "DSA topic \(topic.id) names a pattern")
    }
}

private func runLessonContentTests() {
    var quizCount = 0
    var decisionCount = 0
    var drillCount = 0
    var conceptCount = 0
    var visualizerCount = 0
    var queryCount = 0

    for lesson in Curriculum.allLessons {
        switch lesson.kind {
        case .concept(let blocks):
            conceptCount += 1
            expectTrue(!blocks.isEmpty, "Concept \(lesson.id) has content")

        case .quiz(let items):
            quizCount += 1
            expectTrue(!items.isEmpty, "Quiz \(lesson.id) has questions")
            expect(Set(items.map(\.id)).count, items.count, "Quiz \(lesson.id) has unique question ids")
            for item in items {
                expectTrue(item.isWellFormed,
                           "Question \(item.id) is well formed — 2+ unique options, a valid answer index, and an explanation")
            }
            // A perfect run must clear the lesson, or the content is unpassable.
            expectTrue(items.count * 100 / items.count >= ProgressState.passingScore,
                       "A perfect run of \(lesson.id) clears the lesson")

        case .estimation(let drills):
            drillCount += 1
            expectTrue(!drills.isEmpty, "Estimation \(lesson.id) has drills")
            expect(Set(drills.map(\.id)).count, drills.count, "Drill ids are unique in \(lesson.id)")
            for drill in drills {
                expectTrue(drill.answer > 0, "Drill \(drill.id) has a positive answer")
                expectTrue(drill.toleranceFactor >= 1, "Drill \(drill.id) has a sane tolerance")
                expectTrue(drill.accepts(drill.answer), "Drill \(drill.id) accepts its own answer")
                expectTrue(!drill.working.isEmpty, "Drill \(drill.id) shows its working")
                expectTrue(!drill.unit.isEmpty, "Drill \(drill.id) names a unit")
            }

        case .caseStudy(let study):
            expectTrue(!study.decisions.isEmpty, "Case study \(lesson.id) has decisions")
            expectTrue(!study.scenario.isEmpty, "Case study \(lesson.id) has a scenario")
            expectTrue(!study.referenceArchitecture.isEmpty, "Case study \(lesson.id) shows an architecture")
            expect(Set(study.decisions.map(\.id)).count, study.decisions.count,
                   "Decision ids are unique in \(lesson.id)")
            for decision in study.decisions {
                decisionCount += 1
                expectTrue(decision.isWellFormed,
                           "Decision \(decision.id) offers at least one sound and one unsound option, each with a critique")
                expectTrue(!decision.takeaway.isEmpty, "Decision \(decision.id) has a takeaway")
            }

        case .visualizer(let kind):
            visualizerCount += 1
            // A walkthrough with no frames would render an empty state.
            expectTrue(WalkthroughSamples.frameCount(for: kind) > 0,
                       "Walkthrough \(kind.rawValue) produces at least one frame")

        case .approachLab:
            break

        case .query(let scenario):
            queryCount += 1
            expectTrue(!scenario.tables.isEmpty, "Query \(lesson.id) declares its tables")
            expectTrue(!scenario.question.isEmpty, "Query \(lesson.id) states a question")
            // A scenario whose plan cannot execute would render an empty view.
            let frames = QueryEngine.frames(for: scenario)
            expectTrue(!frames.isEmpty, "Query \(lesson.id) produces frames")
            expect(frames.first?.stage, .from, "Query \(lesson.id) starts at FROM")
            expectTrue(scenario.table(named: scenario.plan.from) != nil,
                       "Query \(lesson.id) references a table it ships")
            if let join = scenario.plan.join {
                expectTrue(scenario.table(named: join.table) != nil,
                           "Query \(lesson.id) ships the table it joins to")
            }
            // The checkpoint asks for the row count, so it must be non-negative
            // and consistent with the final frame.
            let rows = QueryEngine.rowCount(for: scenario)
            expectTrue(rows >= 0, "Query \(lesson.id) returns a sane row count")
            expect(frames.last?.relation.rowCount, rows,
                   "Query \(lesson.id) checkpoint matches the final frame")
            expectTrue(Checkpoint.choices(correct: rows).allSatisfy { $0 >= 0 },
                       "Query \(lesson.id) offers no negative row-count options")
        }
    }

    expectTrue(quizCount >= 10, "The curriculum carries a substantial number of quizzes")
    expectTrue(conceptCount >= 10, "The curriculum carries a substantial number of concept lessons")
    expectTrue(visualizerCount >= 10, "The curriculum carries a substantial number of walkthroughs")
    expectTrue(decisionCount >= 8, "The case studies carry a substantial number of decisions")
    expectTrue(drillCount >= 2, "There are estimation lessons in more than one track")
    expectTrue(queryCount >= 5, "The curriculum carries a substantial number of query walkthroughs")

    // Every track must be populated, or a tab renders empty.
    for track in Track.allCases {
        let topics = Curriculum.topics(in: track)
        expectTrue(!topics.isEmpty, "Track \(track.rawValue) has topics")
        expectTrue(topics.flatMap(\.lessons).count >= 4, "Track \(track.rawValue) has a usable number of lessons")
        expectTrue(!track.title.isEmpty && !track.shortTitle.isEmpty, "Track \(track.rawValue) is labelled")
    }
}

// MARK: - SQL engine

private func runSQLValueTests() {
    expect(SQLValue.int(3).display, "3", "Integer display")
    expect(SQLValue.null.display, "NULL", "NULL display")
    expect(SQLValue.text("US").literal, "'US'", "Text literal is quoted")
    expect(SQLValue.real(127.5).display, "127.50", "Fractional real keeps decimals")
    expect(SQLValue.real(127.0).display, "127", "Whole real drops the decimal point")
    expect(SQLValue.int(3).numeric, 3.0, "Integers are numeric")
    expect(SQLValue.null.numeric, nil, "NULL is not numeric")

    // NULL sorts last regardless of direction.
    expectTrue(SQLValue.orderedBefore(.int(1), .int(2)), "Integers order naturally")
    expectTrue(SQLValue.orderedBefore(.int(5), .null), "Values sort before NULL")
    expectTrue(!SQLValue.orderedBefore(.null, .int(5)), "NULL never sorts first")
    expectTrue(SQLValue.orderedBefore(.text("a"), .text("b")), "Text orders lexically")
}

private func runSQLPredicateTests() {
    let relation = Relation(
        columns: ["t.a", "t.b"],
        rows: [[.int(1), .text("x")], [.null, .text("y")]]
    )

    expect(QueryEngine.evaluate(.compare("t.a", .equal, .int(1)), row: relation.rows[0], in: relation),
           .isTrue, "A satisfied comparison is TRUE")
    expect(QueryEngine.evaluate(.compare("t.a", .equal, .int(9)), row: relation.rows[0], in: relation),
           .isFalse, "An unsatisfied comparison is FALSE")

    // The trap: any comparison against NULL is UNKNOWN, so the row is dropped.
    expect(QueryEngine.evaluate(.compare("t.a", .notEqual, .int(1)), row: relation.rows[1], in: relation),
           .unknown, "Comparing NULL yields UNKNOWN, not TRUE")
    expect(QueryEngine.evaluate(.isNull("t.a"), row: relation.rows[1], in: relation),
           .isTrue, "IS NULL detects NULL")
    expect(QueryEngine.evaluate(.isNotNull("t.a"), row: relation.rows[1], in: relation),
           .isFalse, "IS NOT NULL rejects NULL")

    // Three-valued AND/OR.
    expect(SQLTruth.and(.isTrue, .unknown), .unknown, "TRUE AND UNKNOWN is UNKNOWN")
    expect(SQLTruth.and(.isFalse, .unknown), .isFalse, "FALSE AND UNKNOWN is FALSE")
    expect(SQLTruth.or(.isTrue, .unknown), .isTrue, "TRUE OR UNKNOWN is TRUE")
    expect(SQLTruth.or(.isFalse, .unknown), .unknown, "FALSE OR UNKNOWN is UNKNOWN")

    expect(QueryEngine.evaluate(.compare("t.missing", .equal, .int(1)), row: relation.rows[0], in: relation),
           .unknown, "An unknown column yields UNKNOWN rather than crashing")
}

private func runSQLAggregateTests() {
    let relation = Relation(
        columns: ["t.v", "t.g"],
        rows: [
            [.int(10), .text("a")],
            [.null, .text("a")],
            [.int(10), .text("a")],
            [.int(20), .text("a")]
        ]
    )
    let rows = relation.rows

    // The three counts that legitimately disagree.
    expect(QueryEngine.aggregate(.countStar(as: "n"), rows: rows, in: relation), .int(4),
           "COUNT(*) counts rows including NULLs")
    expect(QueryEngine.aggregate(.aggregate(.count, "t.v", as: "n"), rows: rows, in: relation), .int(3),
           "COUNT(column) skips NULLs")
    expect(QueryEngine.aggregate(.countDistinct("t.v", as: "n"), rows: rows, in: relation), .int(2),
           "COUNT(DISTINCT column) skips NULLs and duplicates")

    expect(QueryEngine.aggregate(.aggregate(.sum, "t.v", as: "s"), rows: rows, in: relation), .real(40),
           "SUM ignores NULLs")
    expect(QueryEngine.aggregate(.aggregate(.avg, "t.v", as: "a"), rows: rows, in: relation),
           .real(40.0 / 3.0), "AVG divides by the non-NULL count, not the row count")
    expect(QueryEngine.aggregate(.aggregate(.min, "t.v", as: "m"), rows: rows, in: relation), .int(10),
           "MIN skips NULLs")
    expect(QueryEngine.aggregate(.aggregate(.max, "t.v", as: "m"), rows: rows, in: relation), .int(20),
           "MAX skips NULLs")

    // All-NULL input aggregates to NULL, not zero.
    let allNull = Relation(columns: ["t.v"], rows: [[.null], [.null]])
    expect(QueryEngine.aggregate(.aggregate(.sum, "t.v", as: "s"), rows: allNull.rows, in: allNull), .null,
           "SUM over only NULLs is NULL, not 0")
    expect(QueryEngine.aggregate(.aggregate(.avg, "t.v", as: "a"), rows: allNull.rows, in: allNull), .null,
           "AVG over only NULLs is NULL")
    expect(QueryEngine.aggregate(.countStar(as: "n"), rows: allNull.rows, in: allNull), .int(2),
           "COUNT(*) still counts all-NULL rows")
}

private func runSQLJoinTests() {
    let left = SQLTable(name: "l", columns: ["id", "k"], rows: [
        [.int(1), .int(10)],
        [.int(2), .int(20)],
        [.int(3), .null]
    ])
    let right = SQLTable(name: "r", columns: ["k", "label"], rows: [
        [.int(10), .text("ten")],
        [.int(10), .text("ten-again")],
        [.int(99), .text("orphan")]
    ])
    let scenario = { (kind: JoinKind) in
        QueryScenario(
            intro: "", question: "",
            tables: [left, right],
            plan: QueryPlan(
                from: "l",
                join: Join(kind: kind, table: "r", leftColumn: "l.k", rightColumn: "r.k"),
                select: [.column("l.id"), .column("r.label")]
            )
        )
    }

    // INNER: id 1 matches twice (fan-out), ids 2 and 3 vanish.
    expect(QueryEngine.rowCount(for: scenario(.inner)), 2,
           "INNER JOIN drops unmatched left rows and multiplies matched ones")

    // LEFT: every left row survives; id 1 still fans out to two.
    expect(QueryEngine.rowCount(for: scenario(.left)), 4,
           "LEFT JOIN keeps unmatched left rows and still fans out matches")

    // CROSS: every pairing.
    expect(QueryEngine.rowCount(for: scenario(.cross)), 9, "CROSS JOIN is the product")

    // NULL join keys never match, even against another NULL.
    let nullKeyed = QueryScenario(
        intro: "", question: "",
        tables: [left, SQLTable(name: "r", columns: ["k", "label"], rows: [[.null, .text("nul")]])],
        plan: QueryPlan(
            from: "l",
            join: Join(kind: .inner, table: "r", leftColumn: "l.k", rightColumn: "r.k"),
            select: [.column("l.id")]
        )
    )
    expect(QueryEngine.rowCount(for: nullKeyed), 0, "NULL never equals NULL in a join")
}

private func runSQLPipelineTests() {
    let scenario = QueryScenario(
        intro: "", question: "",
        tables: [SQLCurriculum.authEvents, SQLCurriculum.accountChanges],
        plan: QueryPlan(
            from: "auth_events",
            join: Join(kind: .inner, table: "account_changes",
                       leftColumn: "auth_events.account_id", rightColumn: "account_changes.account_id"),
            filter: .compare("auth_events.success", .equal, .int(1)),
            groupBy: ["auth_events.account_id"],
            having: .compare("logins", .greaterThan, .int(1)),
            select: [.column("auth_events.account_id", as: "account"), .countStar(as: "logins")],
            orderBy: [OrderTerm("logins", descending: true)],
            limit: 2
        )
    )

    let frames = QueryEngine.frames(for: scenario)
    let stages = frames.map(\.stage)
    expect(stages, [.from, .join, .filter, .group, .having, .project, .order, .limit],
           "Frames follow logical execution order, not written order")

    // Every stage does real work in this scenario, which is what makes it a
    // useful teaching example.
    expect(frames[0].relation.rowCount, 11, "FROM starts with every auth event")
    expect(frames[1].relation.rowCount, 8, "JOIN drops accounts with no change and fans out the rest")
    expect(frames[2].relation.rowCount, 7, "WHERE removes the failed login")
    expect(frames[4].relation.rowCount, 2, "HAVING keeps accounts with more than one login")
    expect(frames.last?.relation.rowCount, 2, "LIMIT 2 keeps both surviving groups")

    // Ordering actually sorted.
    let logins = frames.last?.relation.rows.compactMap { frames.last?.relation.value($0, "logins")?.numeric } ?? []
    expect(logins, logins.sorted(by: >), "ORDER BY logins DESC is applied")

    // A plan referencing a missing table yields no frames rather than crashing.
    let broken = QueryScenario(
        intro: "", question: "", tables: [],
        plan: QueryPlan(from: "nope", select: [.countStar(as: "n")])
    )
    expect(QueryEngine.frames(for: broken).count, 0, "A missing base table yields no frames")
}

private func runSQLNullFilterTests() {
    // The lesson's whole point: `<> 'US'` silently drops the NULL-country row.
    let scenario = QueryScenario(
        intro: "", question: "",
        tables: [SQLCurriculum.authEvents],
        plan: QueryPlan(
            from: "auth_events",
            filter: .compare("auth_events.country", .notEqual, .text("US")),
            select: [.column("auth_events.account_id"), .column("auth_events.country")]
        )
    )
    expect(QueryEngine.rowCount(for: scenario), 2, "Only the two NG rows survive")

    let countries = QueryEngine.result(for: scenario).rows.compactMap { row -> String? in
        if case .text(let value) = row[1] { return value }
        return nil
    }
    expectTrue(!countries.contains("NULL"), "The NULL-country row is genuinely absent")

    // Writing it to keep unknowns brings the row back.
    let inclusive = QueryScenario(
        intro: "", question: "",
        tables: [SQLCurriculum.authEvents],
        plan: QueryPlan(
            from: "auth_events",
            filter: .or(.compare("auth_events.country", .notEqual, .text("US")),
                        .isNull("auth_events.country")),
            select: [.column("auth_events.account_id")]
        )
    )
    expect(QueryEngine.rowCount(for: inclusive), 3, "OR IS NULL restores the unknown-geo row")
}

private func runSQLClusterTests() {
    // The shared-device clustering query, in both tracks.
    let scenario = QueryScenario(
        intro: "", question: "",
        tables: [SQLCurriculum.authEvents],
        plan: QueryPlan(
            from: "auth_events",
            groupBy: ["auth_events.device_id"],
            having: .compare("accounts_on_device", .greaterThan, .int(1)),
            select: [
                .column("auth_events.device_id", as: "device"),
                .countDistinct("auth_events.account_id", as: "accounts_on_device")
            ],
            orderBy: [OrderTerm("accounts_on_device", descending: true)]
        )
    )
    let result = QueryEngine.result(for: scenario)
    expect(result.rowCount, 2, "Two devices are shared across accounts")

    guard let top = result.rows.first else {
        failures.append("Expected a top cluster row")
        return
    }
    expect(result.value(top, "device"), .text("D_AGENCY"), "The agency device tops the cluster")
    expect(result.value(top, "accounts_on_device"), .int(3), "It serves three accounts")

    // GROUP BY buckets all NULLs together even though NULL != NULL.
    let nullGroup = QueryScenario(
        intro: "", question: "",
        tables: [SQLCurriculum.authEvents],
        plan: QueryPlan(
            from: "auth_events",
            groupBy: ["auth_events.country"],
            select: [.column("auth_events.country", as: "country"), .countStar(as: "n")]
        )
    )
    let grouped = QueryEngine.result(for: nullGroup)
    expect(grouped.rowCount, 3, "US, NG and NULL form three groups")
}

private func runWalkthroughCoverageTests() {
    // Every kind the enum defines must be usable, whether or not the curriculum
    // currently links to it.
    for kind in VisualizerKind.allCases {
        expectTrue(WalkthroughSamples.frameCount(for: kind) > 0,
                   "\(kind.rawValue) produces frames with its sample input")
        expectTrue(!kind.title.isEmpty, "\(kind.rawValue) has a title")
    }

    // Checkpoint answers must be what the algorithms actually produce, and must
    // appear among the offered choices.
    for kind in VisualizerKind.allCases {
        let answer = WalkthroughSamples.checkpointAnswer(for: kind)
        let choices = Checkpoint.choices(correct: answer)
        expectTrue(choices.contains(answer), "\(kind.rawValue) offers its own checkpoint answer as a choice")
        expect(choices.count, 4, "\(kind.rawValue) offers four choices")
        expect(Set(choices).count, 4, "\(kind.rawValue) choices are distinct")
    }

    // Spot-check the derived answers against independent recomputation.
    expect(WalkthroughSamples.maxWindowSum, 16, "Window checkpoint")
    expect(WalkthroughSamples.pointerComparisons, 3, "Two-pointer checkpoint")
    expect(WalkthroughSamples.searchComparisons, 3, "Binary search checkpoint")
    expect(WalkthroughSamples.prefixRangeSum, 4 + 1 + 5 + 9, "Prefix range checkpoint")
    expect(WalkthroughSamples.monotonicUnanswered, 2, "Monotonic stack checkpoint")
    expect(WalkthroughSamples.heapSwaps, 1, "Heap checkpoint")
    expect(WalkthroughSamples.mergeCount, 6, "Merge sort checkpoint")
    expect(WalkthroughSamples.maxBracketDepth, 3, "Bracket depth checkpoint")
    expect(WalkthroughSamples.treeHeight, 3, "Tree height checkpoint")
    expect(WalkthroughSamples.lcsLength, 4, "LCS checkpoint")
    expect(WalkthroughSamples.topologicalFreeAtStart, 1, "Topological checkpoint")
    expectTrue(WalkthroughSamples.shortestMazePath > 0, "Maze checkpoint is a real distance")
    expectTrue(WalkthroughSamples.cycleRounds > 0, "Cycle checkpoint is a real round count")
}

private func runCheckpointTests() {
    expect(Checkpoint.choices(correct: 16), [14, 15, 16, 17], "Choices cluster around the answer")
    expect(Checkpoint.choices(correct: 0), [-2, -1, 0, 1], "Choices work around zero")
    expect(Checkpoint.choices(correct: 5, count: 1), [5], "A single choice is just the answer")

    for correct in [-30, -1, 0, 7, 250] {
        let choices = Checkpoint.choices(correct: correct)
        expect(choices.count, 4, "Always four options for \(correct)")
        expect(Set(choices).count, 4, "Options are unique for \(correct)")
        expectTrue(choices.contains(correct), "Options include the answer for \(correct)")
        expect(choices, choices.sorted(), "Options are sorted for \(correct)")
    }
}

// MARK: - Run

/// Entry point.
///
/// This is a compiled `@main` rather than a script on purpose. The suite used to
/// be run as `swift Core.swift Tests.swift`, but the interpreter only executes
/// the *first* file it is handed and ignores the rest — so the CI step exited 0
/// without evaluating a single assertion. Building a binary makes a failure
/// impossible to miss.
@main
enum LogicTests {

    static func main() {
        runHashMapTests()
        runSlidingWindowTests()
        runTwoPointerTests()
        runBinarySearchTests()
        runPrefixSumTests()
        runStackTests()
        runHeapTests()
        runLinkedListTests()
        runTreeTests()
        runGraphTests()
        runGridTests()
        runUnionFindTests()
        runDynamicProgrammingTests()
        runIntervalAndSortTests()
        runApproachLabTests()
        runProgressTests()
        runMasteryTests()
        runStreakTests()
        runReviewTests()
        runPersistenceTests()
        runEstimationTests()
        runCurriculumTests()
        runLessonContentTests()
        runSQLValueTests()
        runSQLPredicateTests()
        runSQLAggregateTests()
        runSQLJoinTests()
        runSQLPipelineTests()
        runSQLNullFilterTests()
        runSQLClusterTests()
        runWalkthroughCoverageTests()
        runCheckpointTests()

        guard failures.isEmpty else {
            for failure in failures {
                print("❌ \(failure)")
            }
            print("DSA logic tests failed: \(failures.count) of \(assertions) assertions")
            exit(1)
        }

        print("✅ DSA logic tests passed (\(assertions) assertions)")
    }
}
