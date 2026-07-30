//
//  SQLCurriculum.swift
//  DSAConqueror
//
//  SQL as it is actually assessed for Trust & Safety, fraud and account-security
//  roles: every topic runs against authentication and account-change telemetry,
//  and every lesson ends where a panel ends — what decision does this query
//  license, and how do you know it is right?
//
//  The dataset is deliberately hostile in the ways real telemetry is: a failed
//  login, an unknown-geo session, a device shared by three accounts that turns
//  out to be an agency, and one account whose credential change follows a
//  new-device login.
//

import Foundation

enum SQLCurriculum {

    static let topics: [Topic] = [
        fundamentals,
        cardinality,
        joins,
        nullBehavior,
        executionOrder,
        aggregation,
        ctes,
        windows,
        dmlAndTransactions,
        validation
    ]

    // MARK: - Investigation dataset

    /// One row per authentication attempt.
    static let authEvents = SQLTable(
        name: "auth_events",
        columns: ["id", "account_id", "device_id", "country", "success", "event_min"],
        rows: [
            [.int(1), .int(101), .text("D_KNOWN"), .text("US"), .int(1), .int(10)],
            [.int(2), .int(101), .text("D_KNOWN"), .text("US"), .int(1), .int(60)],
            [.int(3), .int(101), .text("D_NEW"), .text("NG"), .int(1), .int(300)],
            [.int(4), .int(102), .text("D_A"), .text("US"), .int(1), .int(20)],
            [.int(5), .int(102), .text("D_A"), .text("US"), .int(0), .int(25)],
            [.int(6), .int(103), .text("D_A"), .null, .int(1), .int(400)],
            [.int(7), .int(104), .text("D_AGENCY"), .text("US"), .int(1), .int(100)],
            [.int(8), .int(105), .text("D_AGENCY"), .text("US"), .int(1), .int(105)],
            [.int(9), .int(106), .text("D_AGENCY"), .text("US"), .int(1), .int(110)],
            [.int(10), .int(101), .text("D_NEW"), .text("NG"), .int(1), .int(310)],
            [.int(11), .int(104), .text("D_AGENCY"), .text("US"), .int(1), .int(130)]
        ]
    )

    /// One row per security-relevant account change.
    static let accountChanges = SQLTable(
        name: "account_changes",
        columns: ["id", "account_id", "change_type", "change_min"],
        rows: [
            [.int(1), .int(101), .text("email"), .int(320)],
            [.int(2), .int(104), .text("budget"), .int(120)],
            [.int(3), .int(102), .text("password"), .int(30)]
        ]
    )

    private static let tables = [authEvents, accountChanges]

    // MARK: - Fundamentals

    private static let fundamentals = Topic(
        id: "sql-fundamentals",
        track: .sql,
        title: "Grain & Relational Basics",
        summary: "What one row means, and why the panel asks first.",
        difficulty: .foundation,
        lessons: [
            Lesson(id: "sql-fundamentals-concept", title: "State the grain before you type", kind: .concept([
                .paragraph("The most common failure in a SQL panel is not syntax. It is a syntactically perfect query that answers a different question from the one asked. The defence is to state the grain out loud first: what does one row of my output represent?"),
                .heading("Entity tables and event tables"),
                .bullets([
                    "Entity table — one row per thing that persists: accounts, devices, advertisers. The primary key identifies the thing",
                    "Event table — one row per thing that happened: logins, changes, charges. The key identifies the occurrence, not the actor",
                    "Investigations almost always join event tables to entity tables, and the mistakes almost always come from treating an event table as if it were an entity table"
                ]),
                .paragraph("\"How many accounts logged in from a new device?\" is an account-grain question. \"How many new-device logins were there?\" is an event-grain question. They have different answers and different implications, and an interviewer will happily let you answer the wrong one."),
                .heading("What to clarify before writing a line"),
                .bullets([
                    "The decision this supports — one account, a cohort, or the whole population?",
                    "Table grain and primary keys",
                    "Event time versus ingestion time — which column means \"when it happened\"?",
                    "The authorization source — what in the data makes an action unauthorized?",
                    "Retention window — is \"first seen\" real, or the edge of storage?",
                    "Duplicates, late-arriving events, NULL actor or device values"
                ]),
                .callout(icon: "lightbulb", text: "Say this in the panel before writing: \"Before I write anything — one row of my result should be one account, my window is the 24 hours before the report, and I'm treating a device as unknown if it doesn't appear in that account's prior 30 days. Is that the right framing?\" It converts a coding test into a design conversation you control."),
                .heading("Ground truth"),
                .paragraph("Every investigative query is measured against something. Confirmed compromise, a victim report, a manual review label — name what counts as truth for this query, and say how complete it is. A detection evaluated against labels that only exist for reported cases will always look better than it is, because unreported compromises are invisible to the denominator.")
            ])),
            Lesson(id: "sql-fundamentals-quiz", title: "Panel check", kind: .quiz([
                QuizItem(
                    id: "sql-fun-q1",
                    prompt: "A panelist asks: \"How many accounts were affected?\" Your query returns one row per login event. What is wrong?",
                    options: [
                        "Grain mismatch — an account with 40 logins is counted 40 times",
                        "Nothing, the counts are equivalent",
                        "The query needs an index",
                        "You should add ORDER BY"
                    ],
                    answerIndex: 0,
                    explanation: "Event grain answers \"how many events\". The account-grain answer needs COUNT(DISTINCT account_id) or a pre-aggregation — and the difference between those two numbers can be enormous."
                ),
                QuizItem(
                    id: "sql-fun-q2",
                    prompt: "Why ask about event time versus ingestion time before writing an investigation query?",
                    options: [
                        "Late-arriving events make a recent window look artificially quiet",
                        "Ingestion time is always more accurate",
                        "They are stored in the same column",
                        "It only matters for billing"
                    ],
                    answerIndex: 0,
                    explanation: "Query by event time over a window that is still filling and you will see a dip that looks like abuse declining. Ordering by both makes a timeline reproducible."
                ),
                QuizItem(
                    id: "sql-fun-q3",
                    prompt: "Your detection is evaluated against confirmed-compromise labels that only exist where a victim filed a report. What is the risk?",
                    options: [
                        "Unreported compromises are invisible, so recall looks better than it is",
                        "Precision will be understated",
                        "The labels are unusable",
                        "There is no risk"
                    ],
                    answerIndex: 0,
                    explanation: "The denominator is incomplete. Silent compromise — the kind where the attacker changed the contact email first — is exactly the population least likely to be reported."
                ),
                QuizItem(
                    id: "sql-fun-q4",
                    prompt: "You are told an account's first login is 40 days ago, and retention is 30 days. What can you conclude?",
                    options: [
                        "Nothing — you are seeing the edge of retention, not the first login",
                        "The account is 40 days old",
                        "The data is corrupted",
                        "The account was dormant before that"
                    ],
                    answerIndex: 0,
                    explanation: "\"Earliest observed\" and \"first ever\" are different claims. Stating that boundary is exactly the evidentiary discipline these panels are testing."
                )
            ]))
        ]
    )

