//
//  SystemDesignCurriculum.swift
//  DSAConqueror
//
//  The system design track. Case studies are decision-driven rather than
//  narrative: you pick an approach and get the critique, because the interview
//  tests judgement under trade-offs, not recall of an architecture diagram.
//

import Foundation

enum SystemDesignCurriculum {

    static let topics: [Topic] = [
        fundamentals,
        estimation,
        caching,
        databases,
        consistency,
        asyncWork,
        urlShortener,
        rateLimiter,
        newsFeed
    ]

    // MARK: - Fundamentals

    private static let fundamentals = Topic(
        id: "sd-fundamentals",
        track: .systemDesign,
        title: "Scaling Fundamentals",
        summary: "Stateless services, load balancing, and where bottlenecks actually appear.",
        difficulty: .foundation,
        lessons: [
            Lesson(id: "sd-fundamentals-concept", title: "Vertical, horizontal, and stateless", kind: .concept([
                .paragraph("Scaling up means a bigger machine — simple, and it buys real time, but there is a ceiling and a single point of failure. Scaling out means more machines, which has no ceiling but forces you to solve coordination."),
                .heading("Stateless is the enabler"),
                .paragraph("Horizontal scaling only works if any server can handle any request. The moment a server holds session state in memory, you need sticky sessions, and a server dying takes user sessions with it. Push state into a shared store (Redis, the database, or a signed token) and servers become interchangeable and disposable."),
                .callout(icon: "lightbulb", text: "\"Make the web tier stateless and move sessions to Redis\" is one of the highest-value sentences in a system design interview. It unlocks load balancing, autoscaling, and zero-downtime deploys in one move."),
                .heading("The usual order of bottlenecks"),
                .bullets([
                    "The database goes first, almost always — reads before writes",
                    "Then whatever holds shared mutable state",
                    "Then network bandwidth on large payloads",
                    "The application tier last, because it is the easiest to clone"
                ]),
                .heading("Load balancing"),
                .bullets([
                    "Round robin — even distribution, ignores actual load",
                    "Least connections — better when request durations vary widely",
                    "Consistent hashing — same key lands on the same node, essential for caches",
                    "Health checks — the part people forget; a balancer must stop sending traffic to a sick node"
                ]),
                .heading("A layered starting point"),
                .bullets([
                    "Client → CDN for static assets",
                    "→ Load balancer",
                    "→ Stateless application servers",
                    "→ Cache layer",
                    "→ Primary database with read replicas",
                    "→ Async workers behind a queue for anything slow"
                ]),
                .paragraph("Start there, then justify every deviation from it. Interviewers respond far better to a simple design you can defend than a complex one you cannot.")
            ])),
            Lesson(id: "sd-fundamentals-quiz", title: "Check yourself", kind: .quiz([
                QuizItem(
                    id: "sd-fundamentals-q1",
                    prompt: "What most directly blocks horizontal scaling of a web tier?",
                    options: [
                        "Session state held in each server's memory",
                        "Using a relational database",
                        "Serving static assets",
                        "Having more than one region"
                    ],
                    answerIndex: 0,
                    explanation: "In-memory sessions tie a user to one machine, forcing sticky routing and losing sessions when a node dies. Externalising state makes servers interchangeable."
                ),
                QuizItem(
                    id: "sd-fundamentals-q2",
                    prompt: "Which component almost always becomes the first bottleneck?",
                    options: ["The database", "The load balancer", "The CDN", "The application servers"],
                    answerIndex: 0,
                    explanation: "App servers clone trivially; the database holds shared mutable state and is the hardest layer to scale, so pressure lands there first."
                ),
                QuizItem(
                    id: "sd-fundamentals-q3",
                    prompt: "Why does a cache layer usually want consistent hashing rather than round robin?",
                    options: [
                        "So a key keeps landing on the node that already has it cached",
                        "Because it distributes load more evenly",
                        "Because it is faster to compute",
                        "To support more nodes"
                    ],
                    answerIndex: 0,
                    explanation: "Round robin would scatter a key across every node, multiplying misses and duplicating data. Consistent hashing also limits how many keys move when a node joins or leaves."
                ),
                QuizItem(
                    id: "sd-fundamentals-q4",
                    prompt: "What is the main argument for vertical scaling first?",
                    options: [
                        "It avoids distributed-systems complexity entirely",
                        "It is always cheaper",
                        "It gives unlimited headroom",
                        "It improves fault tolerance"
                    ],
                    answerIndex: 0,
                    explanation: "A bigger box needs no consensus, no partitioning, no rebalancing. It has a hard ceiling and no redundancy, but buying simplicity while traffic is modest is a legitimate engineering call."
                )
            ]))
        ]
    )

    // MARK: - Estimation

