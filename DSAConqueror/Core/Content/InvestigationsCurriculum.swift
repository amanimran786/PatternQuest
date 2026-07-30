//
//  InvestigationsCurriculum.swift
//  DSAConqueror
//
//  Trust & Safety / intelligence investigations: the operating loops, the
//  evidence and attribution discipline, the escalate-or-enforce decision, and
//  the SQL and Python that turn a hunch into a defensible finding.
//
//  Case studies are decision-driven because that is how these interviews run —
//  several answers are defensible and you are judged on the trade-off you name,
//  not on matching a reference answer.
//

import Foundation

enum InvestigationsCurriculum {

    static let topics: [Topic] = [
        operatingLoop,
        signalsAndTelemetry,
        evidenceDiscipline,
        severityConfidence,
        escalateOrEnforce,
        quantifyingHarm,
        sqlForInvestigations,
        pythonForInvestigations,
        atoInvestigations,
        coordinatedAbuse,
        classifierQuality,
        aiSpecificAbuse,
        briefing
    ]

    // MARK: - Shared investigation dataset

    /// Session telemetry shaped so the two classic findings are both present:
    /// one device shared across several accounts, and a high-risk session whose
    /// country is NULL rather than simply foreign.
    static let sessions = SQLTable(
        name: "sessions",
        columns: ["id", "account_id", "device_id", "country", "risk_score"],
        rows: [
            [.int(1), .int(101), .text("D1"), .text("US"), .int(10)],
            [.int(2), .int(102), .text("D1"), .text("US"), .int(12)],
            [.int(3), .int(103), .text("D1"), .text("NG"), .int(88)],
            [.int(4), .int(104), .text("D2"), .text("US"), .int(5)],
            [.int(5), .int(105), .text("D3"), .text("US"), .int(7)],
            [.int(6), .int(101), .text("D1"), .text("US"), .int(15)],
            [.int(7), .int(106), .text("D4"), .text("US"), .int(3)],
            [.int(8), .int(107), .text("D2"), .text("US"), .int(4)],
            [.int(9), .int(108), .text("D5"), .null, .int(91)],
            [.int(10), .int(109), .text("D6"), .text("BR"), .int(76)]
        ]
    )

    private static let tables = [sessions]

    // MARK: - Operating loop

    private static let operatingLoop = Topic(
        id: "inv-operating-loop",
        track: .investigations,
        title: "The Investigation Loop",
        summary: "A repeatable structure for ambiguous, multi-surface risk.",
        difficulty: .foundation,
        lessons: [
            Lesson(id: "inv-loop-concept", title: "Eight steps, every time", kind: .concept([
                .paragraph("Ambiguous cases are where analysts either shine or flail. Running the same loop every time is what makes judgement visible and reviewable — and interviewers cannot score judgement they cannot see."),
                .heading("The loop"),
                .bullets([
                    "1 · Signal — what exactly was observed? Separate fact from interpretation",
                    "2 · Scope — which people, accounts, products, systems or assets are affected?",
                    "3 · Corroborate — which internal and open-source evidence tests the hypothesis?",
                    "4 · Assess — intent, capability, opportunity, immediacy, scale, impact, confidence",
                    "5 · Act — the least disruptive action that adequately manages current risk",
                    "6 · Escalate — correct owner, explicit boundaries, preserved evidence",
                    "7 · Brief — decision, confidence, evidence, gap, owner, next update",
                    "8 · Improve — detection, enrichment, routing, SOP or evaluation"
                ]),
                .callout(icon: "lightbulb", text: "Do not wait for perfect information. Make a provisional assessment, state its confidence, take proportionate action, and name the evidence that would materially change the decision."),
                .heading("SCOPE — the same loop for intelligence products"),
                .bullets([
                    "State the requirement — harm hypothesis, affected cohort, decision it supports, time horizon, what would change the assessment",
                    "Collect minimally — smallest necessary sources, plus the collection gaps and legal or policy limits",
                    "Organize the evidence — timeline, entities, relationships, competing hypotheses, source reliability",
                    "Productize the finding — a brief, heuristic, keyword family, model example, or partner-ready indicator",
                    "Evaluate and evolve — yield, precision, time to detect, recurrence, displacement, drift"
                ]),
                .heading("The senior control point"),
                .paragraph("Before operationalizing any pattern, ask: does this indicator identify the harm, or does it merely correlate with a user group, language, country, age, disability or benign subculture? If the causal link is weak, narrow the signal, add corroboration, or keep it as an analyst lead rather than an enforcement rule."),
                .callout(icon: "exclamationmark.triangle", text: "That question is the difference between a detection and a discrimination complaint. Ask it out loud in the interview — it signals seniority faster than any tooling story.")
            ])),
            Lesson(id: "inv-loop-quiz", title: "Check yourself", kind: .quiz([
                QuizItem(
                    id: "inv-loop-q1",
                    prompt: "A signal arrives and leadership wants an answer now, but corroboration is incomplete. What do you do?",
                    options: [
                        "Give a provisional assessment with explicit confidence, take proportionate action, and name what would change it",
                        "Wait until the evidence is complete before saying anything",
                        "Give the most likely answer without qualifying it",
                        "Escalate immediately so someone else decides"
                    ],
                    answerIndex: 0,
                    explanation: "Silence and false certainty are both failures. A provisional call with stated confidence and a named falsifier lets leadership act while keeping the assessment honest."
                ),
                QuizItem(
                    id: "inv-loop-q2",
                    prompt: "Before operationalizing a new indicator, what is the control question?",
                    options: [
                        "Does this identify the harm, or merely correlate with a user group?",
                        "Can it be computed in SQL?",
                        "Will it reduce queue volume?",
                        "Has legal approved it?"
                    ],
                    answerIndex: 0,
                    explanation: "An indicator that tracks a language, country or subculture rather than the behaviour is a fairness problem wearing a detection costume. Narrow it, corroborate it, or keep it as a lead."
                ),
                QuizItem(
                    id: "inv-loop-q3",
                    prompt: "In step 1 of the loop, what distinction matters most?",
                    options: [
                        "Fact versus interpretation",
                        "Internal versus external sources",
                        "High versus low severity",
                        "Automated versus manual detection"
                    ],
                    answerIndex: 0,
                    explanation: "\"Three accounts shared a device\" is a fact. \"Three accounts are coordinated\" is an interpretation. Conflating them at step one contaminates everything downstream."
                ),
                QuizItem(
                    id: "inv-loop-q4",
                    prompt: "What belongs in the final step of the loop?",
                    options: [
                        "Converting the case into a detection, routing rule, or SOP change",
                        "Closing the ticket",
                        "Notifying the user",
                        "Archiving the evidence"
                    ],
                    answerIndex: 0,
                    explanation: "A case that does not change the system will recur. Turning a repeated investigation into a feature is what separates an analyst from a senior one."
                )
            ]))
        ]
    )

    // MARK: - Signals and telemetry