    // MARK: - Cardinality

    private static let cardinality = Topic(
        id: "sql-cardinality",
        track: .sql,
        title: "Cardinality & Fan-Out",
        summary: "\"Your join quadrupled the rows.\" The classic panel trap.",
        difficulty: .foundation,
        lessons: [
            Lesson(id: "sql-cardinality-concept", title: "When a join inflates your evidence", kind: .concept([
                .paragraph("Joining two one-to-many event tables multiplies rows. Five thousand authentication events joined to account changes and ad actions can become eighty thousand rows — and every count, sum and severity figure downstream is now inflated, usually in the direction that makes your case look stronger than it is."),
                .heading("Say the cardinality out loud"),
                .bullets([
                    "One-to-one — safe to join directly",
                    "Many-to-one — safe; each event picks up its entity's attributes",
                    "One-to-many — the left row repeats per match; counts inflate",
                    "Many-to-many — the product of both sides; this is where 5,000 becomes 80,000"
                ]),
                .callout(icon: "exclamationmark.triangle", text: "The wrong answer to a fan-out is to add DISTINCT and move on. DISTINCT hides the multiplication while leaving every aggregate wrong — and in an investigation the inflated number is the one that ends up in the brief."),
                .heading("The recovery, in order"),
                .bullets([
                    "Restate the target grain — one auth candidate, one account, or one event pair?",
                    "Profile matches per key to find which join multiplies",
                    "Pre-aggregate the many side, or replace the join with EXISTS",
                    "Compare distinct event IDs and row counts before and after",
                    "Sample the highest-multiplicity keys and look at the raw rows",
                    "State whether the incorrect join would have inflated evidence or impact"
                ]),
                .code("""
                -- Fan-out: each auth event repeats per matching change
                SELECT a.account_id, COUNT(*) AS events
                FROM auth_events a
                JOIN account_changes c ON c.account_id = a.account_id
                GROUP BY a.account_id;

                -- Existence question, asked as an existence question
                SELECT a.account_id, COUNT(*) AS events
                FROM auth_events a
                WHERE EXISTS (
                    SELECT 1 FROM account_changes c
                    WHERE c.account_id = a.account_id
                      AND c.change_type IN ('email', 'password')
                )
                GROUP BY a.account_id;
                """),
                .paragraph("The second form asks what you actually wanted to know — did a risky change occur — without letting the number of changes multiply the number of logins.")
            ])),
            Lesson(
                id: "sql-cardinality-walk",
                title: "Watch the fan-out happen",
                kind: .query(QueryScenario(
                    intro: "Eleven authentication events joined to three account changes. Watch the row count move — it drops accounts with no change, then multiplies the ones that have one. Both effects at once is what makes fan-out hard to spot.",
                    question: "Which authentication events belong to accounts that also had a security change?",
                    tables: tables,
                    plan: QueryPlan(
                        from: "auth_events",
                        join: Join(
                            kind: .inner,
                            table: "account_changes",
                            leftColumn: "auth_events.account_id",
                            rightColumn: "account_changes.account_id"
                        ),
                        select: [
                            .column("auth_events.account_id", as: "account"),
                            .column("auth_events.device_id", as: "device"),
                            .column("account_changes.change_type", as: "change")
                        ],
                        orderBy: [OrderTerm("account")]
                    )
                ))
            ),
            Lesson(id: "sql-cardinality-quiz", title: "Panel check", kind: .quiz([
                QuizItem(
                    id: "sql-card-q1",
                    prompt: "A panelist says your join turned 5,000 events into 80,000 rows. Best opening response?",
                    options: [
                        "Restate the target grain, then find which joins are one-to-many",
                        "Add DISTINCT and re-run",
                        "Add a LIMIT to keep it manageable",
                        "Switch INNER to LEFT"
                    ],
                    answerIndex: 0,
                    explanation: "They are testing whether you diagnose or paper over. Naming the grain and profiling matches per key is the answer; DISTINCT is the trap they are hoping you take."
                ),
                QuizItem(
                    id: "sql-card-q2",
                    prompt: "Which validation catches a fan-out immediately?",
                    options: [
                        "Compare COUNT(*) and COUNT(DISTINCT event_id) before and after the join",
                        "Check the query plan",
                        "Look at the first ten rows",
                        "Verify the index exists"
                    ],
                    answerIndex: 0,
                    explanation: "If distinct event IDs stay constant while row count jumps, you have duplication rather than new information. It is a two-second check that saves a wrong brief."
                ),
                QuizItem(
                    id: "sql-card-q3",
                    prompt: "In an investigation, why is fan-out worse than a merely wrong number?",
                    options: [
                        "It inflates evidence and impact, usually in the direction that supports your hypothesis",
                        "It slows the query",
                        "It breaks the join key",
                        "It only affects display"
                    ],
                    answerIndex: 0,
                    explanation: "An inflated affected-account or event count makes a case look more severe than it is, and that number ends up in a brief that drives enforcement."
                ),
                QuizItem(
                    id: "sql-card-q4",
                    prompt: "When is EXISTS preferable to a join here?",
                    options: [
                        "When you only need to know whether a related row exists, not its contents",
                        "When the tables are large",
                        "When the join key is NULL",
                        "Never — joins are always better"
                    ],
                    answerIndex: 0,
                    explanation: "EXISTS answers a yes/no question without importing rows, so it cannot multiply the left side. It is the direct fix for the fan-out."
                )
            ]))
        ]
    )

    // MARK: - Joins