    private static let estimation = Topic(
        id: "sd-estimation",
        track: .systemDesign,
        title: "Back-of-the-Envelope",
        summary: "Capacity numbers you can derive under pressure.",
        difficulty: .foundation,
        lessons: [
            Lesson(id: "sd-estimation-concept", title: "The numbers worth memorising", kind: .concept([
                .paragraph("Interviewers are not checking arithmetic. They are checking that you reason about scale before designing for it — a system serving 100 requests per second and one serving 100,000 are different systems."),
                .heading("Latency, roughly"),
                .complexity([
                    ComplexityRow("L1 cache reference", time: "~1 ns", space: "—"),
                    ComplexityRow("Main memory reference", time: "~100 ns", space: "—"),
                    ComplexityRow("SSD random read", time: "~100 µs", space: "—"),
                    ComplexityRow("Round trip in a datacentre", time: "~0.5 ms", space: "—"),
                    ComplexityRow("Disk seek (spinning)", time: "~10 ms", space: "—"),
                    ComplexityRow("Round trip across continents", time: "~150 ms", space: "—")
                ]),
                .paragraph("The one that matters: memory is roughly a thousand times faster than SSD, and a cross-continent round trip is a hundred thousand times slower than memory. That gap is why caches and CDNs exist."),
                .heading("Handy conversions"),
                .bullets([
                    "1 million seconds ≈ 11.6 days; 1 day ≈ 86,400 s ≈ 10⁵ s",
                    "1 million requests/day ≈ 12 requests/second",
                    "Peak traffic is commonly 2–3× the daily average",
                    "1 KB × 1 million = 1 GB; 1 KB × 1 billion = 1 TB"
                ]),
                .heading("The routine"),
                .bullets([
                    "Daily active users → requests per user per day → requests/second",
                    "Multiply by a peak factor",
                    "Bytes per request → bandwidth",
                    "Bytes per record × retention → storage",
                    "Round hard, and say you are rounding"
                ]),
                .callout(icon: "lightbulb", text: "Round to powers of ten and state your assumptions out loud. \"Call it 100 million users, 10 requests each per day, so 10⁹ a day, so roughly 12,000 per second\" earns full credit — an exact figure from an unstated assumption does not.")
            ])),
            Lesson(id: "sd-estimation-drills", title: "Run the numbers", kind: .estimation([
                EstimationDrill(
                    id: "sd-est-1",
                    prompt: "A service has 100 million daily active users, each making 10 requests a day. What is the average requests per second?",
                    unit: "requests/second",
                    answer: 11_574,
                    working: "10⁸ users × 10 = 10⁹ requests/day. A day is ~86,400 s ≈ 10⁵ s. 10⁹ ÷ 86,400 ≈ 11,600/s. In an interview, \"call it 12k/s\" is the right level of precision."
                ),
                EstimationDrill(
                    id: "sd-est-2",
                    prompt: "Same service, and peak traffic is 3× the average. What peak QPS must you design for?",
                    unit: "requests/second",
                    answer: 34_722,
                    working: "11,600/s × 3 ≈ 35,000/s. Always size for peak, not average — a system that only survives the mean is down every evening."
                ),
                EstimationDrill(
                    id: "sd-est-3",
                    prompt: "Each tweet-like post is about 300 bytes and you store 500 million per day. How many GB of new storage per day?",
                    unit: "GB/day",
                    answer: 150,
                    working: "5×10⁸ × 300 B = 1.5×10¹¹ B = 150 GB/day. Over a year that is ~55 TB before replication — multiply by your replication factor for the real figure."
                ),
                EstimationDrill(
                    id: "sd-est-4",
                    prompt: "A photo service serves 10,000 images per second, averaging 200 KB each. What egress bandwidth is needed?",
                    unit: "Gbps",
                    answer: 16,
                    working: "10⁴ × 200 KB = 2×10⁹ B/s = 2 GB/s. Bytes to bits is ×8, so ~16 Gbps. This is the number that justifies a CDN."
                ),
                EstimationDrill(
                    id: "sd-est-5",
                    prompt: "You cache 20 million entries of roughly 1 KB each. How much RAM, in GB?",
                    unit: "GB",
                    answer: 20,
                    working: "2×10⁷ × 10³ B = 2×10¹⁰ B = 20 GB. That fits on a single large cache node — worth knowing before proposing a distributed cache."
                ),
                EstimationDrill(
                    id: "sd-est-6",
                    prompt: "A URL shortener must encode 100 billion distinct URLs using base62 characters. How many characters minimum?",
                    unit: "characters",
                    answer: 7,
                    toleranceFactor: 1.2,
                    working: "62⁶ ≈ 5.7×10¹⁰, just short of 10¹¹. 62⁷ ≈ 3.5×10¹² — comfortably enough. So 7 characters."
                )
            ])),
            Lesson(id: "sd-estimation-quiz", title: "Check yourself", kind: .quiz([
                QuizItem(
                    id: "sd-estimation-q1",
                    prompt: "Roughly how many seconds are in a day, to the nearest power of ten?",
                    options: ["10⁵", "10⁴", "10⁶", "10³"],
                    answerIndex: 0,
                    explanation: "86,400 ≈ 10⁵. Rounding here turns \"requests per day ÷ seconds per day\" into arithmetic you can do out loud."
                ),
                QuizItem(
                    id: "sd-estimation-q2",
                    prompt: "Why size for peak rather than average traffic?",
                    options: [
                        "Average capacity fails during every daily peak",
                        "Peak is easier to calculate",
                        "Averages are unreliable",
                        "Cloud billing is based on peak"
                    ],
                    answerIndex: 0,
                    explanation: "Traffic is not flat. Provisioning at the mean means the system is under-provisioned during the busiest hours, which is exactly when it matters."
                ),
                QuizItem(
                    id: "sd-estimation-q3",
                    prompt: "Roughly how much slower is an SSD random read than a main-memory reference?",
                    options: ["~1,000×", "~10×", "~100,000×", "~10,000,000×"],
                    answerIndex: 0,
                    explanation: "~100 ns versus ~100 µs is three orders of magnitude — the entire justification for an in-memory cache layer."
                )
            ]))
        ]
    )

    // MARK: - Caching

