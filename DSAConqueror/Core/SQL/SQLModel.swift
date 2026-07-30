//
//  SQLModel.swift
//  DSAConqueror
//
//  A small relational model: values with real NULL semantics, tables, and a
//  declarative query plan.
//
//  There is deliberately no SQL text parser. Parsing would be a large build
//  with little teaching value, and the plan is the thing the walkthrough
//  executes stage by stage. SQL text is *rendered from* the plan instead, so
//  the query on screen and the query being run can never disagree.
//

import Foundation

// MARK: - Values

enum SQLValue: Hashable, Sendable {
    case int(Int)
    case real(Double)
    case text(String)
    case null

    var isNull: Bool { self == .null }

    var display: String {
        switch self {
        case .int(let value): String(value)
        case .real(let value): Self.formatted(value)
        case .text(let value): value
        case .null: "NULL"
        }
    }

    /// SQL literal form, for rendering the query text.
    var literal: String {
        switch self {
        case .int(let value): String(value)
        case .real(let value): Self.formatted(value)
        case .text(let value): "'\(value)'"
        case .null: "NULL"
        }
    }

    var numeric: Double? {
        switch self {
        case .int(let value): Double(value)
        case .real(let value): value
        case .text, .null: nil
        }
    }

    /// Whole values print without a decimal point so AVG results stay readable.
    private static func formatted(_ value: Double) -> String {
        guard value.isFinite else { return "NULL" }
        if value == value.rounded() && abs(value) < 1e15 {
            return String(Int(value))
        }
        return String(format: "%.2f", value)
    }

    /// Ordering used by ORDER BY, MIN and MAX. NULL sorts last, matching the
    /// common default.
    static func orderedBefore(_ lhs: SQLValue, _ rhs: SQLValue) -> Bool {
        switch (lhs, rhs) {
        case (.null, _): return false
        case (_, .null): return true
        default: break
        }
        if let left = lhs.numeric, let right = rhs.numeric { return left < right }
        if case .text(let left) = lhs, case .text(let right) = rhs { return left < right }
        // Numbers sort before text when the types are mixed.
        return lhs.numeric != nil
    }
}

// MARK: - Relations

/// A named table of literal rows.
struct SQLTable: Hashable, Sendable, Identifiable {
    let name: String
    let columns: [String]
    let rows: [[SQLValue]]

    var id: String { name }

    /// Columns qualified as `table.column`, which is how the engine refers to
    /// everything once a join is involved.
    var qualifiedColumns: [String] { columns.map { "\(name).\($0)" } }

    var relation: Relation {
        Relation(columns: qualifiedColumns, rows: rows)
    }
}

/// An intermediate or final result set.
struct Relation: Hashable, Sendable {
    let columns: [String]
    let rows: [[SQLValue]]

    var rowCount: Int { rows.count }

    func index(of column: String) -> Int? {
        if let exact = columns.firstIndex(of: column) { return exact }
        // Allow an unqualified name when it is unambiguous.
        let matches = columns.indices.filter { columns[$0].hasSuffix(".\(column)") }
        return matches.count == 1 ? matches[0] : nil
    }

    func value(_ row: [SQLValue], _ column: String) -> SQLValue? {
        guard let position = index(of: column), row.indices.contains(position) else { return nil }
        return row[position]
    }

    static let empty = Relation(columns: [], rows: [])
}

// MARK: - Predicates

enum ComparisonOperator: String, Hashable, Sendable {
    case equal = "="
    case notEqual = "<>"
    case lessThan = "<"
    case greaterThan = ">"
    case lessOrEqual = "<="
    case greaterOrEqual = ">="
}

indirect enum Predicate: Hashable, Sendable {
    case compare(String, ComparisonOperator, SQLValue)
    case isNull(String)
    case isNotNull(String)
    case and(Predicate, Predicate)
    case or(Predicate, Predicate)

    var sqlText: String {
        switch self {
        case .compare(let column, let op, let value):
            "\(column) \(op.rawValue) \(value.literal)"
        case .isNull(let column):
            "\(column) IS NULL"
        case .isNotNull(let column):
            "\(column) IS NOT NULL"
        case .and(let left, let right):
            "\(left.sqlText) AND \(right.sqlText)"
        case .or(let left, let right):
            "(\(left.sqlText) OR \(right.sqlText))"
        }
    }
}

// MARK: - Projections

enum AggregateFunction: String, Hashable, Sendable, CaseIterable {
    case count = "COUNT"
    case sum = "SUM"
    case avg = "AVG"
    case min = "MIN"
    case max = "MAX"