    private static let joins = Topic(
        id: "sql-joins",
        track: .sql,
        title: "Joins for Investigations",
        summary: "Inner, left, and the anti-join you will need most.",
        difficulty: .foundation,
        lessons: [
            Lesson(id: "sql-joins-concept", title: "Which rows survive, and why it matters", kind: .concept([
                .paragraph("The join type decides which rows disappear, and in an investigation a silently disappearing row is a missed compromise. The population you most need is often the one with no matching record."),
                .bullets([
                    "INNER JOIN — only matched pairs. Accounts with no change record vanish entirely",
                    "LEFT JOIN — every left row survives, unmatched ones padded with NULL",
                    "Anti-join — LEFT JOIN plus `WHERE right.key IS NULL`, or NOT EXISTS. This is how you find absence",
                    "CROSS JOIN — every pairing; occasionally useful for building a date or bucket grid"
                ]),
                .heading("The anti-join is the investigative workhorse"),
                .paragraph("Most interesting investigative questions are questions about absence. Logins from a device never seen before. Accounts with no successful MFA challenge. Sessions with no corresponding user report. All of those are anti-joins."),
                .code("""
                -- Logins from a device this account has never used before
                SELECT a.account_id, a.device_id, a.event_min
                FROM auth_events a
                WHERE a.success = 1
                  AND NOT EXISTS (
                      SELECT 1 FROM known_devices k
                      WHERE k.account_id = a.account_id
                        AND k.device_id  = a.device_id
                  );
                """),
                .callout(icon: "exclamationmark.triangle", text: "Do not write this with NOT IN. If the subquery returns a single NULL device_id, `NOT IN` is UNKNOWN for every row and the query returns nothing — an empty result that looks exactly like \"no suspicious logins\"."),
                .heading("The LEFT JOIN that quietly becomes an INNER JOIN"),
                .code("""
                -- Broken: WHERE runs after the join and drops the padded rows
                SELECT a.account_id, c.change_type
                FROM auth_events a
                LEFT JOIN account_changes c ON c.account_id = a.account_id
                WHERE c.change_type <> 'budget';

                -- Fixed: the condition belongs in the join
                SELECT a.account_id, c.change_type
                FROM auth_events a
                LEFT JOIN account_changes c
                  ON c.account_id = a.account_id
                 AND c.change_type <> 'budget';
                """),
                .paragraph("Unmatched rows carry NULL in the right-hand columns, and NULL fails every comparison — so filtering the right table in WHERE undoes the outer join. This is one of the most reliable panel questions in the entire discipline.")
            ])),
            Lesson(id: "sql-joins-quiz", title: "Panel check", kind: .quiz([
                QuizItem(
                    id: "sql-join-q1",
                    prompt: "Your LEFT JOIN is behaving like an INNER JOIN. Most likely cause?",
                    options: [
                        "A WHERE condition on the right table discards the NULL-padded rows",
                        "The join key has duplicates",
                        "The tables are in the wrong order",
                        "You need an index"
                    ],
                    answerIndex: 0,
                    explanation: "WHERE runs after the join. Move the condition into ON when the point of the outer join is to keep unmatched rows."
                ),
                QuizItem(
                    id: "sql-join-q2",
                    prompt: "How do you find accounts with NO successful login in the window?",
                    options: [
                        "Anti-join — LEFT JOIN with IS NULL, or NOT EXISTS",
                        "INNER JOIN with a count of zero",
                        "GROUP BY with HAVING COUNT(*) = 0",
                        "It cannot be expressed in SQL"
                    ],
                    answerIndex: 0,
                    explanation: "HAVING COUNT(*) = 0 never fires, because a group only exists if it has rows. Absence has to come from an anti-join."
                ),
                QuizItem(
                    id: "sql-join-q3",
                    prompt: "Why prefer NOT EXISTS over NOT IN for a new-device check?",
                    options: [
                        "A single NULL in the NOT IN subquery makes the whole result empty",
                        "NOT IN is not valid SQL",
                        "NOT EXISTS is always faster",
                        "NOT IN cannot use subqueries"
                    ],
                    answerIndex: 0,
                    explanation: "`x NOT IN (1, NULL)` is UNKNOWN for every x. The query returns zero rows and reads as a clean result — the worst possible failure mode in an investigation."
                ),
                QuizItem(
                    id: "sql-join-q4",
                    prompt: "A device is shared by three accounts. Investigating, what is the first thing to establish?",
                    options: [
                        "Whether shared devices are rare in this population — it may be an agency or family",
                        "Which account is the attacker",
                        "Whether to block the device",
                        "The device manufacturer"
                    ],
                    answerIndex: 0,
                    explanation: "Agencies legitimately manage many accounts from shared infrastructure. Base rate first, then decide whether the sharing is meaningful."
                )
            ]))
        ]
    )

    // MARK: - NULL