    private static let caching = Topic(
        id: "sd-caching",
        track: .systemDesign,
        title: "Caching",
        summary: "The biggest single win, and the invalidation problem it brings.",
        difficulty: .core,
        lessons: [
            Lesson(id: "sd-caching-concept", title: "Strategies and their failure modes", kind: .concept([
                .paragraph("Caching is usually the highest-leverage change available: it converts a millisecond-scale database read into a microsecond-scale memory read. The cost is a second copy of the truth, which can now be wrong."),
                .heading("Read strategies"),
                .bullets([
                    "Cache-aside — app checks cache, misses, reads the database, populates. Most common, and the cache can be down without taking the system with it",
                    "Read-through — the cache itself loads on a miss; simpler callers, more coupling",
                    "Refresh-ahead — refresh hot keys before they expire, at the cost of wasted work on cold ones"
                ]),
                .heading("Write strategies"),
                .bullets([
                    "Write-through — write cache and database together. Consistent, slower writes",
                    "Write-behind — write cache, flush to the database asynchronously. Fast, and loses data if the node dies",
                    "Write-around — write only the database, let reads populate. Avoids polluting the cache with write-once data"
                ]),
                .heading("Eviction"),
                .paragraph("LRU is the default for good reason: recency predicts reuse well. LFU suits stable popularity distributions. TTL is not really eviction — it is a correctness bound on staleness, and almost every cached entry should have one."),
                .callout(icon: "exclamationmark.triangle", text: "Cache stampede: a popular key expires and a thousand requests miss simultaneously, all hitting the database at once. Fix with a short lock on repopulation, staggered TTLs, or serving stale while one worker refreshes."),
                .heading("Where caches live"),
                .bullets([
                    "Browser — free, but you cannot invalidate it",
                    "CDN — static assets and edge-cacheable responses",
                    "Application in-process — fastest, but each instance has its own copy",
                    "Distributed (Redis, Memcached) — shared, invalidates cleanly, one network hop away",
                    "Database buffer pool — already working before you add anything"
                ])
            ])),
            Lesson(id: "sd-caching-quiz", title: "Check yourself", kind: .quiz([
                QuizItem(
                    id: "sd-caching-q1",
                    prompt: "A popular key expires and thousands of requests hit the database at once. What is this and how is it addressed?",
                    options: [
                        "Cache stampede — lock repopulation or stagger TTLs",
                        "Cache poisoning — validate inputs",
                        "Thrashing — increase cache size",
                        "A cold start — pre-warm the cache"
                    ],
                    answerIndex: 0,
                    explanation: "A single expiry converts into a thundering herd. Letting one request repopulate while others wait or serve stale keeps the load bounded."
                ),
                QuizItem(
                    id: "sd-caching-q2",
                    prompt: "Which write strategy risks losing data on node failure?",
                    options: ["Write-behind", "Write-through", "Write-around", "Cache-aside"],
                    answerIndex: 0,
                    explanation: "Write-behind acknowledges before the database has the data, so anything still buffered dies with the node. It is the fastest and the least durable."
                ),
                QuizItem(
                    id: "sd-caching-q3",
                    prompt: "Main advantage of cache-aside over read-through?",
                    options: [
                        "The system still works when the cache is down",
                        "It is always faster",
                        "It guarantees consistency",
                        "It requires no application changes"
                    ],
                    answerIndex: 0,
                    explanation: "The application owns the fallback path, so a cache outage degrades performance instead of causing an outage."
                ),
                QuizItem(
                    id: "sd-caching-q4",
                    prompt: "Why does nearly every cache entry deserve a TTL?",
                    options: [
                        "It bounds how stale data can ever get",
                        "It reduces memory usage",
                        "It improves the hit rate",
                        "It is required by Redis"
                    ],
                    answerIndex: 0,
                    explanation: "Explicit invalidation gets missed eventually. A TTL is the backstop that guarantees wrongness is temporary rather than permanent."
                )
            ]))
        ]
    )

    // MARK: - Databases

    private static let databases = Topic(
        id: "sd-databases",
        track: .systemDesign,
        title: "Databases at Scale",
        summary: "Indexing, replication, sharding, and when to pick which store.",
        difficulty: .core,
        lessons: [
            Lesson(id: "sd-databases-concept", title: "Replicate before you shard", kind: .concept([
                .paragraph("Scale the database in this order: index properly, add read replicas, add a cache, then shard. Sharding is the most expensive step operationally and should be the last one, not the first thing you reach for in an interview."),
                .heading("Indexing"),
                .paragraph("An index is a sorted structure — usually a B-tree — that converts a full table scan into a logarithmic lookup. The cost is slower writes and more storage, since every index must be maintained on write. Indexing every column is a real anti-pattern."),
                .heading("Replication"),
                .bullets([
                    "Primary–replica — writes to one node, reads from many. Solves read scaling, not write scaling",
                    "Replication lag is the catch: a user can write and then read a stale replica that has not caught up",
                    "The fix is read-your-writes routing — send a user's reads to the primary briefly after they write",
                    "Multi-primary allows writes anywhere, and buys write conflicts you must resolve"
                ]),
                .heading("Sharding"),
                .bullets([
                    "By hash of key — even distribution, but range queries must hit every shard",
                    "By range — range queries stay local, but hot ranges create hot shards",
                    "By tenant or geography — natural isolation when the domain allows it"
                ]),
                .callout(icon: "exclamationmark.triangle", text: "Sharding costs you cross-shard joins, distributed transactions, and rebalancing. Choosing a shard key that later turns out to be skewed is one of the most expensive mistakes in the design — say the key out loud and defend it."),
                .heading("SQL or NoSQL"),
                .bullets([
                    "Relational — transactions, joins, strong schema, well-understood. The right default",
                    "Document — flexible schema, denormalised reads, weak cross-document guarantees",
                    "Key-value — extreme throughput at the price of query expressiveness",
                    "Wide-column — huge write volumes with known access patterns",
                    "Time-series / search — specialised engines for genuinely specialised shapes"
                ]),
                .paragraph("\"Relational until something forces me off it, and here is what would force me\" is a stronger answer than reaching for NoSQL because the system is large.")
            ])),
            Lesson(id: "sd-databases-quiz", title: "Check yourself", kind: .quiz([
                QuizItem(
                    id: "sd-databases-q1",
                    prompt: "A user updates their profile, reloads, and sees the old value. What happened?",
                    options: [
                        "The read hit a replica that had not caught up",
                        "The write failed silently",
                        "The cache was not invalidated",
                        "The shard key was wrong"
                    ],
                    answerIndex: 0,
                    explanation: "Classic replication lag. Route a user's reads to the primary for a short window after their write — read-your-writes consistency."
                ),
                QuizItem(
                    id: "sd-databases-q2",
                    prompt: "What does read-replica scaling NOT solve?",
                    options: [
                        "Write throughput",
                        "Read throughput",
                        "Read availability",
                        "Geographic read latency"
                    ],
                    answerIndex: 0,
                    explanation: "Every write still lands on the single primary. Scaling writes means sharding or a different storage model."
                ),
                QuizItem(
                    id: "sd-databases-q3",
                    prompt: "Main downside of sharding by hash of the key?",
                    options: [
                        "Range queries must contact every shard",
                        "Data is distributed unevenly",
                        "It cannot support more than 10 shards",
                        "Writes become slower"
                    ],
                    answerIndex: 0,
                    explanation: "Hashing deliberately destroys locality — great for spreading load, bad for \"give me everything between X and Y\"."
                ),
                QuizItem(
                    id: "sd-databases-q4",
                    prompt: "Why not add an index to every column?",
                    options: [
                        "Every index slows writes and consumes storage",
                        "Databases limit you to one index",
                        "Indexes only help primary keys",
                        "It would make reads slower"
                    ],
                    answerIndex: 0,
                    explanation: "Each write must update every affected index. On a write-heavy table, over-indexing can cost more than the reads it saves."
                )
            ]))
        ]
    )

