//
//  QueryLessonView.swift
//  DSAConqueror
//
//  Steps a query through its logical execution order, showing the intermediate
//  relation at each stage. The clause being applied is highlighted inside the
//  full query text so the gap between written order and execution order is
//  visible rather than merely described.
//

import SwiftUI

struct QueryLessonView: View {

    let scenario: QueryScenario
    let onScore: (Int) -> Void

    private var frames: [QueryFrame] { QueryEngine.frames(for: scenario) }

    var body: some View {
        WalkthroughContainer(
            intro: scenario.intro,
            frameCount: frames.count,
            narration: { frames.indices.contains($0) ? frames[$0].narration : "" },
            checkpoint: CheckpointSpec(
                question: "How many rows does this query return?",
                answer: QueryEngine.rowCount(for: scenario)
            ),
            onScore: onScore
        ) { index in
            let frame = frames.indices.contains(index) ? frames[index] : nil

            VStack(alignment: .leading, spacing: 16) {
                Text(scenario.question)
                    .font(.headline)
                    .fixedSize(horizontal: false, vertical: true)

                QueryTextView(plan: scenario.plan, activeClause: frame?.clause)

                if let frame {
                    stageHeader(frame)
                    RelationTableView(relation: frame.relation)
                    Text(frame.stage.explanation)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }

                DisclosureGroup("Source tables") {
                    VStack(alignment: .leading, spacing: 14) {
                        ForEach(scenario.tables) { table in
                            VStack(alignment: .leading, spacing: 6) {
                                Text(table.name)
                                    .font(.caption.weight(.bold))
                                    .foregroundStyle(.secondary)
                                RelationTableView(
                                    relation: Relation(columns: table.columns, rows: table.rows)
                                )
                            }
                        }
                    }
                    .padding(.top, 8)
                }
                .font(.subheadline.weight(.semibold))
            }
        }
    }

    private func stageHeader(_ frame: QueryFrame) -> some View {
        HStack(spacing: 10) {
            Text(frame.stage.rawValue)
                .font(.caption.weight(.bold))
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(Color.accentColor.opacity(0.18), in: Capsule())

            Text("\(frame.relation.rowCount) row\(frame.relation.rowCount == 1 ? "" : "s")")
                .font(.caption.weight(.semibold))
                .monospacedDigit()
                .foregroundStyle(.secondary)

            if frame.rowDelta != 0 {
                Text(frame.rowDelta > 0 ? "+\(frame.rowDelta)" : "\(frame.rowDelta)")
                    .font(.caption.weight(.bold))
                    .monospacedDigit()
                    .foregroundStyle(frame.rowDelta > 0 ? .orange : .green)
            }

            Spacer()
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Stage \(frame.stage.rawValue), \(frame.relation.rowCount) rows")
    }
}

// MARK: - Query text

/// The query as written, with the clause currently executing highlighted.
struct QueryTextView: View {

    let plan: QueryPlan
    let activeClause: String?

    private var lines: [String] { plan.sqlText.components(separatedBy: "\n") }

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            VStack(alignment: .leading, spacing: 2) {
                ForEach(lines.indices, id: \.self) { index in
                    let line = lines[index]
                    Text(line)
                        .font(.system(size: 12.5, weight: isActive(line) ? .bold : .regular, design: .monospaced))
                        .foregroundStyle(isActive(line) ? Color.primary : Color.secondary)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(
                            isActive(line) ? Color.accentColor.opacity(0.18) : Color.clear,
                            in: RoundedRectangle(cornerRadius: 5)
                        )
                }
            }
            .padding(8)
            .frame(minWidth: 280, alignment: .leading)
        }
        .background(Color.secondary.opacity(0.10), in: RoundedRectangle(cornerRadius: 12))
        .overlay(
            RoundedRectangle(cornerRadius: 12).stroke(Color.secondary.opacity(0.20), lineWidth: 1)
        )
        .animation(.easeInOut(duration: 0.2), value: activeClause)
        .accessibilityLabel("Query. Currently running: \(activeClause ?? "none")")
    }

    /// A clause can span two rendered lines (JOIN and its ON), so match on
    /// containment in either direction rather than equality.
    private func isActive(_ line: String) -> Bool {
        guard let activeClause else { return false }
        let trimmed = line.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else { return false }
        return activeClause.contains(trimmed) || trimmed.contains(activeClause)
    }
}

// MARK: - Relation table

struct RelationTableView: View {

    let relation: Relation
    /// Rows are capped rather than vertically scrolled. A nested vertical
    /// ScrollView inside the lesson's own ScrollView misreports its height and
    /// lets following content overlap the table.
    var maxRows: Int = 8

    private var visibleRows: [[SQLValue]] { Array(relation.rows.prefix(maxRows)) }
    private var hiddenCount: Int { max(0, relation.rows.count - maxRows) }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            if relation.columns.isEmpty {
                Text("no columns")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            } else {
                ScrollView(.horizontal, showsIndicators: true) {
                    VStack(alignment: .leading, spacing: 0) {
                        header
                        if visibleRows.isEmpty {
                            Text("0 rows")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(.secondary)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 10)
                        } else {
                            ForEach(visibleRows.indices, id: \.self) { index in
                                row(visibleRows[index], striped: !index.isMultiple(of: 2))
                            }
                        }
                    }
                }
                .background(Color.secondary.opacity(0.06), in: RoundedRectangle(cornerRadius: 10))
                .overlay(
                    RoundedRectangle(cornerRadius: 10).stroke(Color.secondary.opacity(0.18), lineWidth: 1)
                )

                if hiddenCount > 0 {
                    Text("+ \(hiddenCount) more row\(hiddenCount == 1 ? "" : "s")")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilitySummary)
    }

    private var header: some View {
        HStack(spacing: 0) {
            ForEach(relation.columns.indices, id: \.self) { index in
                Text(shortName(relation.columns[index]))
                    .font(.caption2.weight(.bold))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                    .frame(width: 96, alignment: .leading)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 7)
            }
        }
        .background(Color.secondary.opacity(0.12))
    }

    private func row(_ values: [SQLValue], striped: Bool) -> some View {
        HStack(spacing: 0) {
            ForEach(values.indices, id: \.self) { index in
                Text(values[index].display)
                    .font(.system(size: 12, weight: .regular, design: .monospaced))
                    .foregroundStyle(values[index].isNull ? Color.orange : Color.primary)
                    .lineLimit(1)
                    .frame(width: 96, alignment: .leading)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 6)
            }
        }
        .background(striped ? Color.secondary.opacity(0.06) : Color.clear)
    }

    /// Qualified names are long; the table prefix is redundant once the header
    /// is read in context.
    private func shortName(_ column: String) -> String {
        guard let dot = column.lastIndex(of: ".") else { return column }
        return String(column[column.index(after: dot)...])
    }

    private var accessibilitySummary: String {
        let columns = relation.columns.map(shortName).joined(separator: ", ")
        return "Table with \(relation.rowCount) rows. Columns: \(columns)."
    }
}