    private static let nullBehavior = Topic(
        id: "sql-nulls",
        track: .sql,
        title: "NULL Behavior",
        summary: "The row that vanishes is the one you needed.",
        difficulty: .core,
        lessons: [
            Lesson(id: "sql-nulls-concept", title: "Three-valued logic in a live case", kind: .concept([
                .paragraph("NULL means unknown, not zero and not empty. Any comparison against unknown is UNKNOWN — and WHERE keeps only rows that are definitively TRUE. In investigation data, unknown is frequently the interesting value: stripped geo, missing actor, unresolved device."),
                .code("""
                NULL = NULL        -- UNKNOWN
                NULL <> 'US'       -- UNKNOWN, so the row is dropped
                NULL IS NULL       -- TRUE, the only reliable test

                -- Reads as "sessions outside the US". Silently excludes
                -- every session whose country could not be resolved.
                SELECT * FROM auth_events WHERE country <> 'US';
                """),
                .callout(icon: "exclamationmark.triangle", text: "An anonymised or proxied session often has no resolvable country. A geo-anomaly query written with `<> 'US'` drops exactly the evasive traffic it was built to find, and returns a clean, confident, wrong answer."),
                .heading("Write it so the unknowns stay"),
                .code("""
                SELECT *
                FROM auth_events
                WHERE country <> 'US' OR country IS NULL;
                """),
                .heading("Where NULL changes the arithmetic"),
                .bullets([
                    "COUNT(*) counts rows; COUNT(col) skips NULLs — the gap is your missing-data audit",
                    "COUNT(DISTINCT col) skips NULLs too, so a cluster size can understate reality",
                    "SUM and AVG ignore NULLs, so AVG ≠ SUM / COUNT(*)",
                    "GROUP BY puts all NULLs in one bucket, even though NULL ≠ NULL",
                    "A NULL actor_id in an audit log usually means system-initiated — not \"no one\""
                ]),
                .heading("The tools"),
                .code("""
                COALESCE(country, 'UNKNOWN')     -- first non-NULL
                NULLIF(actor_id, 0)              -- NULL when it equals the sentinel
                CASE WHEN actor_id IS NULL THEN 'system' ELSE 'user' END
                """),
                .paragraph("COALESCE into an explicit 'UNKNOWN' bucket is usually better than filtering unknowns away, because it makes the size of your blind spot visible in the output rather than invisible.")
            ])),
            Lesson(
                id: "sql-nulls-walk",
                title: "The vanishing unknown-geo login",
                kind: .query(QueryScenario(
                    intro: "Account 103 logged in with an unresolvable country — exactly the profile of proxied or stripped-geo traffic. Step the filter and watch whether it survives.",
                    question: "Which authentication events came from outside the US?",
                    tables: tables,
                    plan: QueryPlan(
                        from: "auth_events",
                        filter: .compare("auth_events.country", .notEqual, .text("US")),
                        select: [
                            .column("auth_events.account_id", as: "account"),
                            .column("auth_events.country", as: "country"),
                            .column("auth_events.device_id", as: "device")
                        ],
                        orderBy: [OrderTerm("account")]
                    )
                ))
            ),
            Lesson(id: "sql-nulls-quiz", title: "Panel check", kind: .quiz([
                QuizItem(
                    id: "sql-null-q1",
                    prompt: "`WHERE country <> 'US'` on session data. What happens to NULL countries?",
                    options: [
                        "Excluded — the comparison is UNKNOWN, not TRUE",
                        "Included, since NULL is not 'US'",
                        "An error is raised",
                        "NULL is treated as empty string"
                    ],
                    answerIndex: 0,
                    explanation: "And in a geo-anomaly investigation those are often the rows that matter most. Add `OR country IS NULL` when you mean everything that is not confirmed US."
                ),
                QuizItem(
                    id: "sql-null-q2",
                    prompt: "COUNT(*) = 11 and COUNT(device_id) = 9 on the same table. What does that tell you?",
                    options: [
                        "Two rows have a NULL device_id — a collection gap worth investigating",
                        "Two rows are duplicates",
                        "The table has 9 rows",
                        "device_id is indexed"
                    ],
                    answerIndex: 0,
                    explanation: "The difference is exactly the NULL count. Missing device attribution on an auth event is itself a finding — it may indicate a client that failed to report."
                ),
                QuizItem(
                    id: "sql-null-q3",
                    prompt: "Why might COALESCE into an 'UNKNOWN' bucket beat filtering NULLs out?",
                    options: [
                        "It makes the size of your blind spot visible in the result",
                        "It runs faster",
                        "It is required for GROUP BY",
                        "It prevents index scans"
                    ],
                    answerIndex: 0,
                    explanation: "A row labelled UNKNOWN gets counted and discussed. A row filtered away is never mentioned in the brief at all."
                ),
                QuizItem(
                    id: "sql-null-q4",
                    prompt: "An audit log has NULL in actor_id. What does that most often mean?",
                    options: [
                        "A system-initiated action, not an absent actor",
                        "Data corruption",
                        "An anonymous user",
                        "The action failed"
                    ],
                    answerIndex: 0,
                    explanation: "Automated or platform-initiated changes commonly have no user actor. Treating those as 'unknown attacker' manufactures a case out of routine system behaviour."
                )
            ]))
        ]
    )

    // MARK: - Execution order

    private static let executionOrder = Topic(
        id: "sql-execution-order",
        track: .sql,
        title: "Execution Order",
        summary: "SQL does not run in the order you write it.",
        difficulty: .core,
        lessons: [
            Lesson(id: "sql-order-concept", title: "The order that explains every error", kind: .concept([
                .paragraph("One fact resolves a whole class of confusing errors: the clause order you write is not the order the engine runs."),
                .heading("Written"),
                .code("SELECT … FROM … JOIN … WHERE … GROUP BY … HAVING … ORDER BY … LIMIT"),
                .heading("Executed"),
                .code("FROM → JOIN → WHERE → GROUP BY → HAVING → SELECT → ORDER BY → LIMIT"),
                .callout(icon: "lightbulb", text: "SELECT runs second to last. That is why a column alias is invisible to WHERE but usable in ORDER BY, and why an aggregate cannot be filtered in WHERE — nothing has been aggregated yet. HAVING exists solely to fill that gap."),
                .heading("What each error really is"),
                .bullets([
                    "\"Unknown column 'risk_score' in WHERE\" — you aliased it in SELECT, which has not run",
                    "\"Aggregate not allowed in WHERE\" — GROUP BY has not run; you want HAVING",
                    "LEFT JOIN acting like INNER — a WHERE condition on the right table ran after the join",
                    "LIMIT returning different rows each run — no ORDER BY, so no defined order",
                    "A window function rejected in WHERE — windows are computed after WHERE, so wrap in a CTE"
                ]),
                .heading("Why this matters in an investigation"),
                .paragraph("Filtering too early drops evidence you needed; filtering too late inflates the population you reason about. Knowing exactly when your predicate runs is the difference between \"logins from unknown devices, then grouped\" and \"grouped, then filtered\" — which produce different accounts.")
            ])),
            Lesson(
                id: "sql-order-walk",
                title: "Step the whole pipeline",
                kind: .query(QueryScenario(
                    intro: "Every stage does real work here. Watch the row count change at each one — and notice that the query is written SELECT-first but runs FROM-first.",
                    question: "Which accounts with a security change had more than one successful login?",
                    tables: tables,
                    plan: QueryPlan(
                        from: "auth_events",
                        join: Join(
                            kind: .inner,
                            table: "account_changes",
                            leftColumn: "auth_events.account_id",
                            rightColumn: "account_changes.account_id"
                        ),
                        filter: .compare("auth_events.success", .equal, .int(1)),
                        groupBy: ["auth_events.account_id"],
                        having: .compare("logins", .greaterThan, .int(1)),
                        select: [
                            .column("auth_events.account_id", as: "account"),
                            .countStar(as: "logins")
                        ],
                        orderBy: [OrderTerm("logins", descending: true)],
                        limit: 2
                    )
                ))
            ),
            Lesson(id: "sql-order-quiz", title: "Panel check", kind: .quiz([
                QuizItem(
                    id: "sql-ord-q1",
                    prompt: "Which clause runs first?",
                    options: ["FROM", "SELECT", "WHERE", "ORDER BY"],
                    answerIndex: 0,
                    explanation: "FROM and JOIN establish the working set. Everything after that reshapes it."
                ),
                QuizItem(
                    id: "sql-ord-q2",
                    prompt: "Why can ORDER BY use a SELECT alias when WHERE cannot?",
                    options: [
                        "ORDER BY runs after SELECT; WHERE runs before it",
                        "ORDER BY is evaluated by the client",
                        "Aliases are only valid at the end",
                        "It is a database-specific quirk"
                    ],
                    answerIndex: 0,
                    explanation: "The alias does not exist until SELECT creates it. That single ordering fact explains both behaviours."
                ),
                QuizItem(
                    id: "sql-ord-q3",
                    prompt: "You need to filter on ROW_NUMBER(). Where does it go?",
                    options: [
                        "In an outer query or CTE — window functions run after WHERE",
                        "Directly in WHERE",
                        "In HAVING",
                        "In the ON clause"
                    ],
                    answerIndex: 0,
                    explanation: "Same execution-order logic. Compute the window in a CTE, then filter the CTE — which is exactly the shape of a top-N-per-group query."
                ),
                QuizItem(
                    id: "sql-ord-q4",
                    prompt: "In an investigation, why does filter placement matter beyond correctness?",
                    options: [
                        "Filtering too early drops evidence; too late inflates the population you reason about",
                        "It only affects performance",
                        "It changes the column order",
                        "It has no investigative impact"
                    ],
                    answerIndex: 0,
                    explanation: "Where the predicate sits determines which accounts appear in the finding. That is a case-shaping decision, not a stylistic one."
                )
            ]))
        ]
    )