    // MARK: - Consistency

    private static let consistency = Topic(
        id: "sd-consistency",
        track: .systemDesign,
        title: "CAP & Consistency",
        summary: "What you actually give up when the network splits.",
        difficulty: .advanced,
        lessons: [
            Lesson(id: "sd-consistency-concept", title: "Reading CAP correctly", kind: .concept([
                .paragraph("CAP is widely misquoted as \"pick two of three\". Partitions are not a choice — networks fail. The real statement is narrower: when a partition occurs, you must choose between consistency and availability."),
                .bullets([
                    "CP — refuse requests you cannot serve correctly. Payments, inventory, bookings",
                    "AP — keep serving, reconcile later. Feeds, likes, presence, analytics"
                ]),
                .paragraph("The rest of the time, when the network is healthy, you get both — which is why PACELC extends CAP: else, the trade is latency versus consistency."),
                .heading("The consistency ladder"),
                .bullets([
                    "Strong — every read sees the latest write. Needs coordination, costs latency",
                    "Read-your-writes — you always see your own changes; others may lag",
                    "Monotonic reads — you never see time move backwards",
                    "Eventual — replicas converge if writes stop. Cheapest and often sufficient"
                ]),
                .callout(icon: "lightbulb", text: "Pick consistency per feature, not per system. One product can hold balances under strong consistency and like-counts under eventual — naming that split is what a senior answer sounds like."),
                .heading("Idempotency"),
                .paragraph("Distributed systems retry. If a client cannot tell a lost response from a failed request, it will send again — so any operation that changes state needs an idempotency key, or you will double-charge someone."),
                .heading("Consensus, briefly"),
                .paragraph("Raft and Paxos let a cluster agree on an ordered log despite failures, which is how leader election and strongly consistent stores work. You do not need to implement one; you do need to know that agreement costs a round trip to a quorum, and that this is the latency you are buying.")
            ])),
            Lesson(id: "sd-consistency-quiz", title: "Check yourself", kind: .quiz([
                QuizItem(
                    id: "sd-consistency-q1",
                    prompt: "What is the most accurate reading of CAP?",
                    options: [
                        "During a partition, choose consistency or availability",
                        "Choose any two of consistency, availability, partition tolerance",
                        "Distributed systems cannot be consistent",
                        "Availability always beats consistency"
                    ],
                    answerIndex: 0,
                    explanation: "Partition tolerance is not optional for anything running on a real network, so the trade only bites during a partition."
                ),
                QuizItem(
                    id: "sd-consistency-q2",
                    prompt: "Which feature most demands strong consistency?",
                    options: [
                        "Deducting from an account balance",
                        "A like counter on a post",
                        "A trending topics list",
                        "Profile view counts"
                    ],
                    answerIndex: 0,
                    explanation: "Money must never be double-spent. A like count that lags a few seconds harms nobody — different guarantees for different features."
                ),
                QuizItem(
                    id: "sd-consistency-q3",
                    prompt: "Why do state-changing endpoints need idempotency keys?",
                    options: [
                        "Clients retry, and a retry must not apply the change twice",
                        "They make requests faster",
                        "They are required by HTTP",
                        "They replace authentication"
                    ],
                    answerIndex: 0,
                    explanation: "A client that loses the response cannot tell success from failure and will retry. The key lets the server recognise the repeat and return the original result."
                ),
                QuizItem(
                    id: "sd-consistency-q4",
                    prompt: "What does PACELC add to CAP?",
                    options: [
                        "That without a partition you still trade latency against consistency",
                        "That partitions can be avoided",
                        "That availability is always preferable",
                        "That consensus is impossible"
                    ],
                    answerIndex: 0,
                    explanation: "Even on a healthy network, stronger guarantees need more coordination and therefore more latency — the trade never fully disappears."
                )
            ]))
        ]
    )

    // MARK: - Async work