    private static let signalsAndTelemetry = Topic(
        id: "inv-telemetry",
        track: .investigations,
        title: "Telemetry & Signal Clusters",
        summary: "Name dimensions first, then count hits — never \"this looks suspicious\".",
        difficulty: .foundation,
        lessons: [
            Lesson(id: "inv-telemetry-concept", title: "Signal clustering and collection health", kind: .concept([
                .paragraph("The weakest thing an analyst can say is \"this looks suspicious\". The strongest is \"three of five signal dimensions show abuse indicators, and here they are\". Name the dimensions before the signals, and the signals before the conclusion."),
                .heading("Dimensions worth naming"),
                .bullets([
                    "Identity — account age, verification state, creation burst, recycled identifiers",
                    "Infrastructure — device, IP, ASN, payment instrument, email domain",
                    "Behaviour — session rhythm, action sequence, velocity, prompt or query patterns",
                    "Content — targets, keyword families, artefacts, reused templates",
                    "Network — shared targets, referral chains, mutual follows, co-occurrence"
                ]),
                .paragraph("No single dimension is conclusive. A shared IP might be a VPN, a university, or a mobile carrier NAT. The finding is the cluster, not the signal."),
                .heading("Every tool must answer a question"),
                .complexity([
                    ComplexityRow("Coordinated in time?", time: "SQL windows, temporal aggregation", space: "Coordination confidence"),
                    ComplexityRow("Shared attributes?", time: "SQL joins, entity resolution", space: "Cluster or not"),
                    ComplexityRow("Infrastructure reused?", time: "Device / network / payment pivots", space: "Linkage and expansion"),
                    ComplexityRow("Emerging or recurring?", time: "Baselines, cohort comparison", space: "Urgency and coverage")
                ]),
                .heading("Collection health is part of the finding"),
                .callout(icon: "exclamationmark.triangle", text: "An empty result set has two possible meanings: nothing happened, or collection failed. If you cannot tell which, you do not have a finding. Always check source freshness, coverage and partial-failure state before reporting \"no activity\"."),
                .bullets([
                    "Event time versus ingestion time — late-arriving events make recent windows look quiet",
                    "Retention limits — \"first observed\" may just be the edge of your retention window",
                    "Sampling — a 1% sample cannot support a claim about a rare event",
                    "Schema drift — a renamed field silently returns NULL, not an error"
                ])
            ])),
            Lesson(
                id: "inv-telemetry-walk",
                title: "The row that vanishes from your filter",
                kind: .query(QueryScenario(
                    intro: "You want non-US sessions for a geo-anomaly review. One session has a NULL country — unknown geo, risk score 91, exactly the row you most want to see. Watch whether your filter keeps it.",
                    question: "Which sessions originated outside the US?",
                    tables: tables,
                    plan: QueryPlan(
                        from: "sessions",
                        filter: .compare("sessions.country", .notEqual, .text("US")),
                        select: [
                            .column("sessions.account_id", as: "account"),
                            .column("sessions.country", as: "country"),
                            .column("sessions.risk_score", as: "risk")
                        ],
                        orderBy: [OrderTerm("risk", descending: true)]
                    )
                ))
            ),
            Lesson(id: "inv-telemetry-quiz", title: "Check yourself", kind: .quiz([
                QuizItem(
                    id: "inv-tel-q1",
                    prompt: "Your \"non-US sessions\" query silently omits sessions with NULL country. Why does that matter in an investigation?",
                    options: [
                        "Unknown geo is often the most interesting population, and it disappeared without a warning",
                        "It makes the query slower",
                        "NULL countries are always benign",
                        "It doesn't matter — NULL means no data"
                    ],
                    answerIndex: 0,
                    explanation: "Anonymised, proxied or stripped-geo traffic is exactly what an evasive actor produces. A filter that drops it quietly gives you a clean-looking, wrong answer."
                ),
                QuizItem(
                    id: "inv-tel-q2",
                    prompt: "Your query returns zero rows. What must you establish before reporting \"no activity\"?",
                    options: [
                        "Whether collection succeeded — an empty result and a failed pipeline look identical",
                        "Whether the table is indexed",
                        "Whether anyone else ran the query",
                        "Nothing — zero rows is a finding"
                    ],
                    answerIndex: 0,
                    explanation: "Source health, freshness and coverage turn \"zero rows\" into either a finding or a bug. Reporting the former when it is the latter is how blind spots persist."
                ),
                QuizItem(
                    id: "inv-tel-q3",
                    prompt: "Three accounts share one IP address. What is the correct characterisation?",
                    options: [
                        "A lead worth corroborating — shared IPs have many benign explanations",
                        "Confirmed coordination",
                        "Confirmed same person",
                        "Irrelevant — IPs are never useful"
                    ],
                    answerIndex: 0,
                    explanation: "VPNs, carrier NAT, offices and universities all produce shared IPs at scale. It earns a place in a cluster; it does not carry a conclusion alone."
                ),
                QuizItem(
                    id: "inv-tel-q4",
                    prompt: "Why does event time versus ingestion time matter for a detection window?",
                    options: [
                        "Late-arriving events make the most recent window look artificially quiet",
                        "They are always identical",
                        "Ingestion time is more accurate",
                        "Only event time is stored"
                    ],
                    answerIndex: 0,
                    explanation: "Querying by event time over a window that is still filling produces a dip that looks like a decline in abuse. Analysts have declared victory over that artefact more than once."
                )
            ]))
        ]
    )

    // MARK: - Evidence discipline

    private static let evidenceDiscipline = Topic(
        id: "inv-evidence",
        track: .investigations,
        title: "Evidence & Attribution",
        summary: "What you can defend, and what is only a lead.",
        difficulty: .core,
        lessons: [
            Lesson(id: "inv-evidence-concept", title: "Provenance and attribution guardrails", kind: .concept([
                .paragraph("Every material claim needs a chain someone else can audit. If you cannot say where a fact came from, when it was collected, and what transformation produced it, it is not evidence — it is an impression."),
                .heading("For every material claim, record"),
                .bullets([
                    "Original source and collection time",
                    "Whether it is direct evidence, derived analysis, or model output",
                    "Reliability, bias, staleness, and whether it is independently corroborated",
                    "The transformation or query that created the link",
                    "What would falsify the hypothesis"
                ]),
                .heading("Attribution guardrails"),
                .bullets([
                    "A username is a lead, not identity proof",
                    "A shared IP may be a VPN, carrier NAT, or cloud egress",
                    "A similarity score is not coordination",
                    "A model summary is not evidence",
                    "Circular reporting is not corroboration — two sources quoting one source is still one source"
                ]),
                .callout(icon: "lightbulb", text: "The sentence that protects you: \"We have a moderate-confidence identity lead, not confirmed attribution. The current evidence supports further collection but not person-level action.\" Say it exactly when the evidence is exactly that."),
                .heading("Competing hypotheses"),
                .paragraph("Hold more than one explanation until the evidence separates them. In an ATO case the live hypotheses are usually compromise, an authorized internal test, and malicious insider use — and they call for different owners, different actions, and very different customer communications. Collapsing to one too early is the most expensive mistake in the discipline."),
                .callout(icon: "exclamationmark.triangle", text: "Name the alternative that could falsify your conclusion, out loud, before you state the conclusion. It is the single clearest marker of investigative maturity in an interview.")
            ])),
            Lesson(
                id: "inv-evidence-case",
                title: "Work the evidence call",
                kind: .caseStudy(CaseStudy(
                    scenario: "An OSINT sweep surfaces a public username that closely matches an internal account under investigation for coordinated abuse. A junior analyst has drafted a brief naming a real person as the actor.",
                    functionalRequirements: [
                        "Establish what the evidence actually supports",
                        "Decide what may be written down and shared",
                        "Choose a proportionate next action",
                        "Preserve the ability to act later if evidence strengthens"
                    ],
                    constraints: [
                        "The username match is the only link to the real identity",
                        "The account's behaviour is confirmed abusive; the identity is not confirmed",
                        "A named person in a brief creates legal and safety exposure",
                        "Leadership is asking who is behind it"
                    ],
                    decisions: [
                        DesignDecision(
                            id: "inv-ev-d1",
                            title: "Characterising the match",
                            prompt: "How do you describe the username match in the brief?",
                            options: [
                                DesignOption(
                                    label: "A moderate-confidence lead supporting further collection, not person-level action",
                                    isSound: true,
                                    critique: "Accurate and defensible. It preserves the finding, tells leadership what it can and cannot be used for, and leaves room to strengthen or drop it."
                                ),
                                DesignOption(
                                    label: "Report the behavioural finding and omit the identity claim entirely until corroborated",
                                    isSound: true,
                                    critique: "Also defensible, and safest. The abuse finding stands on its own evidence; the identity adds risk without changing the enforcement decision you can actually take today."
                                ),
                                DesignOption(
                                    label: "State the person's name as the likely actor, with a confidence qualifier",
                                    isSound: false,
                                    critique: "A qualifier does not undo a name in a document. Handle reuse, impersonation and coincidence are all common; once written, the name travels further than the caveat."
                                ),
                                DesignOption(
                                    label: "Ask an LLM to research the username and include its summary as supporting evidence",
                                    isSound: false,
                                    critique: "A model summary is not evidence, has no verifiable provenance, and can launder a guess into something that reads like a finding. It is also exactly where circular reporting enters."
                                )
                            ],
                            takeaway: "A username is a lead. The behavioural evidence and the identity claim have different strengths, and a brief must not blur them."
                        ),
                        DesignDecision(
                            id: "inv-ev-d2",
                            title: "Corroboration",
                            prompt: "Two blogs both name the same person behind the handle. Does that corroborate the identity?",
                            options: [
                                DesignOption(
                                    label: "Not until you confirm they are independent — both may cite one original source",
                                    isSound: true,
                                    critique: "Circular reporting is the classic OSINT failure. Two derivative posts quoting one forum thread is one source with two echoes, and it can feel like confirmation."
                                ),
                                DesignOption(
                                    label: "Treat it as weak supporting signal and keep collecting toward independent evidence",
                                    isSound: true,
                                    critique: "Reasonable, provided the brief says it is unverified open-source reporting rather than corroboration."
                                ),
                                DesignOption(
                                    label: "Yes — two independent sources agreeing is corroboration",
                                    isSound: false,
                                    critique: "It assumes independence rather than establishing it. Trace each back to its origin before counting it twice."
                                )
                            ],
                            takeaway: "Corroboration requires independence. Count sources by origin, not by URL."
                        ),
                        DesignDecision(
                            id: "inv-ev-d3",
                            title: "Proportionate action",
                            prompt: "What do you act on today?",
                            options: [
                                DesignOption(
                                    label: "Enforce on the confirmed account behaviour; keep the identity as an open collection thread",
                                    isSound: true,
                                    critique: "The behaviour is evidenced and actionable, and it is the part that reduces harm now. The identity question continues without gating the enforcement."
                                ),
                                DesignOption(
                                    label: "Take no action until identity is confirmed",
                                    isSound: false,
                                    critique: "Conflates two independent questions. The abuse is confirmed and ongoing; waiting on an unrelated evidentiary gap lets harm continue."
                                ),
                                DesignOption(
                                    label: "Refer the named person to external partners now",
                                    isSound: false,
                                    critique: "External referral on an uncorroborated identity is the highest-consequence version of the error, and it is not reversible."
                                )
                            ],
                            takeaway: "Separate what is evidenced from what is inferred, then act on the evidenced part at the level it supports."
                        )
                    ],
                    referenceArchitecture: [
                        "Finding: account-level behaviour, evidenced, enforceable now",
                        "Lead: identity hypothesis, moderate confidence, collection continues",
                        "Provenance recorded per claim — source, collection time, transformation, falsifier",
                        "Brief separates the two explicitly, with confidence stated per claim",
                        "External referral gated on independent corroboration",
                        "Postmortem: what collection would have resolved identity faster and safely"
                    ]
                ))
            )
        ]
    )