    // MARK: - Aggregation

    private static let aggregation = Topic(
        id: "sql-aggregation",
        track: .sql,
        title: "Aggregation & Clustering",
        summary: "COUNT(DISTINCT …) is how abuse clusters get found.",
        difficulty: .core,
        lessons: [
            Lesson(id: "sql-agg-concept", title: "Grouping as a clustering tool", kind: .concept([
                .paragraph("GROUP BY changes the grain — from one row per event to one row per key. In abuse work that key is usually a shared attribute, and the aggregate is usually a distinct count of the entities sharing it."),
                .code("""
                -- The core clustering query: shared infrastructure
                SELECT device_id,
                       COUNT(DISTINCT account_id) AS accounts_on_device,
                       COUNT(*)                   AS sessions_seen
                FROM auth_events
                WHERE success = 1
                GROUP BY device_id
                HAVING COUNT(DISTINCT account_id) > 1
                ORDER BY accounts_on_device DESC;
                """),
                .callout(icon: "exclamationmark.triangle", text: "This query finds agencies, families, shared office machines and internet cafés just as reliably as it finds fraud rings. It produces candidates, not conclusions — compute the base rate of device sharing before treating a cluster as a finding."),
                .heading("The three counts that disagree"),
                .bullets([
                    "COUNT(*) — rows; the volume of activity",
                    "COUNT(device_id) — non-NULL values; volume minus collection gaps",
                    "COUNT(DISTINCT device_id) — distinct entities; the cluster size"
                ]),
                .paragraph("A panelist asking you to explain the difference between those three is testing whether you understand that your cluster size may be understated by missing data."),
                .heading("WHERE or HAVING"),
                .bullets([
                    "WHERE filters events before grouping — cheaper, and changes which events count",
                    "HAVING filters groups after aggregating — the only place a count is visible",
                    "Filtering `success = 1` in WHERE and `COUNT(*) > 1` in HAVING is the normal shape"
                ]),
                .heading("Every non-aggregated column must be grouped"),
                .paragraph("A group contains many rows, so a column that varies within it has no single correct value. Strict engines reject it; permissive ones silently return an arbitrary row's value, which is worse because it looks like an answer.")
            ])),
            Lesson(
                id: "sql-agg-walk",
                title: "Find the shared-device cluster",
                kind: .query(QueryScenario(
                    intro: "One device serves three accounts and another serves two. Watch the grain change from one row per event to one row per device — and remember one of these clusters is an agency.",
                    question: "Which devices are used by more than one account?",
                    tables: tables,
                    plan: QueryPlan(
                        from: "auth_events",
                        groupBy: ["auth_events.device_id"],
                        having: .compare("accounts_on_device", .greaterThan, .int(1)),
                        select: [
                            .column("auth_events.device_id", as: "device"),
                            .countDistinct("auth_events.account_id", as: "accounts_on_device"),
                            .countStar(as: "events_seen")
                        ],
                        orderBy: [OrderTerm("accounts_on_device", descending: true)]
                    )
                ))
            ),
            Lesson(id: "sql-agg-quiz", title: "Panel check", kind: .quiz([
                QuizItem(
                    id: "sql-aggq-q1",
                    prompt: "Your shared-device query surfaces a device with 40 accounts. What is the first hypothesis?",
                    options: [
                        "Shared legitimate infrastructure — agency, office, or carrier NAT",
                        "A confirmed fraud ring",
                        "A data error",
                        "A compromised device"
                    ],
                    answerIndex: 0,
                    explanation: "At the top of the distribution, legitimate sharing dominates. Rule it out with base rates and behaviour before treating volume as evidence."
                ),
                QuizItem(
                    id: "sql-aggq-q2",
                    prompt: "Why might COUNT(DISTINCT account_id) understate a cluster?",
                    options: [
                        "It skips NULLs, so unattributed events are excluded",
                        "It counts duplicates twice",
                        "It only samples the table",
                        "It always overstates"
                    ],
                    answerIndex: 0,
                    explanation: "Missing attribution shrinks the visible cluster. That gap belongs in the finding, not hidden behind a confident number."
                ),
                QuizItem(
                    id: "sql-aggq-q3",
                    prompt: "Where does `success = 1` belong, and where does `COUNT(*) > 1`?",
                    options: [
                        "success in WHERE, COUNT in HAVING",
                        "Both in WHERE",
                        "Both in HAVING",
                        "success in HAVING, COUNT in WHERE"
                    ],
                    answerIndex: 0,
                    explanation: "Row-level predicates filter before grouping; aggregate predicates can only run after. Putting the row filter in HAVING also does more work than necessary."
                ),
                QuizItem(
                    id: "sql-aggq-q4",
                    prompt: "SELECT device_id, country, COUNT(*) … GROUP BY device_id. What breaks?",
                    options: [
                        "country varies within the group and has no single correct value",
                        "COUNT(*) needs an alias",
                        "GROUP BY must list every selected column's table",
                        "Nothing"
                    ],
                    answerIndex: 0,
                    explanation: "Add it to GROUP BY if you want it to split the groups, or aggregate it — MIN, MAX, or a distinct count — if you want a summary."
                )
            ]))
        ]
    )