    private static let asyncWork = Topic(
        id: "sd-async",
        track: .systemDesign,
        title: "Queues & Async Work",
        summary: "Decouple slow work and absorb bursts.",
        difficulty: .core,
        lessons: [
            Lesson(id: "sd-async-concept", title: "Anything slow goes on a queue", kind: .concept([
                .paragraph("If a request does work the user does not need to wait for — sending email, encoding video, rebuilding a feed, calling a third party — do it asynchronously. The user gets a fast response and the slow work gets retried properly when it fails."),
                .heading("What a queue buys"),
                .bullets([
                    "Decoupling — producer and consumer scale and fail independently",
                    "Burst absorption — the queue grows instead of the system falling over",
                    "Retries with backoff, and a dead-letter queue for what keeps failing",
                    "Levelling — expensive work runs at a rate the workers can sustain"
                ]),
                .heading("Delivery semantics"),
                .bullets([
                    "At-most-once — may lose messages; fine for metrics",
                    "At-least-once — may duplicate; the usual default, so consumers must be idempotent",
                    "Exactly-once — mostly a marketing claim. What actually exists is at-least-once plus deduplication at the consumer"
                ]),
                .callout(icon: "exclamationmark.triangle", text: "Assume duplicates. Any consumer that charges a card, sends a message, or increments a counter needs a dedupe key — this is the single most common async design mistake."),
                .heading("Queue or log"),
                .paragraph("A traditional queue (SQS, RabbitMQ) deletes a message once consumed — good for work distribution. A log (Kafka) keeps an ordered, replayable record that many independent consumers read at their own offsets — good for event streams, analytics, and rebuilding state after a bug."),
                .heading("Watch the depth"),
                .paragraph("Queue depth is the single best health metric in an async system. Steady is fine; growing without bound means consumers cannot keep up and the user-visible symptom — stale data — is still minutes away. Alert on the trend, not the absolute number.")
            ])),
            Lesson(id: "sd-async-quiz", title: "Check yourself", kind: .quiz([
                QuizItem(
                    id: "sd-async-q1",
                    prompt: "Your queue guarantees at-least-once delivery. What must consumers be?",
                    options: [
                        "Idempotent — reprocessing a message must be harmless",
                        "Single-threaded",
                        "Stateless",
                        "Faster than producers"
                    ],
                    answerIndex: 0,
                    explanation: "At-least-once means duplicates will happen. Idempotent handling is what makes that safe instead of a double charge."
                ),
                QuizItem(
                    id: "sd-async-q2",
                    prompt: "Steadily growing queue depth indicates what?",
                    options: [
                        "Consumers cannot keep up with producers",
                        "The queue is working as intended",
                        "Messages are being lost",
                        "Producers have stopped"
                    ],
                    answerIndex: 0,
                    explanation: "Unbounded growth means the arrival rate exceeds the drain rate. Left alone it becomes stale data, then memory pressure, then failure."
                ),
                QuizItem(
                    id: "sd-async-q3",
                    prompt: "When is a log (Kafka) a better fit than a work queue?",
                    options: [
                        "Several independent consumers need the same replayable events",
                        "Messages must be deleted after processing",
                        "There is only one consumer",
                        "Ordering does not matter"
                    ],
                    answerIndex: 0,
                    explanation: "A retained, ordered log lets each consumer track its own offset and replay history — impossible once a queue has deleted the message."
                ),
                QuizItem(
                    id: "sd-async-q4",
                    prompt: "What is a dead-letter queue for?",
                    options: [
                        "Isolating messages that keep failing so they stop blocking the queue",
                        "Storing successfully processed messages",
                        "Prioritising urgent messages",
                        "Backing up the primary queue"
                    ],
                    answerIndex: 0,
                    explanation: "Without one, a permanently bad message is retried forever and can stall everything behind it. The DLQ parks it for inspection."
                )
            ]))
        ]
    )

    // MARK: - Case study: URL shortener