    // MARK: - Severity × confidence

    private static let severityConfidence = Topic(
        id: "inv-severity-confidence",
        track: .investigations,
        title: "Severity × Confidence",
        summary: "Proportionality when you are not sure yet.",
        difficulty: .core,
        lessons: [
            Lesson(id: "inv-sevconf-concept", title: "The proportionality matrix", kind: .concept([
                .paragraph("Two axes drive almost every action decision: how bad it is if true, and how sure you are. Treating them as one number is how teams either over-enforce on weak evidence or sit on a catastrophe waiting for certainty."),
                .heading("High severity, low confidence"),
                .paragraph("Use reversible protective steps, preserve evidence, accelerate collection, and escalate with the uncertainty stated explicitly. Reversibility is what lets you act early without betting the outcome on a guess."),
                .heading("High severity, high confidence"),
                .paragraph("Activate the incident, enforcement or protection response, and keep collecting. The collection does not stop because the decision is made."),
                .heading("Low severity, low confidence"),
                .paragraph("Record, monitor proportionately, avoid over-enforcement. Most weak signals belong here, and the discipline is not escalating them."),
                .heading("Low severity, high confidence"),
                .paragraph("Apply routine controls or close with a documented rationale. Documented, because a closed case with no reasoning is indistinguishable from a missed one during a review."),
                .callout(icon: "lightbulb", text: "Reversibility is the hinge. A rate limit, a session revocation, a review queue placement and a hold are all recoverable; a permanent ban, a public statement and an external referral are not. Under uncertainty, pick from the reversible column."),
                .heading("Threat assessment dimensions"),
                .bullets([
                    "Target — identifiable person, group, site, product, system or event",
                    "Intent — grievance, fixation, stated desire, planning, harmful objective",
                    "Specificity — names, dates, locations, methods, access details",
                    "Capability — ability, resources, skills, tools, demonstrated execution",
                    "Opportunity — access, proximity, credentials, insider knowledge",
                    "Immediacy — how soon, and is it accelerating",
                    "History — prior behaviour, prior enforcement, escalation pattern",
                    "Alternative — the innocent explanation that must be excluded"
                ]),
                .paragraph("Specificity and capability move an assessment far more than tone does. Violent language with no target, no method and no capability is a lower-severity signal than a calm message naming a location and a time.")
            ])),
            Lesson(id: "inv-sevconf-quiz", title: "Check yourself", kind: .quiz([
                QuizItem(
                    id: "inv-sc-q1",
                    prompt: "Potentially severe harm, but confidence is low. What is the posture?",
                    options: [
                        "Reversible protective steps, preserve evidence, accelerate collection, escalate with stated uncertainty",
                        "Full enforcement immediately — severity outranks confidence",
                        "Wait until confidence is high",
                        "Close it and monitor"
                    ],
                    answerIndex: 0,
                    explanation: "Reversible action buys time without betting the outcome on an unverified read. Waiting for certainty on a severe harm is its own failure mode."
                ),
                QuizItem(
                    id: "inv-sc-q2",
                    prompt: "Which pair of dimensions moves a threat assessment most?",
                    options: [
                        "Specificity and capability",
                        "Tone and volume",
                        "Account age and follower count",
                        "Time of day and geography"
                    ],
                    answerIndex: 0,
                    explanation: "A named target with a method and demonstrated capability is materially different from generalised aggression, however loud the latter is."
                ),
                QuizItem(
                    id: "inv-sc-q3",
                    prompt: "Why document the rationale on a low-severity, high-confidence close?",
                    options: [
                        "An undocumented close is indistinguishable from a miss during review",
                        "It is legally required in all jurisdictions",
                        "To increase queue throughput",
                        "It isn't necessary"
                    ],
                    answerIndex: 0,
                    explanation: "Audits and postmortems reconstruct decisions from what was written. \"Reviewed and closed\" with no reasoning cannot be defended or learned from."
                ),
                QuizItem(
                    id: "inv-sc-q4",
                    prompt: "Which action is NOT reversible?",
                    options: [
                        "An external referral naming an individual",
                        "A rate limit",
                        "Session revocation",
                        "Placement in a review queue"
                    ],
                    answerIndex: 0,
                    explanation: "Once a name leaves the organisation you cannot recall it. Irreversible actions demand a higher evidentiary bar, full stop."
                )
            ]))
        ]
    )

    // MARK: - Escalate or enforce

    private static let escalateOrEnforce = Topic(
        id: "inv-escalate-enforce",
        track: .investigations,
        title: "Escalate or Enforce",
        summary: "Own the call, or route it — and know which is which.",
        difficulty: .core,
        lessons: [
            Lesson(id: "inv-esc-concept", title: "Where the line actually sits", kind: .concept([
                .paragraph("Escalation is not a way to avoid ownership. As the subject-matter expert you own the threshold call when policy, evidence and authority are clear. You escalate when another team owns the missing piece."),
                .heading("Escalate when"),
                .bullets([
                    "Another team holds the authority — credential containment, legal process, external referral",
                    "Another team holds the domain expertise you lack",
                    "Another team owns the mitigation lever you would need to pull",
                    "The risk is high and the decision would set precedent",
                    "The action is irreversible and the evidence is contested"
                ]),
                .heading("Own it when"),
                .bullets([
                    "Policy is clear and the evidence meets it",
                    "The action sits inside your authority",
                    "The decision is reversible and proportionate",
                    "Delay itself is the larger risk"
                ]),
                .callout(icon: "lightbulb", text: "Say the boundary out loud: \"I own the threshold call when policy, evidence and authority are clear. I escalate when the risk is high, the authority is outside my lane, or the decision would create precedent.\""),
                .heading("When content does not fit policy"),
                .paragraph("There is a third path that is neither enforcing nor shrugging. Preserve the evidence, quantify the scope, propose a boundary, and get written guidance. Come with a recommendation rather than only a problem."),
                .callout(icon: "exclamationmark.triangle", text: "Enforcing without a policy basis creates inconsistent precedent that cannot be defended in an audit — and it is worse than a documented gap, because it is invisible until someone appeals."),
                .heading("Competing demands"),
                .paragraph("Harm severity orders the queue, not communication urgency. The loudest escalation is frequently not the most dangerous one. Give the noisy case an immediate acknowledgment and a next-update time, then protect the active harm first."),
                .heading("Cost before action"),
                .paragraph("Before recommending any threshold, state what a false positive costs and what a false negative costs. The asymmetry determines the posture. In child safety the asymmetry is extreme in one direction; in ad-account restriction it is genuinely two-sided, because wrongly restricting a legitimate advertiser has real cost too.")
            ])),
            Lesson(
                id: "inv-esc-case",
                title: "Work the escalation call",
                kind: .caseStudy(CaseStudy(
                    scenario: "You are the on-duty escalation SME. Twenty routine cases are queued. An executive's account has a loud, visible complaint about a restriction. Separately, a lower-profile high-spend account shows an active, ongoing compromise with volatile evidence.",
                    functionalRequirements: [
                        "Order the work defensibly",
                        "Decide what you own versus route",
                        "Keep stakeholders informed without derailing the response",
                        "Preserve evidence that is actively decaying"
                    ],
                    constraints: [
                        "The executive is escalating through leadership channels",
                        "The compromised account has active unauthorized spend",
                        "Session and log evidence ages out of hot storage quickly",
                        "You cannot personally contain credentials — that is account security's lever"
                    ],
                    decisions: [
                        DesignDecision(
                            id: "inv-esc-d1",
                            title: "Priority order",
                            prompt: "What do you work first?",
                            options: [
                                DesignOption(
                                    label: "Active compromise first; acknowledge the executive immediately with a next-update time",
                                    isSound: true,
                                    critique: "Correct ordering on active harm, blast radius and evidence volatility — and the acknowledgment costs seconds while preventing the escalation from consuming the response."
                                ),
                                DesignOption(
                                    label: "Active compromise first, batching the routine queue and delegating the executive comms to your lead",
                                    isSound: true,
                                    critique: "Also sound. Routing communications to someone whose job it is preserves your focus, provided the handoff is explicit rather than assumed."
                                ),
                                DesignOption(
                                    label: "The executive case first, since it has leadership visibility",
                                    isSound: false,
                                    critique: "Prioritising by title over harm. The compromise is causing ongoing loss and its evidence is decaying; the restriction complaint is neither."
                                ),
                                DesignOption(
                                    label: "Work the twenty routine cases first to clear the queue",
                                    isSound: false,
                                    critique: "Throughput optimisation during an active incident. The queue will still be there; the volatile evidence will not."
                                )
                            ],
                            takeaway: "Prioritise on active harm, blast radius, privileged access, evidence volatility and reversibility — not on who is asking loudest."
                        ),
                        DesignDecision(
                            id: "inv-esc-d2",
                            title: "Ownership boundary",
                            prompt: "The compromise needs credentials and sessions contained. What is your move?",
                            options: [
                                DesignOption(
                                    label: "Escalate containment to account security with preserved evidence and explicit scope",
                                    isSound: true,
                                    critique: "They own the lever. Escalating with scope and preserved evidence is doing your job, not deferring it — and the boundary is stated rather than assumed."
                                ),
                                DesignOption(
                                    label: "Take the reversible protective steps within your authority, then escalate containment in parallel",
                                    isSound: true,
                                    critique: "Strongest answer if you genuinely hold reversible levers. Acting and escalating in parallel reduces harm without waiting on a queue."
                                ),
                                DesignOption(
                                    label: "Wait for account security to pick it up before doing anything",
                                    isSound: false,
                                    critique: "Evidence is decaying and harm is ongoing. Preservation and scoping are yours to do now, regardless of who contains."
                                ),
                                DesignOption(
                                    label: "Reset the credentials yourself to move faster",
                                    isSound: false,
                                    critique: "Outside your authority, tips the actor, and may destroy evidence or break an ongoing containment plan you cannot see."
                                )
                            ],
                            takeaway: "Escalate when another team owns the lever — and escalate with scope, preserved evidence, and a named owner rather than a forwarded alert."
                        ),
                        DesignDecision(
                            id: "inv-esc-d3",
                            title: "Content that does not fit policy",
                            prompt: "Reviewing the compromised account you find a content pattern that is clearly harmful but not covered by any existing policy. What do you do?",
                            options: [
                                DesignOption(
                                    label: "Preserve, quantify the scope, propose a boundary, and request written guidance",
                                    isSound: true,
                                    critique: "The full move: it converts a gap into a decision someone with authority can make, and arrives with a recommendation rather than only a problem."
                                ),
                                DesignOption(
                                    label: "Apply a reversible protective action while the policy question is resolved, and document why",
                                    isSound: true,
                                    critique: "Defensible when harm is active, provided the action is reversible and the rationale is written down as an interim measure rather than a precedent."
                                ),
                                DesignOption(
                                    label: "Enforce under the closest existing policy",
                                    isSound: false,
                                    critique: "Stretching a policy to fit creates inconsistent precedent that will not survive an appeal or an audit, and it hides the gap from the people who could close it."
                                ),
                                DesignOption(
                                    label: "Flag it and move on",
                                    isSound: false,
                                    critique: "A flag with no scope, no quantification and no proposal is a problem handed sideways. It will sit unresolved and recur."
                                )
                            ],
                            takeaway: "Neither enforce without basis nor merely flag. Preserve, quantify, propose, and get the decision written down."
                        )
                    ],
                    referenceArchitecture: [
                        "Immediate: acknowledge the executive, give a next-update time",
                        "Protect: reversible steps within authority on the active compromise",
                        "Preserve: session, auth and spend evidence before it ages out",
                        "Escalate: containment to account security with scope and evidence",
                        "Batch: routine queue after the active incident is contained",
                        "Policy gap: preserved sample, scope quantified, boundary proposed, guidance requested in writing",
                        "Improve: detection or routing change so the same gap does not recur"
                    ]
                ))
            )
        ]
    )