    // MARK: - CTEs

    private static let ctes = Topic(
        id: "sql-ctes",
        track: .sql,
        title: "CTEs & Subqueries",
        summary: "Name the baseline, then compare against it.",
        difficulty: .core,
        lessons: [
            Lesson(id: "sql-ctes-concept", title: "The baseline-then-anomaly pattern", kind: .concept([
                .paragraph("Nearly every ATO query has the same shape: define what normal looked like up to a defensible point in time, then find what deviates from it. CTEs are how you write that so a reviewer can follow it."),
                .code("""
                WITH known_devices AS (
                    -- Baseline: devices this account used before the window
                    SELECT DISTINCT account_id, device_id
                    FROM auth_events
                    WHERE success = 1
                      AND event_min < 200            -- last known good boundary
                ),
                suspicious AS (
                    -- Anomaly: successful logins from devices not in the baseline
                    SELECT a.*
                    FROM auth_events a
                    WHERE a.success = 1
                      AND a.event_min >= 200
                      AND NOT EXISTS (
                          SELECT 1 FROM known_devices k
                          WHERE k.account_id = a.account_id
                            AND k.device_id  = a.device_id
                      )
                )
                SELECT s.account_id, s.device_id, s.country, s.event_min
                FROM suspicious s
                ORDER BY s.account_id, s.event_min;
                """),
                .callout(icon: "lightbulb", text: "Talk through this structure before writing SQL in a panel: baseline, boundary, anomaly, corroboration. Naming the last-known-good boundary and why you chose it is the part that signals investigative maturity rather than query fluency."),
                .heading("Correlated versus uncorrelated"),
                .paragraph("An uncorrelated subquery runs once. A correlated one references the outer row, so it runs conceptually per row — and it is the usual reason an investigative query becomes unusably slow on a large window."),
                .heading("EXISTS versus IN"),
                .bullets([
                    "EXISTS stops at the first match and is NULL-safe",
                    "NOT IN against any NULL returns nothing at all",
                    "Prefer NOT EXISTS whenever the subquery column is nullable — in telemetry it usually is"
                ]),
                .heading("Why CTEs beat nesting here"),
                .paragraph("An investigative query is evidence. Someone will review it, and possibly defend it. Three named steps that read top-down are auditable; four levels of nesting are not, regardless of whether the planner treats them identically.")
            ])),
            Lesson(id: "sql-ctes-quiz", title: "Panel check", kind: .quiz([
                QuizItem(
                    id: "sql-cte-q1",
                    prompt: "What defines the 'last known good' boundary in a baseline CTE?",
                    options: [
                        "The latest point you can defend as pre-compromise, stated explicitly",
                        "The start of the retention window",
                        "24 hours before the report",
                        "The account creation date"
                    ],
                    answerIndex: 0,
                    explanation: "It is a judgement call, and the panel wants to hear you make it deliberately — because everything you call an anomaly depends on it."
                ),
                QuizItem(
                    id: "sql-cte-q2",
                    prompt: "Why prefer a CTE over nested subqueries in an investigative query?",
                    options: [
                        "The query is evidence and has to be reviewable by someone else",
                        "CTEs are always faster",
                        "Subqueries cannot use aggregates",
                        "CTEs avoid the need for indexes"
                    ],
                    answerIndex: 0,
                    explanation: "Performance is planner-dependent and usually similar. Auditability is the real argument, and in this domain it is a strong one."
                ),
                QuizItem(
                    id: "sql-cte-q3",
                    prompt: "Your NOT IN device check returns zero rows on a table you know has suspicious logins. First thing to check?",
                    options: [
                        "Whether the subquery returns any NULL device_id",
                        "Whether the index is missing",
                        "Whether the window is wrong",
                        "Whether the table is empty"
                    ],
                    answerIndex: 0,
                    explanation: "One NULL makes NOT IN UNKNOWN for every row. Swap to NOT EXISTS and the results appear."
                ),
                QuizItem(
                    id: "sql-cte-q4",
                    prompt: "What makes a subquery correlated?",
                    options: [
                        "It references a column from the outer query",
                        "It appears in WHERE",
                        "It returns multiple rows",
                        "It uses an aggregate"
                    ],
                    answerIndex: 0,
                    explanation: "That reference forces per-row evaluation, which is what turns a fast query into a slow one over a large investigation window."
                )
            ]))
        ]
    )

    // MARK: - Windows

