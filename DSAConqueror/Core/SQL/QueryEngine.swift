//
//  QueryEngine.swift
//  DSAConqueror
//
//  Executes a query plan one stage at a time, emitting a frame per stage.
//
//  The frames follow the *logical execution order* — FROM, JOIN, WHERE, GROUP
//  BY, HAVING, SELECT, ORDER BY, LIMIT — which is deliberately not the order the
//  query is written in. Seeing WHERE run before SELECT, and GROUP BY run before
//  HAVING, is the single most useful thing a SQL learner can internalise: it
//  explains why you cannot filter on a SELECT alias in WHERE, and why HAVING
//  exists at all.
//

import Foundation

// MARK: - Stages

enum QueryStage: String, Hashable, Sendable, CaseIterable {
    case from = "FROM"
    case join = "JOIN"
    case filter = "WHERE"
    case group = "GROUP BY"
    case having = "HAVING"
    case project = "SELECT"
    case order = "ORDER BY"
    case limit = "LIMIT"

    var explanation: String {
        switch self {
        case .from: "Start from the base table. Nothing has been filtered or reshaped yet."
        case .join: "Match rows from the second table. This runs before WHERE, so the join can widen the row count before anything is filtered out."
        case .filter: "Drop rows that fail the condition. This runs before SELECT, which is why a SELECT alias is not visible here."
        case .group: "Collapse rows into buckets sharing the same key. After this point only aggregates and the grouping columns are addressable."
        case .having: "Filter the groups. HAVING exists because WHERE already ran, before the aggregates were computed."
        case .project: "Compute the output columns, including any aggregates over each group."
        case .order: "Sort the result. This runs near the end, so it can use SELECT aliases that WHERE could not."
        case .limit: "Truncate the sorted result."
        }
    }
}

// MARK: - Frames

struct QueryFrame: Equatable, Sendable, Identifiable {
    let index: Int
    let stage: QueryStage
    /// The clause of the query this stage corresponds to.
    let clause: String
    let relation: Relation
    let inputRowCount: Int
    let narration: String

    var id: Int { index }
    var rowDelta: Int { relation.rowCount - inputRowCount }
}

// MARK: - Three-valued logic

/// SQL comparisons are not boolean. Anything involving NULL is UNKNOWN, and a
/// row only survives WHERE when the predicate is definitively TRUE — which is
/// why `WHERE col <> 'x'` silently drops NULL rows.
enum SQLTruth: Hashable, Sendable {
    case isTrue
    case isFalse
    case unknown

    static func and(_ lhs: SQLTruth, _ rhs: SQLTruth) -> SQLTruth {
        if lhs == .isFalse || rhs == .isFalse { return .isFalse }
        if lhs == .unknown || rhs == .unknown { return .unknown }
        return .isTrue
    }

    static func or(_ lhs: SQLTruth, _ rhs: SQLTruth) -> SQLTruth {
        if lhs == .isTrue || rhs == .isTrue { return .isTrue }
        if lhs == .unknown || rhs == .unknown { return .unknown }
        return .isFalse
    }
}

// MARK: - Engine

enum QueryEngine {

    // MARK: Predicates

    static func evaluate(_ predicate: Predicate, row: [SQLValue], in relation: Relation) -> SQLTruth {
        switch predicate {
        case .compare(let column, let op, let target):
            guard let value = relation.value(row, column) else { return .unknown }
            // Any comparison against NULL is UNKNOWN, never true or false.
            guard !value.isNull, !target.isNull else { return .unknown }
            return compare(value, op, target) ? .isTrue : .isFalse

        case .isNull(let column):
            guard let value = relation.value(row, column) else { return .unknown }
            return value.isNull ? .isTrue : .isFalse

        case .isNotNull(let column):
            guard let value = relation.value(row, column) else { return .unknown }
            return value.isNull ? .isFalse : .isTrue

        case .and(let left, let right):
            return .and(evaluate(left, row: row, in: relation), evaluate(right, row: row, in: relation))

        case .or(let left, let right):
            return .or(evaluate(left, row: row, in: relation), evaluate(right, row: row, in: relation))
        }
    }

    private static func compare(_ lhs: SQLValue, _ op: ComparisonOperator, _ rhs: SQLValue) -> Bool {
        if let left = lhs.numeric, let right = rhs.numeric {
            switch op {
            case .equal: return left == right
            case .notEqual: return left != right
            case .lessThan: return left < right
            case .greaterThan: return left > right
            case .lessOrEqual: return left <= right
            case .greaterOrEqual: return left >= right
            }
        }
        guard case .text(let left) = lhs, case .text(let right) = rhs else { return false }
        switch op {
        case .equal: return left == right
        case .notEqual: return left != right
        case .lessThan: return left < right
        case .greaterThan: return left > right
        case .lessOrEqual: return left <= right
        case .greaterOrEqual: return left >= right
        }
    }

    // MARK: Aggregates