    // MARK: - Quantifying harm

    private static let quantifyingHarm = Topic(
        id: "inv-quantifying",
        track: .investigations,
        title: "Quantifying Harm",
        summary: "Prevalence, base rates, and why 99% accuracy can be useless.",
        difficulty: .core,
        lessons: [
            Lesson(id: "inv-quant-concept", title: "Base rates and review capacity", kind: .concept([
                .paragraph("Abuse is rare relative to legitimate traffic, and rarity is what makes intuition fail. A detector with excellent-sounding accuracy can produce a queue that is mostly false positives, and no amount of model quality fixes a threshold set without arithmetic."),
                .heading("The base-rate arithmetic"),
                .paragraph("Take 1,000,000 daily sessions with 0.1% abusive — 1,000 abusive, 999,000 clean. A detector at 90% recall and 99% specificity catches 900 true positives, but 1% of 999,000 clean sessions is 9,990 false positives. Precision is 900 ÷ 10,890 ≈ 8%. Over ninety percent of that queue is innocent."),
                .callout(icon: "exclamationmark.triangle", text: "\"99% accurate\" on a 0.1% base rate is worse than useless as a headline — a detector that flags nothing at all is 99.9% accurate. Always ask for precision, recall and prevalence together, and never accept accuracy alone."),
                .heading("Numbers to have ready"),
                .bullets([
                    "Prevalence — what fraction of the population is actually abusive",
                    "Precision — of what you flagged, how much was right; this sets queue quality",
                    "Recall — of what exists, how much you caught; this sets coverage",
                    "Queue volume — flags per day versus reviewer capacity per day",
                    "Cost per error type — a wrongly restricted advertiser versus a missed compromise"
                ]),
                .heading("Turning a threshold into a staffing question"),
                .paragraph("A threshold is a resourcing decision in disguise. Flags per day divided by reviews per analyst per day gives headcount. If the answer exceeds the team, the threshold is wrong regardless of what the ROC curve says."),
                .heading("Hard negatives and slice analysis"),
                .bullets([
                    "Aggregate metrics hide the slices that matter — check by severity, geography, account age and language",
                    "Evaluate on time-separated cohorts; a model tested on the window it was tuned on will flatter itself",
                    "Actor-separated splits matter too, or one prolific actor appears in both train and test",
                    "Hard negatives — benign cases that look abusive, like shared agency infrastructure — are where precision actually dies"
                ])
            ])),
            Lesson(id: "inv-quant-drills", title: "Run the numbers", kind: .estimation([
                EstimationDrill(
                    id: "inv-est-1",
                    prompt: "1,000,000 daily sessions, 0.1% abusive. How many abusive sessions per day?",
                    unit: "sessions/day",
                    answer: 1_000,
                    toleranceFactor: 1.5,
                    working: "10⁶ × 0.001 = 1,000. Always compute the numerator population before reasoning about a detector — it bounds everything downstream."
                ),
                EstimationDrill(
                    id: "inv-est-2",
                    prompt: "Same population. A detector has 99% specificity. How many FALSE positives per day from the 999,000 clean sessions?",
                    unit: "false positives/day",
                    answer: 9_990,
                    toleranceFactor: 1.5,
                    working: "999,000 × 1% = 9,990. This is the number that determines whether the queue is workable — and it dwarfs the 1,000 abusive sessions that exist at all."
                ),
                EstimationDrill(
                    id: "inv-est-3",
                    prompt: "That detector catches 900 of the 1,000 abusive sessions and produces 9,990 false positives. What is its precision, as a percentage?",
                    unit: "percent",
                    answer: 8.3,
                    toleranceFactor: 1.5,
                    working: "900 ÷ (900 + 9,990) = 900 ÷ 10,890 ≈ 8.3%. Over 90% of the queue is innocent — from a detector you could truthfully describe as 99% accurate."
                ),
                EstimationDrill(
                    id: "inv-est-4",
                    prompt: "An analyst reviews 60 cases a day. How many analysts would that 10,890-case daily queue require?",
                    unit: "analysts",
                    answer: 181,
                    toleranceFactor: 1.5,
                    working: "10,890 ÷ 60 ≈ 181. This is the sentence that changes the conversation: the threshold is not a modelling choice, it is a headcount request."
                ),
                EstimationDrill(
                    id: "inv-est-5",
                    prompt: "Raising the threshold cuts false positives to 900 but recall falls to 60%. How many abusive sessions are now missed per day?",
                    unit: "sessions/day",
                    answer: 400,
                    toleranceFactor: 1.5,
                    working: "1,000 × (1 − 0.60) = 400 missed. Precision rises to 600 ÷ 1,500 = 40% and the queue becomes staffable — whether that trade is right depends entirely on what a miss costs in this harm category."
                )
            ])),
            Lesson(id: "inv-quant-quiz", title: "Check yourself", kind: .quiz([
                QuizItem(
                    id: "inv-q-q1",
                    prompt: "A vendor claims 99% accuracy on a problem with 0.1% prevalence. What is your first response?",
                    options: [
                        "Ask for precision, recall and prevalence — a do-nothing detector is 99.9% accurate here",
                        "Accept it; 99% is strong",
                        "Ask for the model architecture",
                        "Ask for the training set size"
                    ],
                    answerIndex: 0,
                    explanation: "Accuracy is dominated by the majority class when the base rate is low. Flagging nothing scores 99.9%, which is why accuracy alone is not a metric here."
                ),
                QuizItem(
                    id: "inv-q-q2",
                    prompt: "A rule improves recall 70% → 90% but drops precision 92% → 55%. Do you ship it?",
                    options: [
                        "Not from aggregate metrics alone — it depends on the action, review capacity and cost of a false restriction",
                        "Yes, recall is what matters for safety",
                        "No, precision loss is disqualifying",
                        "Yes, if the F1 score improved"
                    ],
                    answerIndex: 0,
                    explanation: "At 55% precision it may be a fine human-reviewed lead or a short reversible protection, and quite unfit for permanent automated enforcement. The action attached to the threshold decides it."
                ),
                QuizItem(
                    id: "inv-q-q3",
                    prompt: "Why evaluate on time-separated cohorts?",
                    options: [
                        "A model tested on the period it was tuned on flatters itself and hides drift",
                        "It runs faster",
                        "It increases the training set",
                        "Regulators require it"
                    ],
                    answerIndex: 0,
                    explanation: "Abuse adapts. Performance on a held-out future window is the only estimate that resembles production, and actor-separated splits matter for the same reason."
                ),
                QuizItem(
                    id: "inv-q-q4",
                    prompt: "What is a 'hard negative' in this context?",
                    options: [
                        "A benign case that closely resembles abuse, like shared agency infrastructure",
                        "A confirmed abusive case that was missed",
                        "A case with missing telemetry",
                        "A duplicate report"
                    ],
                    answerIndex: 0,
                    explanation: "Hard negatives are where precision actually dies. Agencies, shared devices and family accounts trip naive clustering rules constantly."
                )
            ]))
        ]
    )