    private static let urlShortener = Topic(
        id: "sd-case-url-shortener",
        track: .systemDesign,
        title: "Design a URL Shortener",
        summary: "The classic warm-up. Read-heavy, simple core, interesting details.",
        difficulty: .core,
        lessons: [
            Lesson(id: "sd-case-url-shortener-case", title: "Work the design", kind: .caseStudy(CaseStudy(
                scenario: "Design a URL shortening service: users submit a long URL and get a short one back; visiting the short link redirects them.",
                functionalRequirements: [
                    "Create a short link for a given URL",
                    "Redirect a short link to its original URL",
                    "Optional custom aliases and expiry",
                    "Basic click analytics"
                ],
                constraints: [
                    "100 million new links per day",
                    "Read:write ratio around 100:1",
                    "Redirects should feel instant — under 100 ms",
                    "Links must not be guessable in sequence"
                ],
                decisions: [
                    DesignDecision(
                        id: "sd-url-d1",
                        title: "Generating the key",
                        prompt: "How do you produce the short key for each URL?",
                        options: [
                            DesignOption(
                                label: "Base62-encode a unique ID from a distributed counter or ID service",
                                isSound: true,
                                critique: "Collision-free by construction and short. Sequential IDs are guessable, so encode with a per-deployment offset or scramble — worth mentioning before the interviewer does."
                            ),
                            DesignOption(
                                label: "Hash the URL (MD5/SHA) and take the first 7 characters",
                                isSound: true,
                                critique: "Workable and naturally deduplicates identical URLs, but truncation creates collisions you must detect and resolve — usually by rehashing with a salt. Be ready to explain the birthday-bound maths."
                            ),
                            DesignOption(
                                label: "Random 7-character string, retry on collision",
                                isSound: true,
                                critique: "Simple and unguessable. Needs a uniqueness check per insert, and retry rates climb as the keyspace fills — fine at 62⁷, not forever."
                            ),
                            DesignOption(
                                label: "Auto-increment integer used directly as the path",
                                isSound: false,
                                critique: "Trivially enumerable — anyone can walk every link in the system, exposing private URLs. It also leaks your total volume to competitors."
                            )
                        ],
                        takeaway: "Any collision-free short encoding works. What separates answers is whether you notice that sequential keys are an enumeration and privacy problem."
                    ),
                    DesignDecision(
                        id: "sd-url-d2",
                        title: "Choosing the store",
                        prompt: "The access pattern is 'look up one key, get one value', at very high read volume. What do you store it in?",
                        options: [
                            DesignOption(
                                label: "Key-value store with a cache in front",
                                isSound: true,
                                critique: "Matches the access pattern exactly. The mapping is immutable once written, which makes it about as cache-friendly as data gets — a very high hit rate is realistic."
                            ),
                            DesignOption(
                                label: "Relational database, sharded by key hash, with a cache",
                                isSound: true,
                                critique: "Perfectly reasonable. You get transactions for custom-alias uniqueness, and the shard key is obvious. Slightly more machinery than the workload strictly needs."
                            ),
                            DesignOption(
                                label: "Single relational instance, no cache",
                                isSound: false,
                                critique: "At a 100:1 read ratio and this volume, one instance is the bottleneck and the single point of failure. Redirects would blow well past the 100 ms budget."
                            ),
                            DesignOption(
                                label: "Store mappings in a search index",
                                isSound: false,
                                critique: "A search engine is built for ranked full-text matching, not exact key lookup. You would pay for inverted-index machinery you never use, with worse point-read latency."
                            )
                        ],
                        takeaway: "Let the access pattern pick the store. Exact-key lookup at high read volume is the definition of a cached key-value workload."
                    ),
                    DesignDecision(
                        id: "sd-url-d3",
                        title: "Recording analytics",
                        prompt: "You want click counts, but the redirect must stay fast. How do you record them?",
                        options: [
                            DesignOption(
                                label: "Emit an event to a queue and aggregate asynchronously",
                                isSound: true,
                                critique: "Keeps the redirect on its fast path and absorbs bursts. Counts lag by seconds, which nobody minds for analytics."
                            ),
                            DesignOption(
                                label: "Increment a counter in the cache, flush to the database periodically",
                                isSound: true,
                                critique: "Very fast and simple. You accept losing the last few seconds of counts if a cache node dies — an easy trade to defend for analytics."
                            ),
                            DesignOption(
                                label: "Synchronously increment a database counter on every redirect",
                                isSound: false,
                                critique: "Turns every read into a write, puts a hot row under contention, and adds database latency to the one thing that had to stay fast."
                            )
                        ],
                        takeaway: "Never put non-essential work on the critical path. Analytics tolerate delay and loss; the redirect tolerates neither."
                    ),
                    DesignDecision(
                        id: "sd-url-d4",
                        title: "Which redirect status",
                        prompt: "301 permanent or 302 found for the redirect itself?",
                        options: [
                            DesignOption(
                                label: "302 — the browser keeps asking you, so analytics stay accurate",
                                isSound: true,
                                critique: "The right default when click tracking matters, and it leaves you able to change or expire the target later."
                            ),
                            DesignOption(
                                label: "301 — browsers cache it, cutting load on your service",
                                isSound: true,
                                critique: "Genuinely reduces traffic and latency, but the browser stops telling you about clicks and you cannot reliably retarget or expire the link."
                            ),
                            DesignOption(
                                label: "200 with an HTML meta refresh",
                                isSound: false,
                                critique: "Slower, worse for SEO and accessibility, and breaks non-browser clients. There is no case for it over a real redirect."
                            )
                        ],
                        takeaway: "This looks like trivia but it is a real trade: 301 buys performance, 302 buys observability and control. Interviewers want you to name the trade, not recite a number."
                    )
                ],
                referenceArchitecture: [
                    "Client → CDN / load balancer",
                    "→ Stateless write service: generate key, persist mapping",
                    "→ Stateless read service: cache lookup, fall back to store",
                    "Cache (Redis) holding hot key → URL mappings",
                    "Key-value store, sharded by key hash, replicated",
                    "Click events → queue → aggregation workers → analytics store"
                ]
            ))),
            Lesson(id: "sd-case-url-shortener-quiz", title: "Check yourself", kind: .quiz([
                QuizItem(
                    id: "sd-url-q1",
                    prompt: "Why avoid sequential integers as the public short key?",
                    options: [
                        "Anyone can enumerate every link in the system",
                        "They are too long",
                        "They cannot be encoded in base62",
                        "They collide too often"
                    ],
                    answerIndex: 0,
                    explanation: "Guessable keys expose private URLs and leak your volume. Encode with an offset, scramble, or use random keys."
                ),
                QuizItem(
                    id: "sd-url-q2",
                    prompt: "Why is the mapping unusually cache-friendly?",
                    options: [
                        "It is immutable once written, so it can never go stale",
                        "It is very small",
                        "It is rarely read",
                        "It is stored as plain text"
                    ],
                    answerIndex: 0,
                    explanation: "No updates means no invalidation problem — the hardest part of caching simply does not arise here."
                ),
                QuizItem(
                    id: "sd-url-q3",
                    prompt: "How many base62 characters are needed for ~100 billion URLs?",
                    options: ["7", "5", "6", "10"],
                    answerIndex: 0,
                    explanation: "62⁶ ≈ 5.7×10¹⁰ falls short of 10¹¹; 62⁷ ≈ 3.5×10¹² is comfortably enough."
                )
            ]))
        ]
    )

    // MARK: - Case study: rate limiter