    /// Whether the function skips NULL inputs. All of them do — the difference
    /// people trip on is COUNT(*) versus COUNT(column).
    var skipsNulls: Bool { true }
}

struct Projection: Hashable, Sendable {
    enum Kind: Hashable, Sendable {
        case column(String)
        case aggregate(AggregateFunction, String)
        /// COUNT(*) — counts rows, including those that are entirely NULL.
        case countStar
        /// COUNT(DISTINCT column) — the workhorse of abuse clustering, where
        /// "how many distinct accounts share this device" is the whole question.
        case countDistinct(String)
    }

    let kind: Kind
    let alias: String?

    init(_ kind: Kind, as alias: String? = nil) {
        self.kind = kind
        self.alias = alias
    }

    static func column(_ name: String, as alias: String? = nil) -> Projection {
        Projection(.column(name), as: alias)
    }

    static func aggregate(_ function: AggregateFunction, _ column: String, as alias: String) -> Projection {
        Projection(.aggregate(function, column), as: alias)
    }

    static func countStar(as alias: String) -> Projection {
        Projection(.countStar, as: alias)
    }

    static func countDistinct(_ column: String, as alias: String) -> Projection {
        Projection(.countDistinct(column), as: alias)
    }

    var isAggregate: Bool {
        switch kind {
        case .column: false
        case .aggregate, .countStar, .countDistinct: true
        }
    }

    var expressionText: String {
        switch kind {
        case .column(let name): name
        case .aggregate(let function, let column): "\(function.rawValue)(\(column))"
        case .countStar: "COUNT(*)"
        case .countDistinct(let column): "COUNT(DISTINCT \(column))"
        }
    }

    /// The name this projection produces in the output relation.
    var outputName: String { alias ?? expressionText }

    var sqlText: String {
        alias.map { "\(expressionText) AS \($0)" } ?? expressionText
    }
}

// MARK: - Joins

enum JoinKind: String, Hashable, Sendable {
    case inner = "INNER JOIN"
    case left = "LEFT JOIN"
    case cross = "CROSS JOIN"
}

struct Join: Hashable, Sendable {
    let kind: JoinKind
    let table: String
    let leftColumn: String
    let rightColumn: String

    /// CROSS JOIN takes no ON clause.
    var hasCondition: Bool { kind != .cross }
}

// MARK: - Ordering

struct OrderTerm: Hashable, Sendable {
    let column: String
    let descending: Bool

    init(_ column: String, descending: Bool = false) {
        self.column = column
        self.descending = descending
    }

    var sqlText: String { descending ? "\(column) DESC" : column }
}

// MARK: - Query plan

struct QueryPlan: Hashable, Sendable {
    let from: String
    var join: Join?
    var filter: Predicate?
    var groupBy: [String]
    var having: Predicate?
    var select: [Projection]
    var orderBy: [OrderTerm]
    var limit: Int?

    init(
        from: String,
        join: Join? = nil,
        filter: Predicate? = nil,
        groupBy: [String] = [],
        having: Predicate? = nil,
        select: [Projection],
        orderBy: [OrderTerm] = [],
        limit: Int? = nil
    ) {
        self.from = from
        self.join = join
        self.filter = filter
        self.groupBy = groupBy
        self.having = having
        self.select = select
        self.orderBy = orderBy
        self.limit = limit
    }

    var hasAggregates: Bool { select.contains { $0.isAggregate } }

    /// The query as written — which is a different order from how it runs.
    var sqlText: String {
        var lines: [String] = []
        lines.append("SELECT " + select.map(\.sqlText).joined(separator: ", "))
        lines.append("FROM \(from)")

        if let join {
            if join.hasCondition {
                lines.append("\(join.kind.rawValue) \(join.table)")
                lines.append("  ON \(join.leftColumn) = \(join.rightColumn)")
            } else {
                lines.append("\(join.kind.rawValue) \(join.table)")
            }
        }
        if let filter { lines.append("WHERE \(filter.sqlText)") }
        if !groupBy.isEmpty { lines.append("GROUP BY " + groupBy.joined(separator: ", ")) }
        if let having { lines.append("HAVING \(having.sqlText)") }
        if !orderBy.isEmpty { lines.append("ORDER BY " + orderBy.map(\.sqlText).joined(separator: ", ")) }
        if let limit { lines.append("LIMIT \(limit)") }

        return lines.joined(separator: "\n")
    }
}

// MARK: - Scenario

/// A query plus the tables it runs against.
struct QueryScenario: Hashable, Sendable {
    let intro: String
    let question: String
    let tables: [SQLTable]
    let plan: QueryPlan

    func table(named name: String) -> SQLTable? {
        tables.first { $0.name == name }
    }
}