    private static let windows = Topic(
        id: "sql-windows",
        track: .sql,
        title: "Window Functions",
        summary: "Patient zero, session gaps, and per-account ranking.",
        difficulty: .advanced,
        lessons: [
            Lesson(id: "sql-windows-concept", title: "ROW_NUMBER, LAG, and running counts", kind: .concept([
                .paragraph("Window functions compute across related rows without collapsing them. For investigations that means ranking events within an account, measuring the gap between them, and running totals over a timeline — all while keeping the raw rows you need as evidence."),
                .heading("Patient zero within an account"),
                .code("""
                WITH ranked AS (
                    SELECT account_id, device_id, country, event_min,
                           ROW_NUMBER() OVER (
                               PARTITION BY account_id
                               ORDER BY event_min, ingestion_min     -- both, deliberately
                           ) AS rn
                    FROM auth_events
                    WHERE success = 1
                      AND device_id NOT IN (SELECT device_id FROM known_devices)
                )
                SELECT * FROM ranked WHERE rn = 1;
                """),
                .callout(icon: "lightbulb", text: "Order by event time AND ingestion time. Event time is what happened; ingestion time is when you learned it. Ordering on both makes the sequence reproducible when events arrive late — and a panel will ask why you did it."),
                .heading("Two meanings of patient zero"),
                .bullets([
                    "Within one account — the earliest confirmed unauthorized event",
                    "Across a campaign — the earliest confirmed compromised account in the observed cluster",
                    "Neither equals the attacker's true first action when retention or collection is incomplete"
                ]),
                .paragraph("Saying that distinction out loud, unprompted, is one of the clearest seniority markers available in an ATO panel."),
                .heading("Time between events"),
                .code("""
                -- Gap between consecutive logins, per account
                SELECT account_id, event_min,
                       event_min - LAG(event_min) OVER (
                           PARTITION BY account_id ORDER BY event_min
                       ) AS gap_since_last
                FROM auth_events
                WHERE success = 1;
                """),
                .paragraph("A credential change arriving minutes after a first-ever-device login is a far stronger signal than either event alone. LAG is how you measure that adjacency."),
                .heading("Ranking family"),
                .bullets([
                    "ROW_NUMBER() — always unique: 1, 2, 3, 4",
                    "RANK() — ties share, gap follows: 1, 2, 2, 4",
                    "DENSE_RANK() — ties share, no gap: 1, 2, 2, 3",
                    "Use ROW_NUMBER for \"the one first event\"; ties would otherwise return two patient zeros"
                ]),
                .callout(icon: "exclamationmark.triangle", text: "You cannot filter a window function in WHERE — it is computed after WHERE runs. Wrap it in a CTE and filter there. That is the shape of every top-N-per-account query.")
            ])),
            Lesson(id: "sql-windows-quiz", title: "Panel check", kind: .quiz([
                QuizItem(
                    id: "sql-win-q1",
                    prompt: "Why ORDER BY event time and ingestion time inside ROW_NUMBER?",
                    options: [
                        "Late-arriving events would otherwise reorder the timeline unpredictably",
                        "ROW_NUMBER requires two columns",
                        "It improves performance",
                        "Ingestion time is more precise"
                    ],
                    answerIndex: 0,
                    explanation: "It makes the ordering deterministic and reproducible — which matters when the query output is evidence someone may re-run."
                ),
                QuizItem(
                    id: "sql-win-q2",
                    prompt: "Why ROW_NUMBER rather than RANK for identifying patient zero?",
                    options: [
                        "RANK can return several rows tied at 1",
                        "RANK is slower",
                        "RANK cannot partition",
                        "They behave identically"
                    ],
                    answerIndex: 0,
                    explanation: "Two events at the same timestamp both rank 1. ROW_NUMBER forces a single winner, which you then inspect and confirm."
                ),
                QuizItem(
                    id: "sql-win-q3",
                    prompt: "A panelist asks what patient zero means. Strongest answer?",
                    options: [
                        "It has two meanings — earliest event in an account, earliest account in a campaign — and neither is the attacker's true first action",
                        "The first compromised account",
                        "The first login from a new device",
                        "The account with the most activity"
                    ],
                    answerIndex: 0,
                    explanation: "Naming both meanings and the retention caveat shows you understand the limits of your own telemetry — exactly what the question probes."
                ),
                QuizItem(
                    id: "sql-win-q4",
                    prompt: "A later risky action follows your candidate first login. Does that confirm one attack chain?",
                    options: [
                        "No — verify actor and session continuity, authorization, and benign concurrent activity",
                        "Yes, the sequence is the evidence",
                        "Yes, if within one hour",
                        "Only if the IP matches"
                    ],
                    answerIndex: 0,
                    explanation: "The legitimate owner may have acted at the same time. Adjacency in time is a lead toward a chain, not proof of one."
                )
            ]))
        ]
    )

    // MARK: - DML and transactions

    private static let dmlAndTransactions = Topic(
        id: "sql-dml-transactions",
        track: .sql,
        title: "DML & Transactions",
        summary: "Writing enforcement actions without creating a second incident.",
        difficulty: .advanced,
        lessons: [
            Lesson(id: "sql-dml-concept", title: "Safe writes in an enforcement path", kind: .concept([
                .paragraph("Investigators mostly read. But enforcement, case management and remediation write — and a careless UPDATE against a production table during an incident becomes its own incident."),
                .heading("Always SELECT before you UPDATE"),
                .code("""
                -- 1. See exactly what you are about to change
                SELECT account_id, status
                FROM accounts
                WHERE account_id IN (101, 104);

                -- 2. Only then, inside a transaction
                BEGIN;
                UPDATE accounts
                   SET status = 'restricted',
                       restricted_reason = 'ato-investigation-4417'
                 WHERE account_id IN (101, 104)
                   AND status = 'active';          -- guard against double-apply
                -- verify the affected row count matches the SELECT
                COMMIT;
                """),
                .callout(icon: "exclamationmark.triangle", text: "An UPDATE with no WHERE clause updates every row. This is not a hypothetical — it is one of the most common serious production incidents in the industry. Write the WHERE first, then the SET."),
                .heading("Idempotency"),
                .paragraph("Enforcement pipelines retry. A remediation that runs twice must not double-apply — hence the `AND status = 'active'` guard above, and hence storing a case or action id so a replay is recognisably a replay rather than a second action."),
                .heading("ACID, in the terms a panel wants"),
                .bullets([
                    "Atomicity — all statements commit or none do; a partial enforcement is worse than none",
                    "Consistency — constraints hold before and after",
                    "Isolation — concurrent transactions do not see each other's uncommitted work",
                    "Durability — once committed, it survives a crash"
                ]),
                .heading("Isolation anomalies worth naming"),
                .bullets([
                    "Dirty read — seeing uncommitted data; prevented at READ COMMITTED and above",
                    "Non-repeatable read — the same row changes between two reads in one transaction",
                    "Phantom read — new rows appear matching your predicate; prevented at SERIALIZABLE",
                    "Lost update — two writers read-modify-write and one change vanishes"
                ]),
                .paragraph("Lost update is the one that bites enforcement tooling: two reviewers open the same case, both act, and the second write silently overwrites the first. Optimistic concurrency — check a version column in the WHERE clause — is the usual fix."),
                .heading("Soft delete and evidence"),
                .paragraph("Never hard-delete records under investigation. Mark them, keep them, and preserve the audit trail. A DELETE that removes the evidence of the action you took is indefensible in a review."),
                .callout(icon: "lightbulb", text: "In a panel, say: \"I would run the SELECT first, wrap the write in a transaction, guard with a status predicate for idempotency, verify the affected row count, and keep the action in an audit table.\" That sequence is the answer they are listening for.")
            ])),
            Lesson(id: "sql-dml-quiz", title: "Panel check", kind: .quiz([
                QuizItem(
                    id: "sql-dml-q1",
                    prompt: "Before running an UPDATE that restricts accounts, what do you do first?",
                    options: [
                        "Run the same WHERE as a SELECT and confirm the exact rows",
                        "Take a full table backup",
                        "Disable indexes",
                        "Increase the timeout"
                    ],
                    answerIndex: 0,
                    explanation: "Seeing the affected rows first, then confirming the UPDATE touched the same count, is the cheapest guard against a catastrophic write."
                ),
                QuizItem(
                    id: "sql-dml-q2",
                    prompt: "Two reviewers act on the same case; the second write erases the first. Which anomaly?",
                    options: ["Lost update", "Dirty read", "Phantom read", "Non-repeatable read"],
                    answerIndex: 0,
                    explanation: "Both read the old state, both wrote. Optimistic concurrency with a version check in the WHERE clause makes the second write fail loudly instead of silently winning."
                ),
                QuizItem(
                    id: "sql-dml-q3",
                    prompt: "Why add `AND status = 'active'` to an enforcement UPDATE?",
                    options: [
                        "Idempotency — a retried pipeline must not double-apply the action",
                        "Performance",
                        "To use the index",
                        "It is required syntax"
                    ],
                    answerIndex: 0,
                    explanation: "Enforcement pipelines retry. The guard makes a replay a no-op rather than a second enforcement event on the same account."
                ),
                QuizItem(
                    id: "sql-dml-q4",
                    prompt: "Why avoid hard-deleting records under investigation?",
                    options: [
                        "It destroys evidence and the audit trail of your own actions",
                        "DELETE is slow",
                        "It breaks foreign keys",
                        "It cannot be done in a transaction"
                    ],
                    answerIndex: 0,
                    explanation: "You must be able to reconstruct both the behaviour and the response. Soft-delete with a status flag preserves both."
                )
            ]))
        ]
    )