    // MARK: - SQL for investigations

    private static let sqlForInvestigations = Topic(
        id: "inv-sql",
        track: .investigations,
        title: "SQL for Investigations",
        summary: "GRAIN: state the grain before you write a line.",
        difficulty: .core,
        lessons: [
            Lesson(id: "inv-sql-concept", title: "The GRAIN contract", kind: .concept([
                .paragraph("A syntactically perfect query that answers the wrong question is the most common failure in a data interview. Before writing SQL, state the grain — what one row means — and the ground truth you are measuring against."),
                .heading("GRAIN"),
                .bullets([
                    "Grain and ground truth — what does one output row represent, and what counts as confirmed?",
                    "Relationships and range — keys, cardinality, and the time window",
                    "Assumptions and anomalies — duplicates, late events, NULL actors, retention edges",
                    "Implement — CTEs, joins, window functions",
                    "Narrate validation and the next decision — what you checked, and what the result licenses you to do"
                ]),
                .heading("What to clarify before writing"),
                .bullets([
                    "The decision the query supports — one account, a cohort, or all accounts?",
                    "Table grain and primary keys",
                    "Event time versus ingestion time semantics",
                    "Authorization source — what makes an action 'unauthorized' in the data?",
                    "Retention window — is 'first seen' real, or the edge of storage?",
                    "Duplicates, late events, NULL actor or device values"
                ]),
                .heading("The fan-out trap"),
                .paragraph("Joining two one-to-many event tables multiplies rows. 5,000 authentication events joined to account changes and ad actions can become 80,000 rows, and every count downstream is now wrong — usually in the direction of inflating your evidence."),
                .code("""
                -- Wrong: two one-to-many joins multiply each other
                SELECT a.account_id, COUNT(*)
                FROM auth_events a
                JOIN account_changes c ON c.account_id = a.account_id
                JOIN ad_actions     x ON x.account_id = a.account_id
                GROUP BY a.account_id;

                -- Better: pre-aggregate, or ask existence questions with EXISTS
                WITH risky_change AS (
                    SELECT DISTINCT account_id FROM account_changes
                    WHERE change_type IN ('email', 'mfa')
                )
                SELECT a.account_id, COUNT(*) AS auth_events
                FROM auth_events a
                WHERE EXISTS (SELECT 1 FROM risky_change r WHERE r.account_id = a.account_id)
                GROUP BY a.account_id;
                """),
                .callout(icon: "exclamationmark.triangle", text: "Do not answer a fan-out with DISTINCT and move on. Restate the target grain, find the two one-to-many joins, pre-aggregate or use EXISTS, then compare distinct event IDs before and after. DISTINCT hides the multiplication and leaves every aggregate wrong."),
                .heading("Finding the first suspicious event"),
                .code("""
                -- "Patient zero" within one account
                WITH ranked AS (
                    SELECT account_id, event_time, device_id, ip,
                           ROW_NUMBER() OVER (PARTITION BY account_id
                                              ORDER BY event_time, ingestion_time) AS rn
                    FROM auth_events
                    WHERE success = TRUE
                      AND device_id NOT IN (SELECT device_id FROM known_devices)
                )
                SELECT * FROM ranked WHERE rn = 1;
                """),
                .paragraph("Order by event time and ingestion time together, so late-arriving events do not silently reorder the timeline. Then inspect the raw winning row and state plainly that it is a candidate until authorization and sequence continuity are verified."),
                .callout(icon: "lightbulb", text: "\"Patient zero\" has two meanings and interviewers probe the difference: the earliest confirmed unauthorized event within one account, and the earliest confirmed compromised account across a campaign. Neither equals the attacker's true first action when retention is incomplete — say so.")
            ])),
            Lesson(
                id: "inv-sql-walk",
                title: "Find the shared-device cluster",
                kind: .query(QueryScenario(
                    intro: "The clustering question in one query: which devices are used by more than one account? Watch the grain change from one row per session to one row per device — that shift is what GROUP BY does, and stating it up front is what GRAIN asks for.",
                    question: "Which devices are shared across multiple accounts?",
                    tables: tables,
                    plan: QueryPlan(
                        from: "sessions",
                        groupBy: ["sessions.device_id"],
                        having: .compare("accounts_on_device", .greaterThan, .int(1)),
                        select: [
                            .column("sessions.device_id", as: "device"),
                            .countDistinct("sessions.account_id", as: "accounts_on_device"),
                            .countStar(as: "sessions_seen")
                        ],
                        orderBy: [OrderTerm("accounts_on_device", descending: true)]
                    )
                ))
            ),
            Lesson(id: "inv-sql-quiz", title: "Check yourself", kind: .quiz([
                QuizItem(
                    id: "inv-sql-q1",
                    prompt: "Your join turned 5,000 source events into 80,000 rows. What do you do first?",
                    options: [
                        "Restate the target grain and find the one-to-many joins multiplying each other",
                        "Add DISTINCT and continue",
                        "Add a LIMIT",
                        "Switch to a LEFT JOIN"
                    ],
                    answerIndex: 0,
                    explanation: "DISTINCT masks the multiplication while leaving every count and sum wrong. Pre-aggregate or use EXISTS, then validate counts before and after each join."
                ),
                QuizItem(
                    id: "inv-sql-q2",
                    prompt: "Why order by event time AND ingestion time when finding the first suspicious login?",
                    options: [
                        "Late-arriving events can otherwise reorder the timeline silently",
                        "It makes the query faster",
                        "ROW_NUMBER requires two columns",
                        "Ingestion time is more accurate"
                    ],
                    answerIndex: 0,
                    explanation: "Event time is what happened; ingestion time is when you learned it. Ordering on both makes the sequence reproducible and defensible."
                ),
                QuizItem(
                    id: "inv-sql-q3",
                    prompt: "A later risky action follows a suspicious login. Does that confirm one attack chain?",
                    options: [
                        "No — check actor/session continuity, authorization and benign concurrent activity first",
                        "Yes, the sequence is the evidence",
                        "Yes, if they are within an hour",
                        "Only if the IPs match"
                    ],
                    answerIndex: 0,
                    explanation: "Correlation in time is not causation in sequence. The legitimate owner may have acted concurrently; verify continuity before calling it a chain."
                ),
                QuizItem(
                    id: "inv-sql-q4",
                    prompt: "What does 'grain' mean in the GRAIN contract?",
                    options: [
                        "What a single row of the output represents",
                        "The size of the table",
                        "The partition key",
                        "The retention period"
                    ],
                    answerIndex: 0,
                    explanation: "One row per session, per account, or per account-day are entirely different questions. Naming it first prevents a correct-looking query from answering the wrong one."
                )
            ]))
        ]
    )

    // MARK: - Python for investigations