    static func aggregate(_ projection: Projection, rows: [[SQLValue]], in relation: Relation) -> SQLValue {
        switch projection.kind {
        case .countStar:
            return .int(rows.count)

        case .countDistinct(let column):
            // DISTINCT and NULL-skipping together: three counts on one column
            // can legitimately return three different numbers.
            let values = rows.compactMap { relation.value($0, column) }.filter { !$0.isNull }
            return .int(Set(values).count)

        case .column(let name):
            // A bare column under grouping takes the first row's value; the
            // curriculum only ever does this for the grouping key itself.
            guard let first = rows.first, let value = relation.value(first, name) else { return .null }
            return value

        case .aggregate(let function, let column):
            let values = rows.compactMap { relation.value($0, column) }.filter { !$0.isNull }

            switch function {
            case .count:
                // COUNT(column) skips NULLs — the difference from COUNT(*).
                return .int(values.count)
            case .sum:
                let numbers = values.compactMap(\.numeric)
                return numbers.isEmpty ? .null : .real(numbers.reduce(0, +))
            case .avg:
                let numbers = values.compactMap(\.numeric)
                return numbers.isEmpty ? .null : .real(numbers.reduce(0, +) / Double(numbers.count))
            case .min:
                return values.min(by: SQLValue.orderedBefore) ?? .null
            case .max:
                return values.max(by: SQLValue.orderedBefore) ?? .null
            }
        }
    }

    // MARK: Execution

    /// Runs the plan and returns one frame per stage that actually applies.
    static func frames(for scenario: QueryScenario) -> [QueryFrame] {
        let plan = scenario.plan
        var frames: [QueryFrame] = []

        func append(_ stage: QueryStage, clause: String, relation: Relation, from inputCount: Int, narration: String) {
            frames.append(
                QueryFrame(
                    index: frames.count,
                    stage: stage,
                    clause: clause,
                    relation: relation,
                    inputRowCount: inputCount,
                    narration: narration
                )
            )
        }

        // FROM
        guard let base = scenario.table(named: plan.from) else { return [] }
        var current = base.relation
        append(
            .from,
            clause: "FROM \(plan.from)",
            relation: current,
            from: current.rowCount,
            narration: "\(plan.from) has \(current.rowCount) row(s). Columns are qualified as table.column so a join can't make them ambiguous."
        )

        // JOIN
        if let join = plan.join, let right = scenario.table(named: join.table) {
            let before = current.rowCount
            current = apply(join, left: current, right: right)
            append(
                .join,
                clause: join.hasCondition
                    ? "\(join.kind.rawValue) \(join.table) ON \(join.leftColumn) = \(join.rightColumn)"
                    : "\(join.kind.rawValue) \(join.table)",
                relation: current,
                from: before,
                narration: joinNarration(join, before: before, after: current.rowCount)
            )
        }

        // WHERE
        if let filter = plan.filter {
            let before = current.rowCount
            let kept = current.rows.filter { evaluate(filter, row: $0, in: current) == .isTrue }
            let unknowns = current.rows.filter { evaluate(filter, row: $0, in: current) == .unknown }.count
            current = Relation(columns: current.columns, rows: kept)
            append(
                .filter,
                clause: "WHERE \(filter.sqlText)",
                relation: current,
                from: before,
                narration: whereNarration(before: before, after: kept.count, unknowns: unknowns)
            )
        }

        // GROUP BY — bucket the rows, then aggregate them in SELECT.
        var groups: [(key: [SQLValue], rows: [[SQLValue]])] = []
        if plan.groupBy.isEmpty {
            groups = [(key: [], rows: current.rows)]
        } else {
            groups = bucket(current, by: plan.groupBy)
            let before = current.rowCount
            let ordered = groups.flatMap(\.rows)
            current = Relation(columns: current.columns, rows: ordered)
            append(
                .group,
                clause: "GROUP BY " + plan.groupBy.joined(separator: ", "),
                relation: current,
                from: before,
                narration: "\(before) row(s) fall into \(groups.count) group(s) by \(plan.groupBy.joined(separator: ", ")). Rows are shown bucketed; the collapse happens when the aggregates are computed."
            )
        }

        // Aggregate each group into one output row.
        let outputColumns = plan.select.map(\.outputName)
        var projected = groups.map { group in
            plan.select.map { aggregate($0, rows: group.rows, in: current) }
        }

        // A non-grouped query with no aggregates projects row by row instead.
        if plan.groupBy.isEmpty && !plan.hasAggregates {
            projected = current.rows.map { row in
                plan.select.map { projection in
                    if case .column(let name) = projection.kind {
                        return current.value(row, name) ?? .null
                    }
                    return aggregate(projection, rows: [row], in: current)
                }
            }
        }

        var result = Relation(columns: outputColumns, rows: projected)

        // HAVING — filters groups, so it runs against the aggregated rows.
        if let having = plan.having {
            let before = result.rowCount
            let kept = result.rows.filter { evaluate(having, row: $0, in: result) == .isTrue }
            result = Relation(columns: result.columns, rows: kept)
            append(
                .having,
                clause: "HAVING \(having.sqlText)",
                relation: result,
                from: before,
                narration: "\(before) group(s) in, \(kept.count) out. HAVING can see the aggregates because they have already been computed — WHERE could not."
            )
        }

        // SELECT
        append(
            .project,
            clause: "SELECT " + plan.select.map(\.sqlText).joined(separator: ", "),
            relation: result,
            from: result.rowCount,
            narration: projectNarration(plan)
        )

        // ORDER BY
        if !plan.orderBy.isEmpty {
            result = Relation(columns: result.columns, rows: sort(result, by: plan.orderBy))
            append(
                .order,
                clause: "ORDER BY " + plan.orderBy.map(\.sqlText).joined(separator: ", "),
                relation: result,
                from: result.rowCount,
                narration: "Sorted by \(plan.orderBy.map(\.sqlText).joined(separator: ", ")). NULLs sort last. Aliases from SELECT are usable here because SELECT has already run."
            )
        }

        // LIMIT
        if let limit = plan.limit {
            let before = result.rowCount
            result = Relation(columns: result.columns, rows: Array(result.rows.prefix(max(0, limit))))
            append(
                .limit,
                clause: "LIMIT \(limit)",
                relation: result,
                from: before,
                narration: "Kept the first \(result.rowCount) of \(before) row(s). LIMIT without ORDER BY would be non-deterministic in a real database."
            )
        }

        return frames
    }