    private static let rateLimiter = Topic(
        id: "sd-case-rate-limiter",
        track: .systemDesign,
        title: "Design a Rate Limiter",
        summary: "Algorithm choice, and the distributed-counter problem.",
        difficulty: .advanced,
        lessons: [
            Lesson(id: "sd-case-rate-limiter-case", title: "Work the design", kind: .caseStudy(CaseStudy(
                scenario: "Design a rate limiter for a public API: no client may exceed a configured number of requests per window.",
                functionalRequirements: [
                    "Limit per API key, and separately per IP",
                    "Different limits for different endpoints and tiers",
                    "Return 429 with a Retry-After header when limited",
                    "Limits enforced across all servers, not per instance"
                ],
                constraints: [
                    "Must add under 5 ms to a request",
                    "Runs across hundreds of application servers",
                    "Must fail in a defined way when its own store is unavailable"
                ],
                decisions: [
                    DesignDecision(
                        id: "sd-rl-d1",
                        title: "Choosing the algorithm",
                        prompt: "Which counting algorithm do you use?",
                        options: [
                            DesignOption(
                                label: "Token bucket",
                                isSound: true,
                                critique: "Tokens refill at a steady rate and requests spend them, so short bursts are allowed while the long-run average is capped. The usual choice, and it maps cleanly onto two numbers per key."
                            ),
                            DesignOption(
                                label: "Sliding window log",
                                isSound: true,
                                critique: "Exactly accurate — it stores every request timestamp. That precision costs memory proportional to traffic, which is why it is usually reserved for low-volume, high-value limits."
                            ),
                            DesignOption(
                                label: "Sliding window counter",
                                isSound: true,
                                critique: "Weights the previous window against the current one for a good accuracy/memory balance. Slightly approximate at boundaries, and the usual compromise at scale."
                            ),
                            DesignOption(
                                label: "Fixed window counter",
                                isSound: false,
                                critique: "Allows double the limit across a boundary — all of one window's budget at 0:59 and all of the next at 1:01. Easy to implement, easy to exploit."
                            )
                        ],
                        takeaway: "Token bucket for most cases. The reason fixed windows fail — the boundary burst — is the detail that shows you have thought about it."
                    ),
                    DesignDecision(
                        id: "sd-rl-d2",
                        title: "Sharing state across servers",
                        prompt: "Hundreds of servers must enforce one shared limit. Where does the counter live?",
                        options: [
                            DesignOption(
                                label: "Central Redis with atomic increment, plus a short local cache",
                                isSound: true,
                                critique: "Atomic operations make the count correct under concurrency, and the local cache absorbs the obvious offenders without a network hop. The standard answer."
                            ),
                            DesignOption(
                                label: "Redis with a Lua script performing check-and-decrement atomically",
                                isSound: true,
                                critique: "Strongest correctness: read, evaluate and write happen as one operation, eliminating the race between checking and spending a token."
                            ),
                            DesignOption(
                                label: "In-memory counter on each server, limit divided by server count",
                                isSound: false,
                                critique: "Breaks the moment traffic is uneven or the fleet autoscales, and a client whose requests land on one server gets a fraction of their real quota."
                            ),
                            DesignOption(
                                label: "Read the count from the database on each request",
                                isSound: false,
                                critique: "Adds database latency to every call and creates a hot row under contention — the rate limiter becomes the bottleneck it was meant to prevent."
                            )
                        ],
                        takeaway: "Shared state needs atomic operations. Read-then-write across a network is a race, and under load races are the normal case."
                    ),
                    DesignDecision(
                        id: "sd-rl-d3",
                        title: "When Redis is down",
                        prompt: "The rate limiter's own store becomes unavailable. What happens to requests?",
                        options: [
                            DesignOption(
                                label: "Fail open — allow requests and alert loudly",
                                isSound: true,
                                critique: "Usually right for a general API: a limiter outage should not become a full outage. State it as a deliberate decision, with monitoring, not an accident."
                            ),
                            DesignOption(
                                label: "Fail closed — reject requests until the store recovers",
                                isSound: true,
                                critique: "Correct when the limiter guards something expensive or dangerous — spend, abuse, or a fragile downstream. You are choosing an outage over unbounded load."
                            ),
                            DesignOption(
                                label: "Block until the store recovers",
                                isSound: false,
                                critique: "Threads pile up waiting, the servers exhaust their pools, and a dependency outage cascades into a total one. Never block on a degraded dependency."
                            )
                        ],
                        takeaway: "Fail open or fail closed is a product decision, and either can be right. Having no answer is the only wrong one."
                    )
                ],
                referenceArchitecture: [
                    "Client → API gateway / middleware running the limit check",
                    "Local in-process cache for obvious rejections",
                    "Redis cluster holding token buckets, updated by an atomic Lua script",
                    "Config service supplying per-tier and per-endpoint limits",
                    "429 responses carrying Retry-After",
                    "Metrics on rejection rate, and alerting on store health"
                ]
            ))),
            Lesson(id: "sd-case-rate-limiter-quiz", title: "Check yourself", kind: .quiz([
                QuizItem(
                    id: "sd-rl-q1",
                    prompt: "What is the flaw in a fixed-window rate limiter?",
                    options: [
                        "A client can send double the limit across a window boundary",
                        "It uses too much memory",
                        "It cannot handle multiple servers",
                        "It is too slow"
                    ],
                    answerIndex: 0,
                    explanation: "Spending the full budget at the end of one window and again at the start of the next yields 2× the limit in a very short span."
                ),
                QuizItem(
                    id: "sd-rl-q2",
                    prompt: "Why does token bucket suit APIs well?",
                    options: [
                        "It permits short bursts while capping the long-run rate",
                        "It uses no memory",
                        "It is exactly accurate",
                        "It needs no shared state"
                    ],
                    answerIndex: 0,
                    explanation: "Real clients are bursty. Accumulated tokens absorb a legitimate spike without letting sustained abuse through."
                ),
                QuizItem(
                    id: "sd-rl-q3",
                    prompt: "Why must the distributed counter update be atomic?",
                    options: [
                        "Read-then-write races let concurrent requests exceed the limit",
                        "It reduces network calls",
                        "Redis requires it",
                        "It makes the limiter faster"
                    ],
                    answerIndex: 0,
                    explanation: "Two servers reading the same count before either writes both see room and both allow — under load that race is routine, not rare."
                )
            ]))
        ]
    )

    // MARK: - Case study: news feed