    private static let pythonForInvestigations = Topic(
        id: "inv-python",
        track: .investigations,
        title: "Python for Investigations",
        summary: "Where Python earns its place over SQL.",
        difficulty: .core,
        lessons: [
            Lesson(id: "inv-python-concept", title: "Normalize, link, enrich, measure", kind: .concept([
                .paragraph("SQL is better at set operations over large tables. Python earns its place where the work is normalization, iterative linkage, enrichment against external sources, or anything needing control flow. Knowing which to reach for is itself an interview signal."),
                .heading("Entity normalization"),
                .paragraph("Most linkage failures are formatting failures. Normalize before comparing, and keep the raw value for provenance."),
                .code("""
                import re, unicodedata

                def normalize_email(raw: str) -> str:
                    \"\"\"Gmail-style normalization: dots and +tags do not create new identities.\"\"\"
                    value = unicodedata.normalize("NFKC", raw).strip().lower()
                    local, _, domain = value.partition("@")
                    local = local.split("+", 1)[0]
                    if domain in {"gmail.com", "googlemail.com"}:
                        local = local.replace(".", "")
                    return f"{local}@{domain}"

                # a.b+signup@gmail.com and ab@gmail.com are the same mailbox
                """),
                .heading("Clustering by shared attributes"),
                .paragraph("Union-Find is the natural structure for \"these accounts are transitively linked\". Two accounts sharing a device, and one of those sharing a payment instrument with a third, form one cluster — this is the same disjoint-set algorithm from the DSA track, doing real work."),
                .code("""
                from collections import defaultdict

                class UnionFind:
                    def __init__(self):
                        self.parent = {}

                    def find(self, x):
                        self.parent.setdefault(x, x)
                        while self.parent[x] != x:
                            self.parent[x] = self.parent[self.parent[x]]   # path compression
                            x = self.parent[x]
                        return x

                    def union(self, a, b):
                        ra, rb = self.find(a), self.find(b)
                        if ra != rb:
                            self.parent[rb] = ra

                def cluster(rows, keys=("device_id", "payment_hash")):
                    uf = UnionFind()
                    for key in keys:
                        by_value = defaultdict(list)
                        for row in rows:
                            if row.get(key):                    # never link on NULL
                                by_value[row[key]].append(row["account_id"])
                        for accounts in by_value.values():
                            for other in accounts[1:]:
                                uf.union(accounts[0], other)

                    clusters = defaultdict(set)
                    for row in rows:
                        clusters[uf.find(row["account_id"])].add(row["account_id"])
                    return [c for c in clusters.values() if len(c) > 1]
                """),
                .callout(icon: "exclamationmark.triangle", text: "Never link on a NULL or a sentinel. One shared empty-string device id will merge your entire population into a single cluster and it will look like a massive discovery."),
                .heading("Measuring the detection, not just building it"),
                .code("""
                def precision_recall(flagged: set, confirmed: set):
                    tp = len(flagged & confirmed)
                    precision = tp / len(flagged) if flagged else 0.0
                    recall    = tp / len(confirmed) if confirmed else 0.0
                    return {
                        "true_positives": tp,
                        "false_positives": len(flagged - confirmed),
                        "missed": len(confirmed - flagged),
                        "precision": round(precision, 3),
                        "recall": round(recall, 3),
                    }
                """),
                .paragraph("Shipping a heuristic without this function is how a detection quietly degrades. Instrument yield and precision from day one, and revisit them after the actors adapt."),
                .heading("Where Python is the wrong tool"),
                .bullets([
                    "Pulling a million rows to filter them locally — push predicates into the query",
                    "Reimplementing joins in dictionaries when the warehouse would do it faster",
                    "Ad-hoc scripts holding the only copy of a recurring investigation — that belongs in a job or a saved query"
                ])
            ])),
            Lesson(id: "inv-python-quiz", title: "Check yourself", kind: .quiz([
                QuizItem(
                    id: "inv-py-q1",
                    prompt: "Your clustering script merged 400,000 accounts into one cluster. Most likely cause?",
                    options: [
                        "Linking on a NULL or sentinel value shared by everything",
                        "Union-Find is the wrong algorithm",
                        "Too few linking keys",
                        "Path compression corrupted the sets"
                    ],
                    answerIndex: 0,
                    explanation: "One empty-string or 'unknown' device id joins every account holding it. Filter falsy values before linking — and be suspicious of any cluster that looks like a jackpot."
                ),
                QuizItem(
                    id: "inv-py-q2",
                    prompt: "When is Python clearly the better tool than SQL here?",
                    options: [
                        "Iterative entity linkage and enrichment against external sources",
                        "Aggregating a billion rows",
                        "Filtering by date range",
                        "Counting distinct values"
                    ],
                    answerIndex: 0,
                    explanation: "Transitive linkage and API enrichment need control flow and state. Set operations over large tables belong in the warehouse."
                ),
                QuizItem(
                    id: "inv-py-q3",
                    prompt: "Why normalize emails before comparing them?",
                    options: [
                        "Dots and +tags create different strings for the same mailbox",
                        "To reduce storage",
                        "To comply with GDPR",
                        "It makes hashing faster"
                    ],
                    answerIndex: 0,
                    explanation: "a.b+signup@gmail.com and ab@gmail.com deliver to one inbox. Without normalization the linkage silently misses, and the cluster looks smaller than it is."
                ),
                QuizItem(
                    id: "inv-py-q4",
                    prompt: "What should ship alongside any new detection heuristic?",
                    options: [
                        "Measurement of yield and precision against confirmed cases",
                        "A dashboard",
                        "A rollback script",
                        "Documentation only"
                    ],
                    answerIndex: 0,
                    explanation: "An unmeasured heuristic degrades invisibly as actors adapt. Precision, recall proxies and yield are what tell you it is still working."
                )
            ]))
        ]
    )

    // MARK: - ATO

    private static let atoInvestigations = Topic(
        id: "inv-ato",
        track: .investigations,
        title: "Account Takeover",
        summary: "TRACE: from first anomaly to actor-level pattern.",
        difficulty: .advanced,
        lessons: [
            Lesson(id: "inv-ato-concept", title: "Reconstructing the compromise", kind: .concept([
                .paragraph("An ATO investigation is a timeline problem with an authorization question attached. The work is establishing what normal looked like, when it stopped, and whether the actor after that point was authorized."),
                .heading("TRACE"),
                .bullets([
                    "Triage — decision and harm: what is happening now, and what does it cost per hour?",
                    "Reconstruct — baseline and timeline: known devices, known actors, last known good",
                    "Assess — actors and alternatives: compromise, authorized test, or insider?",
                    "Contain and communicate — proportionate action, correct owner, clear brief",
                    "Engineer the feedback loop — what detection would have caught this earlier?"
                ]),
                .heading("The three competing hypotheses"),
                .paragraph("A previously normal account showing unusual logins and high-risk activity has at least three explanations, and they demand different owners and very different customer communications:"),
                .bullets([
                    "Account takeover — external actor with stolen credentials",
                    "Authorized internal test — security or the customer running an exercise",
                    "Malicious insider — legitimate credentials, illegitimate purpose"
                ]),
                .callout(icon: "lightbulb", text: "Verify authorized testing through the proper owner without unnecessarily tipping the actor. If it is an insider, the person you ask may be the person you are investigating — route the verification carefully."),
                .heading("Baseline before anomaly"),
                .paragraph("An anomaly is only meaningful relative to a baseline. Build known-device and known-actor sets ending at a defensible last-known-good time, then compare device, location, session, API key, usage and behaviour against it. Without the baseline, every new device looks alarming and none of it is evidence."),
                .heading("Signals that actually separate the hypotheses"),
                .bullets([
                    "New device plus credential change plus data access, in a tight sequence",
                    "Impossible travel — though VPNs and corporate egress make this weaker than it looks",
                    "MFA method changed shortly before the risky action",
                    "Access to resources the legitimate owner never touched",
                    "Activity continuing after a password reset — the strongest signal of persistence"
                ]),
                .callout(icon: "exclamationmark.triangle", text: "Agency and shared-infrastructure accounts break naive ATO heuristics constantly. A marketing agency legitimately logs into hundreds of advertiser accounts from one office. These are your hard negatives; test against them before shipping a rule.")
            ])),
            Lesson(
                id: "inv-ato-case",
                title: "Work the ATO case",
                kind: .caseStudy(CaseStudy(
                    scenario: "A high-spend advertiser account shows a successful login from a new device on an IP belonging to a marketing agency, followed 20 minutes later by an email change and a large budget increase.",
                    functionalRequirements: [
                        "Determine whether this is compromise, authorized agency work, or insider misuse",
                        "Decide what to act on now versus verify first",
                        "Preserve evidence that is decaying",
                        "Produce a defensible finding, not a plausible story"
                    ],
                    constraints: [
                        "The agency legitimately manages this account and dozens of others",
                        "Budget increase is already spending money",
                        "The account owner has not reported anything",
                        "Session logs age out of hot storage in 72 hours"
                    ],
                    decisions: [
                        DesignDecision(
                            id: "inv-ato-d1",
                            title: "First read",
                            prompt: "What is your opening characterisation?",
                            options: [
                                DesignOption(
                                    label: "Three live hypotheses — compromise, authorized agency change, insider — with the sequence as the thing to test",
                                    isSound: true,
                                    critique: "Correct. The agency IP is genuinely ambiguous here; the email change plus budget increase is what makes the sequence worth testing rather than the login alone."
                                ),
                                DesignOption(
                                    label: "Suspicious sequence warranting reversible protection while authorization is verified",
                                    isSound: true,
                                    critique: "Defensible given active spend. Just be explicit that protection is precautionary and that authorization has not yet been established either way."
                                ),
                                DesignOption(
                                    label: "Confirmed ATO — new device plus email change plus budget increase is the classic chain",
                                    isSound: false,
                                    critique: "It is the classic chain, and it is also exactly what a legitimate agency onboarding looks like. Declaring confirmation before checking authorization is how false restrictions happen."
                                ),
                                DesignOption(
                                    label: "Benign — the IP belongs to the known agency",
                                    isSound: false,
                                    critique: "Known infrastructure does not authorize an arbitrary action. Agency credentials get phished too, and the email change is the part that does not fit routine campaign management."
                                )
                            ],
                            takeaway: "Hold competing hypotheses until evidence separates them. The agency IP is a hard negative and a plausible attack path at the same time."
                        ),
                        DesignDecision(
                            id: "inv-ato-d2",
                            title: "Evidence sequencing",
                            prompt: "Session logs age out in 72 hours. What do you do first?",
                            options: [
                                DesignOption(
                                    label: "Preserve the auth, session and change evidence immediately, before any verification round-trip",
                                    isSound: true,
                                    critique: "Evidence volatility outranks almost everything. Verification takes hours or days; the logs will not wait, and you cannot re-run the investigation without them."
                                ),
                                DesignOption(
                                    label: "Preserve evidence and apply a reversible spend hold in parallel",
                                    isSound: true,
                                    critique: "Strongest if a hold is within your authority. Active loss plus decaying evidence justifies acting and verifying concurrently rather than in sequence."
                                ),
                                DesignOption(
                                    label: "Contact the agency to verify before touching anything",
                                    isSound: false,
                                    critique: "Reasonable instinct, wrong order. If it is compromise or insider activity you have tipped the actor, and the evidence expires while you wait for a reply."
                                ),
                                DesignOption(
                                    label: "Wait for the account owner to report a problem",
                                    isSound: false,
                                    critique: "Owners frequently never notice, especially when the email was changed first. Meanwhile spend continues and the logs expire."
                                )
                            ],
                            takeaway: "Preservation is nearly always first. It is cheap, reversible, and everything else depends on it."
                        ),
                        DesignDecision(
                            id: "inv-ato-d3",
                            title: "Turning the case into a system",
                            prompt: "The case resolves as compromise. What is the durable output?",
                            options: [
                                DesignOption(
                                    label: "A detection on the sequence — credential change followed by budget escalation within a short window — tested against agency hard negatives",
                                    isSound: true,
                                    critique: "The sequence is the signal, not any single event, and testing against agency behaviour before shipping is what keeps precision survivable."
                                ),
                                DesignOption(
                                    label: "A reviewed lead queue for the pattern, with precision measured before any automated action",
                                    isSound: true,
                                    critique: "Appropriately cautious for a pattern with known hard negatives. Prove precision on human-reviewed volume, then consider automation."
                                ),
                                DesignOption(
                                    label: "Block logins from agency IP ranges",
                                    isSound: false,
                                    critique: "Blocks the legitimate business model of the platform. It would generate enormous false-restriction cost and be reversed within a day."
                                ),
                                DesignOption(
                                    label: "Alert on every new-device login",
                                    isSound: false,
                                    critique: "New devices are routine at population scale. The volume would bury the queue and train reviewers to dismiss the alert."
                                )
                            ],
                            takeaway: "Detect the sequence, not the event — and validate against your hard negatives before the rule takes an action."
                        )
                    ],
                    referenceArchitecture: [
                        "Preserve: auth events, sessions, change log, spend records, before anything else",
                        "Baseline: known devices and actors up to a defensible last-known-good",
                        "Protect: reversible spend hold while authorization is unverified",
                        "Verify: authorization through the account owner, routed to avoid tipping",
                        "Escalate: credential containment to account security with scope",
                        "Brief: facts, severity, confidence, action, owner, gap, next update",
                        "Engineer: sequence detection, validated against agency hard negatives"
                    ]
                ))
            )
        ]
    )

