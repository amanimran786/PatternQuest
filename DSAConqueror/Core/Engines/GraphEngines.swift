//
//  GraphEngines.swift
//  DSAConqueror
//
//  Grid and graph walkthroughs. BFS and DFS run over the same maze on purpose:
//  seeing the same start and goal explored by layers versus explored by depth
//  is the clearest way to show why only one of them gives a shortest path.
//

import Foundation

// MARK: - Grid traversal

struct TraversalFrame: Equatable, Sendable, Identifiable {
    let index: Int
    let current: GridPoint
    /// Points already dequeued/popped and finished with.
    let visited: [GridPoint]
    /// Points discovered and waiting — the queue for BFS, the stack for DFS.
    let pending: [GridPoint]
    /// Path back to the start through the current point.
    let pathSoFar: [GridPoint]
    let reachedGoal: Bool
    let narration: String

    var id: Int { index }
}

enum GridTraversalEngine {

    /// Breadth-first. Explores in rings of equal distance, so the first time it
    /// touches the goal it has taken a shortest path.
    static func breadthFirstFrames(_ grid: Grid) -> [TraversalFrame] {
        traverse(grid, breadthFirst: true)
    }

    /// Depth-first. Commits to one corridor until it dead-ends, so the path it
    /// finds is a valid route but not necessarily a short one.
    static func depthFirstFrames(_ grid: Grid) -> [TraversalFrame] {
        traverse(grid, breadthFirst: false)
    }

    private static func traverse(_ grid: Grid, breadthFirst: Bool) -> [TraversalFrame] {
        guard grid.isOpen(grid.start), grid.isOpen(grid.goal) else { return [] }

        var frames: [TraversalFrame] = []
        var pending: [GridPoint] = [grid.start]
        var cameFrom: [GridPoint: GridPoint] = [:]
        var seen: Set<GridPoint> = [grid.start]
        var visited: [GridPoint] = []

        while !pending.isEmpty {
            // The only difference between the two searches: which end we take
            // the next point from.
            let current = breadthFirst ? pending.removeFirst() : pending.removeLast()
            visited.append(current)

            let path = reconstructPath(to: current, cameFrom: cameFrom, start: grid.start)
            let atGoal = current == grid.goal

            var discovered: [GridPoint] = []
            if !atGoal {
                for neighbour in grid.neighbours(of: current) where !seen.contains(neighbour) {
                    seen.insert(neighbour)
                    cameFrom[neighbour] = current
                    pending.append(neighbour)
                    discovered.append(neighbour)
                }
            }

            frames.append(
                TraversalFrame(
                    index: frames.count,
                    current: current,
                    visited: visited,
                    pending: pending,
                    pathSoFar: path,
                    reachedGoal: atGoal,
                    narration: narration(
                        breadthFirst: breadthFirst,
                        current: current,
                        discovered: discovered,
                        pending: pending.count,
                        atGoal: atGoal,
                        pathLength: path.count
                    )
                )
            )

            if atGoal { break }
        }
        return frames
    }

    private static func narration(
        breadthFirst: Bool,
        current: GridPoint,
        discovered: [GridPoint],
        pending: Int,
        atGoal: Bool,
        pathLength: Int
    ) -> String {
        if atGoal {
            return breadthFirst
                ? "Reached the goal in \(pathLength - 1) steps. BFS finishes a whole ring before starting the next, so this is the shortest route."
                : "Reached the goal after \(pathLength - 1) steps — a valid route, but DFS made no attempt to keep it short."
        }
        let source = breadthFirst ? "front of the queue" : "top of the stack"
        guard !discovered.isEmpty else {
            return "Dead end at (\(current.row), \(current.column)) — nothing new to add, so take the next from the \(source)."
        }
        return "Visit (\(current.row), \(current.column)), discover \(discovered.count) neighbour(s). \(pending) waiting on the \(breadthFirst ? "queue" : "stack")."
    }

    private static func reconstructPath(
        to point: GridPoint,
        cameFrom: [GridPoint: GridPoint],
        start: GridPoint
    ) -> [GridPoint] {
        var path = [point]
        var current = point
        while current != start, let previous = cameFrom[current] {
            path.append(previous)
            current = previous
        }
        return path.reversed()
    }

