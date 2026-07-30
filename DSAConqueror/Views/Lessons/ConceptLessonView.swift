//
//  ConceptLessonView.swift
//  DSAConqueror
//
//  Renders a concept lesson from its content blocks.
//

import SwiftUI

struct ConceptLessonView: View {

    let blocks: [ContentBlock]
    let isComplete: Bool
    let onComplete: () -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                ForEach(Array(blocks.enumerated()), id: \.offset) { _, block in
                    view(for: block)
                }

                completionButton
                    .padding(.top, 8)
            }
            .padding()
            .frame(maxWidth: 680)
            .frame(maxWidth: .infinity)
        }
    }

    @ViewBuilder
    private func view(for block: ContentBlock) -> some View {
        switch block {
        case .heading(let text):
            Text(text)
                .font(.title3.weight(.bold))
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 4)

        case .paragraph(let text):
            Text(text)
                .font(.body)
                .fixedSize(horizontal: false, vertical: true)

        case .bullets(let items):
            VStack(alignment: .leading, spacing: 8) {
                ForEach(Array(items.enumerated()), id: \.offset) { _, item in
                    HStack(alignment: .firstTextBaseline, spacing: 10) {
                        Circle()
                            .fill(Color.accentColor)
                            .frame(width: 5, height: 5)
                            .padding(.top, 6)
                        Text(item)
                            .font(.body)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }

        case .code(let source):
            CodeBlockView(source: source)

        case .callout(let icon, let text):
            Label {
                Text(text).fixedSize(horizontal: false, vertical: true)
            } icon: {
                Image(systemName: icon)
            }
            .font(.subheadline)
            .padding()
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.accentColor.opacity(0.10), in: RoundedRectangle(cornerRadius: 14))
            .overlay(
                RoundedRectangle(cornerRadius: 14).stroke(Color.accentColor.opacity(0.25), lineWidth: 1)
            )

        case .complexity(let rows):
            ComplexityTableView(rows: rows)
        }
    }

    private var completionButton: some View {
        Button(action: onComplete) {
            Label(
                isComplete ? "Reviewed" : "Mark as understood",
                systemImage: isComplete ? "checkmark.circle.fill" : "checkmark.circle"
            )
            .font(.body.weight(.semibold))
            .frame(maxWidth: .infinity)
            .frame(height: 48)
        }
        .buttonStyle(.borderedProminent)
        .tint(isComplete ? .green : .accentColor)
    }
}

// MARK: - Code

struct CodeBlockView: View {

    let source: String

    var body: some View {
        ScrollView(.horizontal, showsIndicators: true) {
            Text(source)
                .font(.system(size: 12.5, weight: .regular, design: .monospaced))
                .textSelection(.enabled)
                .padding(12)
        }
        .background(Color.secondary.opacity(0.10), in: RoundedRectangle(cornerRadius: 12))
        .overlay(
            RoundedRectangle(cornerRadius: 12).stroke(Color.secondary.opacity(0.20), lineWidth: 1)
        )
        .accessibilityLabel("Code sample")
        .accessibilityValue(source)
    }
}

// MARK: - Complexity table

struct ComplexityTableView: View {

    let rows: [ComplexityRow]

    private var showsSpace: Bool { rows.contains { $0.space != "—" } }

    var body: some View {
        VStack(spacing: 0) {
            header
            ForEach(Array(rows.enumerated()), id: \.offset) { position, row in
                HStack(alignment: .top, spacing: 8) {
                    Text(row.operation)
                        .font(.footnote)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    Text(row.time)
                        .font(.footnote.weight(.semibold))
                        .monospacedDigit()
                        .frame(width: 110, alignment: .leading)
                    if showsSpace {
                        Text(row.space)
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                            .frame(width: 78, alignment: .leading)
                    }
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(position.isMultiple(of: 2) ? Color.clear : Color.secondary.opacity(0.06))
                .accessibilityElement(children: .combine)
                .accessibilityLabel("\(row.operation): \(row.time) time\(showsSpace ? ", \(row.space) space" : "")")
            }
        }
        .background(Color.secondary.opacity(0.06), in: RoundedRectangle(cornerRadius: 12))
        .overlay(
            RoundedRectangle(cornerRadius: 12).stroke(Color.secondary.opacity(0.18), lineWidth: 1)
        )
    }

    private var header: some View {
        HStack(spacing: 8) {
            Text("Operation")
                .frame(maxWidth: .infinity, alignment: .leading)
            Text("Time")
                .frame(width: 110, alignment: .leading)
            if showsSpace {
                Text("Space")
                    .frame(width: 78, alignment: .leading)
            }
        }
        .font(.caption2.weight(.bold))
        .foregroundStyle(.secondary)
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(Color.secondary.opacity(0.10))
        .accessibilityHidden(true)
    }
}