    /// The final result of the plan.
    static func result(for scenario: QueryScenario) -> Relation {
        frames(for: scenario).last?.relation ?? .empty
    }

    static func rowCount(for scenario: QueryScenario) -> Int {
        result(for: scenario).rowCount
    }

    // MARK: Stage helpers

    private static func apply(_ join: Join, left: Relation, right: SQLTable) -> Relation {
        let columns = left.columns + right.qualifiedColumns
        let nullPadding = [SQLValue](repeating: .null, count: right.columns.count)
        var rows: [[SQLValue]] = []

        for leftRow in left.rows {
            var matched = false

            for rightRow in right.rows {
                let combined = leftRow + rightRow
                let keep = join.kind == .cross || matches(join, row: combined, columns: columns)
                if keep {
                    rows.append(combined)
                    matched = true
                }
            }

            // LEFT JOIN keeps unmatched left rows, padded with NULLs — which is
            // exactly where the NULL-handling traps come from.
            if join.kind == .left && !matched {
                rows.append(leftRow + nullPadding)
            }
        }
        return Relation(columns: columns, rows: rows)
    }

    private static func matches(_ join: Join, row: [SQLValue], columns: [String]) -> Bool {
        let relation = Relation(columns: columns, rows: [row])
        guard let left = relation.value(row, join.leftColumn),
              let right = relation.value(row, join.rightColumn) else { return false }
        // NULL never equals anything, including another NULL.
        guard !left.isNull, !right.isNull else { return false }
        return left == right
    }

    private static func bucket(_ relation: Relation, by columns: [String]) -> [(key: [SQLValue], rows: [[SQLValue]])] {
        var order: [[SQLValue]] = []
        var buckets: [[SQLValue]: [[SQLValue]]] = [:]

        for row in relation.rows {
            let key = columns.map { relation.value(row, $0) ?? .null }
            if buckets[key] == nil {
                buckets[key] = []
                order.append(key)
            }
            buckets[key]?.append(row)
        }
        return order.map { (key: $0, rows: buckets[$0] ?? []) }
    }

    private static func sort(_ relation: Relation, by terms: [OrderTerm]) -> [[SQLValue]] {
        relation.rows.sorted { left, right in
            for term in terms {
                let a = relation.value(left, term.column) ?? .null
                let b = relation.value(right, term.column) ?? .null
                if a == b { continue }
                let ascending = SQLValue.orderedBefore(a, b)
                return term.descending ? !ascending : ascending
            }
            return false
        }
    }

    // MARK: Narration

    private static func joinNarration(_ join: Join, before: Int, after: Int) -> String {
        switch join.kind {
        case .inner:
            return after < before
                ? "\(before) row(s) in, \(after) out. An INNER JOIN drops left rows with no match — a silent way to lose data."
                : "\(before) row(s) in, \(after) out. Matching rows multiply: one left row with several matches produces several output rows."
        case .left:
            return "\(before) row(s) in, \(after) out. A LEFT JOIN keeps every left row, padding unmatched ones with NULL — which is where the NULL traps start."
        case .cross:
            return "\(before) row(s) in, \(after) out. A CROSS JOIN pairs every row with every row, so the count multiplies."
        }
    }

    private static func whereNarration(before: Int, after: Int, unknowns: Int) -> String {
        var text = "\(before) row(s) in, \(after) out."
        if unknowns > 0 {
            text += " \(unknowns) row(s) were dropped because the comparison involved NULL and evaluated to UNKNOWN, not false — the classic trap."
        }
        return text
    }

    private static func projectNarration(_ plan: QueryPlan) -> String {
        guard plan.hasAggregates else {
            return "Only the requested columns are kept. Note this runs after WHERE, so a name defined here was not available to filter on."
        }
        return "Each group collapses to one row. COUNT(*) counts rows; COUNT(column) skips NULLs — that difference is a favourite interview question."
    }
}
