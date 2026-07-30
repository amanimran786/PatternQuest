//
//  ArrayStripView.swift
//  DSAConqueror
//
//  Shared array visualizer for every stepping level.
//
//  Sizing rule: cells shrink (within bounds) so the whole array fits on screen,
//  and only fall back to horizontal scrolling when even the minimum cell size
//  won't fit. Cell width is solved for against a *fixed* spacing, so the row can
//  never total more than the space available — the earlier version clamped width
//  and spacing independently and overflowed the screen edge.
//

import SwiftUI

enum CellEmphasis: Equatable, Sendable {
    case idle
    case active
    case success
    case eliminated

    var fill: Color {
        switch self {
        case .idle: Color.secondary.opacity(0.12)
        case .active: Color.accentColor.opacity(0.22)
        case .success: Color.green.opacity(0.25)
        case .eliminated: Color.secondary.opacity(0.05)
        }
    }

    var stroke: Color {
        switch self {
        case .idle: Color.secondary.opacity(0.30)
        case .active: Color.accentColor
        case .success: Color.green
        case .eliminated: Color.secondary.opacity(0.15)
        }
    }

    var strokeWidth: CGFloat {
        switch self {
        case .idle, .eliminated: 1
        case .active, .success: 2.5
        }
    }

    var textColor: Color {
        self == .eliminated ? .secondary.opacity(0.5) : .primary
    }

    /// Spoken description for VoiceOver.
    var accessibilityWord: String {
        switch self {
        case .idle: "inactive"
        case .active: "active"
        case .success: "match"
        case .eliminated: "eliminated"
        }
    }
}

struct ArrayStripView: View {

    let values: [Int]
    /// Emphasis for each index.
    let emphasis: (Int) -> CellEmphasis
    /// Short marker under a cell, e.g. "L", "R", "mid". Empty string for none.
    var marker: (Int) -> String = { _ in "" }
    /// Index kept visible when the strip has to scroll.
    var focusIndex: Int?

    private let spacing: CGFloat = 8
    private let minCell: CGFloat = 34
    private let maxCell: CGFloat = 52
    private let markerHeight: CGFloat = 18

    private var stripHeight: CGFloat { maxCell + 4 + markerHeight + 12 }

    var body: some View {
        GeometryReader { geometry in
            Group {
                if let size = fittedCellSize(for: geometry.size.width) {
                    HStack(spacing: spacing) {
                        ForEach(values.indices, id: \.self) { index in
                            cell(at: index, size: size)
                        }
                    }
                    .frame(maxWidth: .infinity)
                } else {
                    scrollingStrip
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .frame(height: stripHeight)
    }

    /// Cell width that lets every value fit at once, or nil when the row has to
    /// scroll instead.
    private func fittedCellSize(for width: CGFloat) -> CGFloat? {
        guard !values.isEmpty, width > 0 else { return nil }
        let totalSpacing = spacing * CGFloat(values.count - 1)
        let ideal = (width - totalSpacing) / CGFloat(values.count)
        guard ideal >= minCell else { return nil }
        return min(maxCell, ideal)
    }

    private var scrollingStrip: some View {
        ScrollViewReader { proxy in
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: spacing) {
                    ForEach(values.indices, id: \.self) { index in
                        cell(at: index, size: minCell)
                            .id(index)
                    }
                }
                .padding(.horizontal, 4)
            }
            // Scrolling on appear as well as on change matters: without it the
            // focused cell starts off-screen and the first frame looks empty.
            .onAppear { scroll(proxy, to: focusIndex, animated: false) }
            .onChange(of: focusIndex) { _, newValue in
                scroll(proxy, to: newValue, animated: true)
            }
        }
    }

    private func scroll(_ proxy: ScrollViewProxy, to index: Int?, animated: Bool) {
        guard let index, values.indices.contains(index) else { return }
        guard animated else {
            proxy.scrollTo(index, anchor: .center)
            return
        }
        withAnimation(.easeInOut(duration: 0.25)) {
            proxy.scrollTo(index, anchor: .center)
        }
    }

    private func cell(at index: Int, size: CGFloat) -> some View {
        let style = emphasis(index)
        let label = marker(index)

        return VStack(spacing: 4) {
            Text("\(values[index])")
                .font(.system(size: max(13, size * 0.40), weight: .semibold, design: .rounded))
                .minimumScaleFactor(0.6)
                .lineLimit(1)
                .foregroundStyle(style.textColor)
                .frame(width: size, height: size)
                .background(style.fill, in: RoundedRectangle(cornerRadius: 10))
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(style.stroke, lineWidth: style.strokeWidth)
                )

            // Always reserve the marker row so cells never change height and
            // shift the row when two markers land on the same index.
            Text(label)
                .font(.caption2.weight(.bold))
                .foregroundStyle(.secondary)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .frame(height: markerHeight)
        }
        .animation(.easeInOut(duration: 0.2), value: style)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilityLabel(index: index, style: style, marker: label))
    }

    private func accessibilityLabel(index: Int, style: CellEmphasis, marker: String) -> String {
        var parts = ["Index \(index), value \(values[index]), \(style.accessibilityWord)"]
        if !marker.isEmpty { parts.append("marker \(marker)") }
        return parts.joined(separator: ", ")
    }
}

#Preview {
    VStack(spacing: 24) {
        ArrayStripView(
            values: [1, 3, -1, -3, 5, 3, 6, 7],
            emphasis: { (2...4).contains($0) ? .active : .idle },
            marker: { index in index == 2 ? "L" : (index == 4 ? "R" : "") },
            focusIndex: 4
        )

        ArrayStripView(
            values: Array(1...16),
            emphasis: { $0 == 9 ? .success : ($0 > 11 ? .eliminated : .idle) },
            marker: { $0 == 9 ? "mid" : "" },
            focusIndex: 9
        )
    }
    .padding()
}