    private static let newsFeed = Topic(
        id: "sd-case-news-feed",
        track: .systemDesign,
        title: "Design a News Feed",
        summary: "Fan-out on write versus read, and the celebrity problem.",
        difficulty: .advanced,
        lessons: [
            Lesson(id: "sd-case-news-feed-case", title: "Work the design", kind: .caseStudy(CaseStudy(
                scenario: "Design the home feed for a social network: each user sees recent posts from the accounts they follow, newest first.",
                functionalRequirements: [
                    "Publish a post",
                    "Fetch a user's feed, paginated",
                    "Follow and unfollow accounts",
                    "Feed should be fresh within seconds"
                ],
                constraints: [
                    "300 million daily active users",
                    "Reads vastly outnumber writes",
                    "Some accounts have tens of millions of followers",
                    "Feed load must feel instant"
                ],
                decisions: [
                    DesignDecision(
                        id: "sd-feed-d1",
                        title: "Fan-out strategy",
                        prompt: "When someone posts, how does it reach their followers' feeds?",
                        options: [
                            DesignOption(
                                label: "Hybrid: push for normal accounts, pull for very large ones",
                                isSound: true,
                                critique: "The production answer. Most users get a precomputed feed; posts from huge accounts are merged in at read time, so one celebrity post does not trigger tens of millions of writes."
                            ),
                            DesignOption(
                                label: "Fan-out on write — push each post into every follower's feed list",
                                isSound: true,
                                critique: "Reads become a single fast lookup, which is what you want given the read:write ratio. It falls apart on accounts with millions of followers, so say how you would handle those."
                            ),
                            DesignOption(
                                label: "Fan-out on read — query all followed accounts and merge at request time",
                                isSound: true,
                                critique: "Writes are trivial and there is no stale precomputed state, but every feed load becomes a scatter-gather across hundreds of accounts. Hard to keep instant at this scale."
                            ),
                            DesignOption(
                                label: "Rebuild every user's feed on a periodic batch job",
                                isSound: false,
                                critique: "Freshness is measured in seconds, and a batch cycle cannot deliver that. It also does enormous redundant work for users who never open the app."
                            )
                        ],
                        takeaway: "Push, pull and hybrid are all defensible — but only the hybrid answers the celebrity problem, and that is the question actually being asked."
                    ),
                    DesignDecision(
                        id: "sd-feed-d2",
                        title: "Storing the precomputed feed",
                        prompt: "Where do the per-user feed lists live?",
                        options: [
                            DesignOption(
                                label: "Redis lists or sorted sets, capped at a few hundred entries per user",
                                isSound: true,
                                critique: "Feeds are read constantly and only the recent head matters. Capping the list bounds memory, and older pages can fall back to the database."
                            ),
                            DesignOption(
                                label: "Post IDs only in the cache, hydrating post bodies separately",
                                isSound: true,
                                critique: "Keeps the per-user structure small and stores each post body once rather than per follower — a large memory saving at this scale."
                            ),
                            DesignOption(
                                label: "Full post content duplicated into every follower's list",
                                isSound: false,
                                critique: "Multiplies storage by the follower count and makes edits or deletions nearly impossible to propagate. Store references, not copies."
                            )
                        ],
                        takeaway: "Cache IDs and hydrate bodies. Duplicating mutable content per follower turns every edit into a fan-out problem of its own."
                    ),
                    DesignDecision(
                        id: "sd-feed-d3",
                        title: "Pagination",
                        prompt: "How do you paginate a feed that is constantly gaining new items at the top?",
                        options: [
                            DesignOption(
                                label: "Cursor based on the last seen post ID or timestamp",
                                isSound: true,
                                critique: "Stable under insertion: the cursor names a position in the data rather than a count from the top, so new posts cannot shift the page under the user."
                            ),
                            DesignOption(
                                label: "Offset and limit — page 2 is OFFSET 20",
                                isSound: false,
                                critique: "New posts arriving between requests push everything down, so the user sees duplicates across pages. Deep offsets also get progressively more expensive to scan."
                            ),
                            DesignOption(
                                label: "Load the whole feed and paginate on the client",
                                isSound: false,
                                critique: "Unbounded payloads, wasted bandwidth, and it does not work at all for a feed of any real length."
                            )
                        ],
                        takeaway: "Offset pagination is broken on any list that grows at the head. Cursors are the general answer, not a micro-optimisation."
                    )
                ],
                referenceArchitecture: [
                    "Post service writes to the post store and emits an event",
                    "Fan-out workers consume events and push post IDs into follower feed caches",
                    "Large accounts are flagged and skipped by fan-out",
                    "Feed service reads the cached ID list, merges in posts from followed large accounts, hydrates bodies",
                    "Graph store for follow relationships",
                    "Cursor pagination keyed on post ID"
                ]
            ))),
            Lesson(id: "sd-case-news-feed-quiz", title: "Check yourself", kind: .quiz([
                QuizItem(
                    id: "sd-feed-q1",
                    prompt: "Why does pure fan-out on write break for celebrity accounts?",
                    options: [
                        "One post triggers tens of millions of feed writes",
                        "Their posts are larger",
                        "Their followers read more often",
                        "It does not break"
                    ],
                    answerIndex: 0,
                    explanation: "The write amplification is proportional to the follower count, so a single post becomes a massive write storm and a long freshness delay."
                ),
                QuizItem(
                    id: "sd-feed-q2",
                    prompt: "Why is offset pagination wrong for a feed?",
                    options: [
                        "New posts shift positions, so users see duplicates",
                        "It is not supported by databases",
                        "It requires more storage",
                        "It only works on sorted data"
                    ],
                    answerIndex: 0,
                    explanation: "OFFSET counts from the top of a list that keeps gaining items, so the same post can appear on consecutive pages. Cursors reference a fixed point instead."
                ),
                QuizItem(
                    id: "sd-feed-q3",
                    prompt: "Why cache post IDs rather than full post bodies per user?",
                    options: [
                        "It avoids duplicating each post once per follower",
                        "IDs are easier to sort",
                        "Bodies cannot be cached",
                        "It improves consistency guarantees"
                    ],
                    answerIndex: 0,
                    explanation: "Storing the body per follower multiplies memory by the follower count and makes edits and deletes nearly impossible to propagate."
                )
            ]))
        ]
    )
}