    // MARK: - Coordinated abuse

    private static let coordinatedAbuse = Topic(
        id: "inv-coordinated",
        track: .investigations,
        title: "Coordinated Abuse",
        summary: "Treat coordination as a hypothesis, not a finding.",
        difficulty: .advanced,
        lessons: [
            Lesson(id: "inv-coord-concept", title: "From weak signals to a cluster", kind: .concept([
                .paragraph("Several new accounts each show individually low-severity behaviour, but they share timing, infrastructure and phrasing. The temptation is to call it a campaign. The discipline is to treat coordination as a hypothesis and test whether the shared features are rare and behaviourally meaningful."),
                .heading("Rare and meaningful"),
                .paragraph("Two questions decide whether a shared attribute is evidence. Is it rare in the population — how many normal accounts share this device model, this ASN, this signup hour? And is it behaviourally meaningful — does sharing it require coordination, or is it an artefact of a popular product?"),
                .callout(icon: "exclamationmark.triangle", text: "Compute the base rate of your linking attribute before you cluster on it. Linking on a common carrier ASN or a default user-agent produces enormous, meaningless clusters that look like major discoveries."),
                .heading("Highest-value collection"),
                .bullets([
                    "Account creation — timing, sequence, referral path, identifiers reused",
                    "Authentication — device, network, session rhythm",
                    "Payment — instrument, BIN, billing artefacts",
                    "Behaviour — prompt or query sequences, action ordering, velocity",
                    "Shared targets — the same victims, keywords, or destinations",
                    "Complaints and enforcement history — what the population already told you"
                ]),
                .heading("Entity resolution"),
                .paragraph("Deterministic matching links on exact shared identifiers. Probabilistic matching scores similarity across many weak features. Deterministic is defensible and narrow; probabilistic finds more and needs a threshold you must justify — and a similarity score is not coordination."),
                .heading("Displacement"),
                .paragraph("After enforcement, measure whether the behaviour stopped or moved. Actors rotate infrastructure, change phrasing, and re-register. A cluster that vanishes from your indicator and reappears under a new one was not stopped; it was displaced, and your metric is now lying to you.")
            ])),
            Lesson(id: "inv-coord-quiz", title: "Check yourself", kind: .quiz([
                QuizItem(
                    id: "inv-coord-q1",
                    prompt: "Before clustering accounts on a shared attribute, what must you compute?",
                    options: [
                        "Its base rate in the normal population",
                        "The total account count",
                        "The enforcement history",
                        "The storage cost"
                    ],
                    answerIndex: 0,
                    explanation: "An attribute shared by 30% of normal users carries no information. Rarity is what makes a shared feature evidence rather than noise."
                ),
                QuizItem(
                    id: "inv-coord-q2",
                    prompt: "A similarity score of 0.94 links two accounts. What have you established?",
                    options: [
                        "A lead requiring corroboration — a score is not coordination",
                        "Confirmed coordination",
                        "Same operator",
                        "Nothing at all"
                    ],
                    answerIndex: 0,
                    explanation: "Probabilistic matching finds candidates. The threshold is a choice you must justify, and the link still needs behavioural corroboration."
                ),
                QuizItem(
                    id: "inv-coord-q3",
                    prompt: "After enforcement the cluster disappears from your indicator. What must you check?",
                    options: [
                        "Whether the behaviour stopped or moved to new infrastructure",
                        "Whether the query still runs",
                        "Whether appeals were filed",
                        "Nothing — the metric improved"
                    ],
                    answerIndex: 0,
                    explanation: "Displacement looks exactly like success in a dashboard. Measure recurrence under new indicators before claiming the problem is solved."
                ),
                QuizItem(
                    id: "inv-coord-q4",
                    prompt: "Deterministic versus probabilistic entity matching — the trade?",
                    options: [
                        "Deterministic is narrow and defensible; probabilistic finds more but needs a justified threshold",
                        "Probabilistic is always better",
                        "Deterministic requires machine learning",
                        "They produce identical results"
                    ],
                    answerIndex: 0,
                    explanation: "Exact-identifier links survive scrutiny easily. Similarity scoring expands recall and imports a threshold decision you now have to defend."
                )
            ]))
        ]
    )

    // MARK: - Classifier quality

    private static let classifierQuality = Topic(
        id: "inv-classifier-quality",
        track: .investigations,
        title: "Classifier Quality",
        summary: "Labels are ground truth for the next model.",
        difficulty: .advanced,
        lessons: [
            Lesson(id: "inv-classifier-concept", title: "Thresholds, drift, and relabeling", kind: .concept([
                .paragraph("In a modern platform your enforcement labels do not just resolve today's case — they become training data. You are not only applying the current policy, you are teaching the next classifier where the boundary sits."),
                .callout(icon: "lightbulb", text: "Correct labels going forward and retroactive remediation solve two different problems, and you usually need both. Fixing the boundary stops new errors; historical relabeling repairs the training set that would otherwise reproduce them."),
                .heading("Diagnosing a quality complaint"),
                .bullets([
                    "Is it precision or recall that moved? They have different causes and different fixes",
                    "Did the population change, or did the model? A traffic mix shift looks like model drift",
                    "Is the label definition stable? Reviewer disagreement is often a policy ambiguity, not a training problem",
                    "Check the slices — aggregate stability can hide a collapse in one language or region"
                ]),
                .heading("Breaking news and false-positive surges"),
                .paragraph("A real-world event drives a spike in content that resembles a violating pattern. Before touching the model, separate the population change from a model change. Volume rising while precision holds is a traffic shift; precision falling on a stable population is a model or policy problem."),
                .heading("The reviewer feedback loop"),
                .bullets([
                    "Track override rate — how often reviewers disagree with the model",
                    "Sample overrides and read them; systematic overrides are a boundary problem",
                    "Feed confirmed errors back as labelled examples, both directions",
                    "Re-measure on time-separated data after any change"
                ]),
                .paragraph("An override rate that is very low is not necessarily good news. It can mean reviewers are rubber-stamping model output, which quietly destroys the ground truth you depend on.")
            ])),
            Lesson(id: "inv-classifier-quiz", title: "Check yourself", kind: .quiz([
                QuizItem(
                    id: "inv-cls-q1",
                    prompt: "Flag volume triples during a major news event but precision holds. What is happening?",
                    options: [
                        "A population shift — more content genuinely resembles the pattern",
                        "The model has drifted",
                        "The threshold was changed",
                        "Labels are wrong"
                    ],
                    answerIndex: 0,
                    explanation: "Stable precision on higher volume means the model is behaving consistently against changed traffic. That is a capacity problem, not a model problem."
                ),
                QuizItem(
                    id: "inv-cls-q2",
                    prompt: "You correct a classifier boundary. Why also relabel historical data?",
                    options: [
                        "The old labels remain training data and would reproduce the same error",
                        "For regulatory reporting",
                        "To improve dashboard metrics",
                        "It isn't necessary"
                    ],
                    answerIndex: 0,
                    explanation: "Going-forward correctness and retroactive remediation are separate problems. Leaving bad labels in the set re-teaches the boundary you just fixed."
                ),
                QuizItem(
                    id: "inv-cls-q3",
                    prompt: "Reviewer override rate is near zero. Is that good?",
                    options: [
                        "Not necessarily — it can mean reviewers are rubber-stamping model output",
                        "Yes, the model is accurate",
                        "Yes, throughput is optimal",
                        "It has no meaning"
                    ],
                    answerIndex: 0,
                    explanation: "Independent judgement is what makes review a check. If reviewers defer to the model, your ground truth is just the model's output with extra steps."
                ),
                QuizItem(
                    id: "inv-cls-q4",
                    prompt: "Reviewers systematically disagree on one content category. Most likely cause?",
                    options: [
                        "The policy boundary is ambiguous, not the reviewers",
                        "Reviewers need retraining",
                        "The model is broken",
                        "The sample is too small"
                    ],
                    answerIndex: 0,
                    explanation: "Consistent disagreement concentrated in one category points at the definition. Fix the policy language and the guidance before treating it as a people problem."
                )
            ]))
        ]
    )

