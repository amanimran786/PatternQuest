//
//  DiagramViews.swift
//  DSAConqueror
//
//  The non-array visuals: grids, trees, DP tables and node chains. Each sizes
//  itself from the available width rather than assuming a device, so the same
//  drawing works on a phone and on an iPad split view.
//

import SwiftUI

// MARK: - Grid

struct GridBoardView: View {

    let grid: Grid
    let visited: Set<GridPoint>
    let pending: Set<GridPoint>
    let path: Set<GridPoint>
    let current: GridPoint?

    private let spacing: CGFloat = 4
    private let maxCell: CGFloat = 42

    var body: some View {
        GeometryReader { geometry in
            let cell = cellSize(for: geometry.size.width)
            VStack(spacing: spacing) {
                ForEach(0..<grid.rows, id: \.self) { row in
                    HStack(spacing: spacing) {
                        ForEach(0..<grid.columns, id: \.self) { column in
                            square(GridPoint(row, column), size: cell)
                        }
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .frame(height: boardHeight)
    }

    private func cellSize(for width: CGFloat) -> CGFloat {
        guard grid.columns > 0 else { return maxCell }
        let available = width - spacing * CGFloat(grid.columns - 1)
        return min(maxCell, max(18, available / CGFloat(grid.columns)))
    }

    private var boardHeight: CGFloat {
        CGFloat(grid.rows) * maxCell + CGFloat(max(0, grid.rows - 1)) * spacing
    }

    private func square(_ point: GridPoint, size: CGFloat) -> some View {
        let isWall = grid.walls.contains(point)
        let isStart = point == grid.start
        let isGoal = point == grid.goal

        return RoundedRectangle(cornerRadius: 6)
            .fill(fill(point))
            .overlay(
                RoundedRectangle(cornerRadius: 6)
                    .stroke(current == point ? Color.accentColor : Color.clear, lineWidth: 2.5)
            )
            .overlay(marker(isStart: isStart, isGoal: isGoal, isWall: isWall, size: size))
            .frame(width: size, height: size)
            .animation(.easeInOut(duration: 0.2), value: fill(point))
            .accessibilityLabel(label(point, isWall: isWall, isStart: isStart, isGoal: isGoal))
    }

    @ViewBuilder
    private func marker(isStart: Bool, isGoal: Bool, isWall: Bool, size: CGFloat) -> some View {
        if isStart {
            Text("S").font(.system(size: size * 0.42, weight: .bold)).foregroundStyle(.white)
        } else if isGoal {
            Text("G").font(.system(size: size * 0.42, weight: .bold)).foregroundStyle(.white)
        } else if isWall {
            Image(systemName: "xmark").font(.system(size: size * 0.3, weight: .bold)).foregroundStyle(.secondary)
        }
    }

    private func fill(_ point: GridPoint) -> Color {
        if grid.walls.contains(point) { return .secondary.opacity(0.28) }
        if point == grid.start { return .blue }
        if point == grid.goal { return path.contains(point) ? .green : .orange }
        if path.contains(point) { return .green.opacity(0.55) }
        if visited.contains(point) { return .accentColor.opacity(0.30) }
        if pending.contains(point) { return .accentColor.opacity(0.12) }
        return .secondary.opacity(0.08)
    }

    private func label(_ point: GridPoint, isWall: Bool, isStart: Bool, isGoal: Bool) -> String {
        var state = "unexplored"
        if isWall { state = "wall" }
        else if path.contains(point) { state = "on the path" }
        else if visited.contains(point) { state = "visited" }
        else if pending.contains(point) { state = "queued" }

        var name = "Row \(point.row), column \(point.column)"
        if isStart { name += ", start" }
        if isGoal { name += ", goal" }
        return "\(name), \(state)"
    }
}

// MARK: - Binary tree

struct TreeDiagramView: View {

    let tree: BinaryTree
    let visitedSlots: [Int]
    let currentSlot: Int?

    private let nodeSize: CGFloat = 38
    private let levelHeight: CGFloat = 62

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                edges(in: geometry.size)
                nodes(in: geometry.size)
            }
        }
        .frame(height: CGFloat(max(1, tree.depth)) * levelHeight)
    }

    /// Nodes are laid out by their position within their level, which keeps a
    /// complete tree evenly spaced without any measurement pass.
    private func position(of slot: Int, in size: CGSize) -> CGPoint {
        let level = tree.level(of: slot)
        let firstSlotOnLevel = (1 << level) - 1
        let indexOnLevel = slot - firstSlotOnLevel
        let slotsOnLevel = 1 << level

        let columnWidth = size.width / CGFloat(slotsOnLevel)
        let x = columnWidth * (CGFloat(indexOnLevel) + 0.5)
        let y = levelHeight * (CGFloat(level) + 0.5)
        return CGPoint(x: x, y: y)
    }

    private func edges(in size: CGSize) -> some View {
        Path { path in
            for slot in tree.occupiedSlots {
                let start = position(of: slot, in: size)
                for child in [tree.leftChild(of: slot), tree.rightChild(of: slot)] where tree.exists(child) {
                    path.move(to: start)
                    path.addLine(to: position(of: child, in: size))
                }
            }
        }
        .stroke(Color.secondary.opacity(0.35), lineWidth: 1.5)
    }

    private func nodes(in size: CGSize) -> some View {
        ForEach(tree.occupiedSlots, id: \.self) { slot in
            let visited = visitedSlots.contains(slot)
            let isCurrent = slot == currentSlot
            let order = visitedSlots.firstIndex(of: slot).map { $0 + 1 }

            ZStack {
                Circle()
                    .fill(isCurrent ? Color.accentColor : (visited ? Color.green.opacity(0.30) : Color.secondary.opacity(0.12)))
                Circle()
                    .stroke(isCurrent ? Color.accentColor : (visited ? Color.green : Color.secondary.opacity(0.35)),
                            lineWidth: isCurrent ? 2.5 : 1)

                VStack(spacing: 0) {
                    Text("\(tree.value(at: slot) ?? 0)")
                        .font(.system(size: 15, weight: .semibold, design: .rounded))
                        .foregroundStyle(isCurrent ? Color.white : Color.primary)
                    if let order, !isCurrent {
                        Text("#\(order)")
                            .font(.system(size: 9, weight: .bold))
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .frame(width: nodeSize, height: nodeSize)
            .position(position(of: slot, in: size))
            .animation(.easeInOut(duration: 0.2), value: visitedSlots)
            .accessibilityLabel(
                "Node \(tree.value(at: slot) ?? 0)"
                + (isCurrent ? ", current" : (visited ? ", visited position \(order ?? 0)" : ", not yet visited"))
            )
        }
    }
}

// MARK: - DP table

struct DPGridView: View {

    let table: [[Int]]
    let rowLabels: [String]
    let columnLabels: [String]
    let filling: DPCell?
    let dependencies: [DPCell]

    private let maxCell: CGFloat = 34
    private let spacing: CGFloat = 3

    var body: some View {
        GeometryReader { geometry in
            let columns = (table.first?.count ?? 0) + 1
            let cell = min(maxCell, max(16, (geometry.size.width - spacing * CGFloat(columns)) / CGFloat(max(1, columns))))

            VStack(spacing: spacing) {
                headerRow(cell: cell)
                ForEach(table.indices, id: \.self) { row in
                    HStack(spacing: spacing) {
                        label(rowLabels.indices.contains(row) ? rowLabels[row] : "", cell: cell)
                        ForEach(table[row].indices, id: \.self) { column in
                            valueCell(row: row, column: column, cell: cell)
                        }
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .frame(height: CGFloat(table.count + 1) * (maxCell + spacing))
    }

    private func headerRow(cell: CGFloat) -> some View {
        HStack(spacing: spacing) {
            label("", cell: cell)
            ForEach(0..<(table.first?.count ?? 0), id: \.self) { column in
                label(columnLabels.indices.contains(column) ? columnLabels[column] : "", cell: cell)
            }
        }
    }

    private func label(_ text: String, cell: CGFloat) -> some View {
        Text(text)
            .font(.system(size: cell * 0.42, weight: .bold, design: .rounded))
            .foregroundStyle(.secondary)
            .frame(width: cell, height: cell)
    }

    private func valueCell(row: Int, column: Int, cell: CGFloat) -> some View {
        let isFilling = filling?.row == row && filling?.column == column
        let isDependency = dependencies.contains { $0.row == row && $0.column == column }

        return Text("\(table[row][column])")
            .font(.system(size: cell * 0.42, weight: isFilling ? .bold : .regular, design: .rounded))
            .foregroundStyle(isFilling ? Color.white : Color.primary)
            .frame(width: cell, height: cell)
            .background(
                RoundedRectangle(cornerRadius: 5)
                    .fill(isFilling ? Color.accentColor
                          : (isDependency ? Color.orange.opacity(0.30) : Color.secondary.opacity(0.10)))
            )
            .animation(.easeInOut(duration: 0.18), value: isFilling)
            .accessibilityLabel(
                "Row \(row), column \(column), value \(table[row][column])"
                + (isFilling ? ", being filled" : (isDependency ? ", input to the current cell" : ""))
            )
    }
}

// MARK: - Linked list

struct NodeChainView: View {

    let list: LinkedListSpec
    let slow: Int
    let fast: Int?

    private let nodeSize: CGFloat = 46

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 6) {
                ForEach(list.values.indices, id: \.self) { index in
                    node(at: index)
                    if index < list.values.count - 1 {
                        Image(systemName: "arrow.right")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
                // A tail that points backwards is what makes the list cyclic.
                if let last = list.values.indices.last, let target = list.nextIndex(after: last) {
                    Image(systemName: "arrow.uturn.left")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(.orange)
                    Text("back to \(list.values[target])")
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(.orange)
                }
            }
            .padding(.vertical, 6)
        }
    }

    private func node(at index: Int) -> some View {
        let isSlow = index == slow
        let isFast = index == fast
        let both = isSlow && isFast

        return VStack(spacing: 4) {
            ZStack {
                RoundedRectangle(cornerRadius: 10)
                    .fill(both ? Color.green.opacity(0.30)
                          : (isSlow || isFast ? Color.accentColor.opacity(0.22) : Color.secondary.opacity(0.10)))
                RoundedRectangle(cornerRadius: 10)
                    .stroke(both ? Color.green : (isSlow || isFast ? Color.accentColor : Color.secondary.opacity(0.30)),
                            lineWidth: both || isSlow || isFast ? 2.5 : 1)
                Text("\(list.values[index])")
                    .font(.system(size: 16, weight: .semibold, design: .rounded))
            }
            .frame(width: nodeSize, height: nodeSize)

            Text(markerText(isSlow: isSlow, isFast: isFast))
                .font(.caption2.weight(.bold))
                .foregroundStyle(both ? .green : .secondary)
                .frame(height: 14)
        }
        .animation(.easeInOut(duration: 0.2), value: slow)
        .animation(.easeInOut(duration: 0.2), value: fast)
        .accessibilityLabel("Node \(list.values[index])\(markerText(isSlow: isSlow, isFast: isFast).isEmpty ? "" : ", \(markerText(isSlow: isSlow, isFast: isFast))")")
    }

    private func markerText(isSlow: Bool, isFast: Bool) -> String {
        if isSlow && isFast { return "S F" }
        if isSlow { return "S" }
        if isFast { return "F" }
        return ""
    }
}