    /// Length in steps of the shortest start-to-goal route, or nil when the
    /// goal is walled off. Used to check the BFS walkthrough.
    static func shortestPathLength(_ grid: Grid) -> Int? {
        let frames = breadthFirstFrames(grid)
        guard let final = frames.last, final.reachedGoal else { return nil }
        return final.pathSoFar.count - 1
    }
}

// MARK: - Topological sort

struct TopologicalFrame: Equatable, Sendable, Identifiable {
    let index: Int
    let emitted: [Int]
    let ready: [Int]
    let degrees: [Int]
    let justEmitted: Int?
    let narration: String

    var id: Int { index }
}

enum TopologicalSortEngine {

    /// Kahn's algorithm, one frame per node emitted.
    static func frames(_ graph: GraphSpec) -> [TopologicalFrame] {
        var degrees = graph.inDegrees()
        var ready = (0..<graph.nodeCount).filter { degrees[$0] == 0 }.sorted()
        var emitted: [Int] = []

        var frames: [TopologicalFrame] = [
            TopologicalFrame(
                index: 0,
                emitted: [],
                ready: ready,
                degrees: degrees,
                justEmitted: nil,
                narration: ready.isEmpty
                    ? "Nothing has an in-degree of 0, so every node depends on another — this graph is cyclic and cannot be ordered."
                    : "Start with the \(ready.count) node(s) that nothing depends on: \(names(ready, in: graph))."
            )
        ]

        while !ready.isEmpty {
            let node = ready.removeFirst()
            emitted.append(node)

            var unlocked: [Int] = []
            for neighbour in graph.outgoing(from: node) {
                degrees[neighbour] -= 1
                if degrees[neighbour] == 0 {
                    ready.append(neighbour)
                    unlocked.append(neighbour)
                }
            }
            ready.sort()

            frames.append(
                TopologicalFrame(
                    index: frames.count,
                    emitted: emitted,
                    ready: ready,
                    degrees: degrees,
                    justEmitted: node,
                    narration: unlocked.isEmpty
                        ? "Emit \(graph.nodeNames[node]). Nothing new became free."
                        : "Emit \(graph.nodeNames[node]), which frees \(names(unlocked, in: graph))."
                )
            )
        }

        if emitted.count != graph.nodeCount {
            frames.append(
                TopologicalFrame(
                    index: frames.count,
                    emitted: emitted,
                    ready: [],
                    degrees: degrees,
                    justEmitted: nil,
                    narration: "\(graph.nodeCount - emitted.count) node(s) never reached in-degree 0. They form a cycle, so no valid order exists."
                )
            )
        }
        return frames
    }

    private static func names(_ nodes: [Int], in graph: GraphSpec) -> String {
        nodes.compactMap { graph.nodeNames.indices.contains($0) ? graph.nodeNames[$0] : nil }
            .joined(separator: ", ")
    }
}

// MARK: - Union find

struct UnionFrame: Equatable, Sendable, Identifiable {
    let index: Int
    let parent: [Int]
    let pair: [Int]
    let didMerge: Bool
    let componentCount: Int
    let narration: String

    var id: Int { index }
}

enum UnionFindEngine {

    /// One frame per union attempt over `count` elements.
    static func frames(count: Int, unions: [[Int]]) -> [UnionFrame] {
        var structure = UnionFind(count: count)
        var frames: [UnionFrame] = [
            UnionFrame(
                index: 0,
                parent: structure.parent,
                pair: [],
                didMerge: false,
                componentCount: structure.componentCount(),
                narration: "Every element starts as its own set — \(count) components."
            )
        ]

        for pair in unions where pair.count == 2 {
            let merged = structure.union(pair[0], pair[1])
            frames.append(
                UnionFrame(
                    index: frames.count,
                    parent: structure.parent,
                    pair: pair,
                    didMerge: merged,
                    componentCount: structure.componentCount(),
                    narration: merged
                        ? "union(\(pair[0]), \(pair[1])) joins two separate sets — one fewer component."
                        : "union(\(pair[0]), \(pair[1])) changes nothing: they already share a root. In a cycle-detection pass, this edge is the cycle."
                )
            )
        }
        return frames
    }
}