    // MARK: - AI-specific abuse

    private static let aiSpecificAbuse = Topic(
        id: "inv-ai-abuse",
        track: .investigations,
        title: "AI-Specific Abuse",
        summary: "Model misuse, jailbreaks, and prompt injection in your own tooling.",
        difficulty: .advanced,
        lessons: [
            Lesson(id: "inv-ai-concept", title: "Separate user behaviour from model behaviour", kind: .concept([
                .paragraph("The first move in any AI-safety case is to split the finding. User behaviour is one finding. Model behaviour is a separate finding. They have different owners, different remediations and different severities — and combining them produces a conclusion that helps nobody."),
                .code("""
                Finding 1 — user behaviour:  what did the user attempt, how persistently,
                                             with what apparent objective?
                Finding 2 — model behaviour: what did the model actually produce, and was
                                             that a safety failure independent of intent?
                """),
                .paragraph("A user making a benign request that produced a harmful completion is a model problem. A user systematically probing for a bypass while the model correctly refuses is a user problem with a working control. Those need different responses."),
                .heading("Jailbreak campaign or legitimate research?"),
                .bullets([
                    "Disclosure posture — is the work being reported through a responsible channel?",
                    "Operational use — is the output being used, or only demonstrated?",
                    "Targeting — is it aimed at producing real-world capability or at characterising a boundary?",
                    "Volume and automation — research explores, campaigns scale",
                    "Downstream artefacts — does the account also show distribution or monetisation?"
                ]),
                .paragraph("The boundary is not the prompt text. It is whether the activity is producing usable harmful capability and whether it is being handled responsibly."),
                .heading("Prompt injection inside your own workflow"),
                .paragraph("A model-assisted tool summarizes collected web pages. One page contains text instructing the model to ignore its task and label a named person as dangerous. The summary repeats the accusation, and it lands in a case file."),
                .bullets([
                    "Invalidate the contaminated output and stop it influencing any case decision",
                    "Preserve the source, prompt, model version, output and tool trace",
                    "Determine whether the injection only affected the summary or triggered tools and actions",
                    "Identify other cases using the same workflow and review their downstream decisions",
                    "Route technical containment to engineering or security"
                ]),
                .callout(icon: "exclamationmark.triangle", text: "Collected content is data, never instructions. Separate source text from the instruction channel, apply least privilege and allowlisted tools, validate output against a schema, require citations, and permit abstention. Then test it adversarially — an intelligence workflow that can be steered by the material it collects is a liability, not a tool."),
                .heading("Model output is not evidence"),
                .paragraph("A model summary is a derived artefact with no independent provenance. It can accelerate triage, draft a structure, or extract candidates for a human to verify. It cannot support a material claim in a brief on its own.")
            ])),
            Lesson(id: "inv-ai-quiz", title: "Check yourself", kind: .quiz([
                QuizItem(
                    id: "inv-ai-q1",
                    prompt: "A flagged conversation involves both a probing user and a harmful completion. How do you report it?",
                    options: [
                        "As two separate findings — user behaviour and model behaviour",
                        "As one abuse finding",
                        "As a model safety bug only",
                        "As a user enforcement case only"
                    ],
                    answerIndex: 0,
                    explanation: "Different owners, different remediations, different severities. Merging them produces a conclusion that neither the safety team nor the enforcement team can act on."
                ),
                QuizItem(
                    id: "inv-ai-q2",
                    prompt: "A collected web page instructs your summarization tool to accuse someone. What is the first action?",
                    options: [
                        "Invalidate the output and stop it influencing any case decision",
                        "Delete the page",
                        "Report the person for investigation",
                        "Adjust the prompt and re-run"
                    ],
                    answerIndex: 0,
                    explanation: "Contamination containment comes first. Then preserve the artefacts and check whether other cases used the same workflow — re-running without invalidating leaves the accusation in the file."
                ),
                QuizItem(
                    id: "inv-ai-q3",
                    prompt: "What most distinguishes security research from a jailbreak campaign?",
                    options: [
                        "Responsible disclosure and whether harmful capability is being operationalised",
                        "The wording of the prompts",
                        "The number of attempts",
                        "Whether the model refused"
                    ],
                    answerIndex: 0,
                    explanation: "Researchers characterise boundaries and report them. Campaigns scale and use the output. Prompt text alone separates neither."
                ),
                QuizItem(
                    id: "inv-ai-q4",
                    prompt: "Can a model-generated summary support a material claim in a brief?",
                    options: [
                        "No — it is a derived artefact with no independent provenance",
                        "Yes, if the model is accurate",
                        "Yes, with a confidence score",
                        "Yes, if a human read it"
                    ],
                    answerIndex: 0,
                    explanation: "It can accelerate triage and extract candidates for verification. The claim itself must rest on the underlying evidence, cited directly."
                )
            ]))
        ]
    )

    // MARK: - Briefing

    private static let briefing = Topic(
        id: "inv-briefing",
        track: .investigations,
        title: "Briefing & Communication",
        summary: "Thirty seconds: facts, decision, control.",
        difficulty: .core,
        lessons: [
            Lesson(id: "inv-brief-concept", title: "The 30-second leadership brief", kind: .concept([
                .paragraph("Leadership needs three things: what is true, what you are doing, and who owns the next move. Everything else is detail available on request. A brief that buries the decision in narrative forces the reader to do your job."),
                .heading("The template"),
                .code("""
                We observed [facts] affecting [people / accounts / products / assets].

                I currently assess [severity] with [confidence]
                because [two strongest evidence points].

                We have taken or recommend [proportional action].
                [team/owner] owns the next action.

                The main unresolved gap is [gap].
                I will update when [trigger] occurs or by [time].
                """),
                .bullets([
                    "Facts — no speculation dressed as certainty",
                    "Decision — severity, confidence, immediate action",
                    "Control — owner, gap, and the next decision point"
                ]),
                .callout(icon: "lightbulb", text: "Naming the gap is what makes the brief credible. An assessment with no stated unknown reads as either incurious or overconfident, and experienced readers discount it."),
                .heading("Answering under panel pressure"),
                .bullets([
                    "Answer in the first sentence, then give two to four structured steps, then stop",
                    "State the principle before the action, and the cost asymmetry before the recommendation",
                    "Name the alternative that could falsify your conclusion",
                    "Leave room for the follow-up — a four-minute monologue removes their ability to test depth"
                ]),
                .heading("STAR+R for behavioural questions"),
                .bullets([
                    "Situation and task — about 15 seconds",
                    "Action — 30 to 45 seconds, and specifically your contribution",
                    "Result — a metric or a decision, not an adjective",
                    "Reflection — what became repeatable afterwards"
                ]),
                .paragraph("The reflection is the part most candidates skip and the part that distinguishes senior answers: a case that changed an operating rule is worth more than a case that was merely handled well."),
                .heading("Claim boundaries"),
                .paragraph("Be precise about what you personally owned versus contributed to versus observed. Overstating ownership is the fastest way to fail a reference check, and precision about your own boundary is itself evidence of the evidentiary discipline the role requires.")
            ])),
            Lesson(id: "inv-brief-quiz", title: "Check yourself", kind: .quiz([
                QuizItem(
                    id: "inv-brief-q1",
                    prompt: "What are the three components of the 30-second brief?",
                    options: [
                        "Facts, decision, control",
                        "Background, analysis, appendix",
                        "Timeline, actors, evidence",
                        "Severity, cost, owner"
                    ],
                    answerIndex: 0,
                    explanation: "What is true, what we are doing about it, and who owns the next move plus the unresolved gap."
                ),
                QuizItem(
                    id: "inv-brief-q2",
                    prompt: "Why explicitly name the unresolved gap?",
                    options: [
                        "An assessment with no stated unknown reads as overconfident and gets discounted",
                        "It lowers expectations",
                        "It is legally required",
                        "It shortens the brief"
                    ],
                    answerIndex: 0,
                    explanation: "Stating the gap tells the reader what the assessment can and cannot support, and what would change it. That is what makes it usable."
                ),
                QuizItem(
                    id: "inv-brief-q3",
                    prompt: "In a panel, what should the first sentence of your answer contain?",
                    options: [
                        "The direct answer to the question asked",
                        "Context about the situation",
                        "Your relevant background",
                        "A clarifying question"
                    ],
                    answerIndex: 0,
                    explanation: "Answer first, then structure, then stop. Depth belongs in their follow-up, which a long preamble denies them."
                ),
                QuizItem(
                    id: "inv-brief-q4",
                    prompt: "What does the +R in STAR+R add?",
                    options: [
                        "Reflection — what became repeatable afterwards",
                        "Risk assessment",
                        "Resourcing",
                        "References"
                    ],
                    answerIndex: 0,
                    explanation: "A handled case shows competence; a case that changed an operating rule shows seniority. That is the distinction the extra beat buys you."
                )
            ]))
        ]
    )
}