    // MARK: - Validation

    private static let validation = Topic(
        id: "sql-validation",
        track: .sql,
        title: "Query Validation",
        summary: "\"How do you know this query is right?\"",
        difficulty: .advanced,
        lessons: [
            Lesson(id: "sql-validation-concept", title: "The GRAIN contract and the checks that back it", kind: .concept([
                .paragraph("A panel will ask how you know your result is correct. \"It ran\" is not an answer. The output of an investigative query becomes a number in a brief that drives enforcement, so validation is part of the deliverable."),
                .heading("GRAIN — the answer contract"),
                .bullets([
                    "Grain and ground truth — what one output row means, and what counts as confirmed",
                    "Relationships and range — keys, cardinality, and the time window",
                    "Assumptions and anomalies — duplicates, late events, NULLs, retention edges",
                    "Implement — CTEs, joins, windows",
                    "Narrate validation and the next decision — what you checked, and what the result licenses"
                ]),
                .heading("Checks to run every time"),
                .bullets([
                    "Row count and distinct key count before and after every join",
                    "Reconcile a total against a known-good source or a simpler query",
                    "Inspect the raw winning rows — do not report a rank you have not looked at",
                    "Check the boundaries: does the window include its endpoints? Are they inclusive on both sides?",
                    "NULL audit: COUNT(*) versus COUNT(column) on every column you filtered or joined on",
                    "Re-run on a known case and confirm it appears; re-run on a known-clean account and confirm it does not"
                ]),
                .callout(icon: "lightbulb", text: "The positive-and-negative control is the strongest single validation you can describe: \"I ran it against a confirmed compromise and it fired, and against an account we know was clean and it did not.\" It demonstrates the query measures what you claim."),
                .heading("Sanity-check the magnitude"),
                .paragraph("Before believing a number, estimate what it should be. If 3% of accounts logged in from a new device yesterday and your query returns 40%, the query is wrong — or the definition of 'new' is. Order-of-magnitude reasoning catches errors that no amount of SQL review will."),
                .heading("What the result licenses"),
                .paragraph("Close by naming the decision the output supports, and the decision it does not. \"This gives us a candidate set for review; it does not establish authorization, and I would not enforce automatically on it.\" That sentence is what separates a data pull from an investigative finding.")
            ])),
            Lesson(id: "sql-validation-quiz", title: "Panel check", kind: .quiz([
                QuizItem(
                    id: "sql-val-q1",
                    prompt: "\"How do you know this query is right?\" Strongest answer?",
                    options: [
                        "Positive and negative controls — it fires on a known case, stays silent on a known-clean one",
                        "It ran without errors",
                        "The row count looks reasonable",
                        "A colleague reviewed the SQL"
                    ],
                    answerIndex: 0,
                    explanation: "Controls demonstrate the query measures the thing you claim. Everything else demonstrates it is syntactically valid."
                ),
                QuizItem(
                    id: "sql-val-q2",
                    prompt: "Your query says 40% of accounts logged in from a new device yesterday. What now?",
                    options: [
                        "Distrust it — sanity-check the magnitude and the definition of 'new'",
                        "Report it as a major incident",
                        "Add an index",
                        "Accept it; the data is the data"
                    ],
                    answerIndex: 0,
                    explanation: "That figure is implausible for most platforms. Almost always the baseline window is too short or the device identifier is unstable across sessions."
                ),
                QuizItem(
                    id: "sql-val-q3",
                    prompt: "Which check most directly catches a join fan-out?",
                    options: [
                        "Distinct key count before and after the join",
                        "Reading the query plan",
                        "Checking for NULLs",
                        "Adding ORDER BY"
                    ],
                    answerIndex: 0,
                    explanation: "Row count rising while distinct keys stay flat is duplication, not new information."
                ),
                QuizItem(
                    id: "sql-val-q4",
                    prompt: "How should you close a SQL answer in a panel?",
                    options: [
                        "State the decision the result supports — and the one it does not",
                        "Offer to optimise the query",
                        "Summarise the syntax used",
                        "Ask if they want it in a different dialect"
                    ],
                    answerIndex: 0,
                    explanation: "Candidate set versus confirmed finding is the distinction they are listening for. It shows you know a query produces leads, not verdicts."
                )
            ]))
        ]
    )
}
