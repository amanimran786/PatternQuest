# PatternQuest

Interview prep for Trust & Safety / intelligence-analyst roles and the technical
rounds that come with them. Built around stepping through the reasoning rather
than memorising the answer.

**49 topics · 122 lessons** across four tracks.

| Track | Topics | Lessons | What it covers |
|-------|--------|---------|----------------|
| Trust & Safety Investigations | 13 | 29 | Operating loops, evidence & attribution, severity × confidence, escalate-or-enforce, telemetry, quantifying harm, ATO, coordinated abuse, classifier quality, AI-specific abuse, briefing |
| SQL | 10 | 24 | Grain, cardinality & fan-out, joins, NULL behaviour, execution order, aggregation, CTEs, windows, DML & transactions, query validation |
| Data Structures & Algorithms | 17 | 50 | Every pattern that shows up in a coding screen, with steppable visual walkthroughs |
| System Design | 9 | 19 | Scaling, caching, databases, CAP, queues, plus URL shortener / rate limiter / news feed case studies |

The SQL track is deliberately **not** a database glossary. Every topic runs
against authentication and account-change telemetry, and every lesson ends where
a panel ends: what decision does this query license, and how do you know it is
right?

## Lesson kinds

| Kind | What it is |
|------|-----------|
| Concept | Prose, code, complexity tables, and the trap to avoid |
| Query | A SQL query stepped through its **logical execution order**, showing the intermediate result set at each stage |
| Walkthrough | A precomputed algorithm animation you control, with narration per step |
| Quiz | Multiple choice; the explanation shows whether you were right or wrong |
| Case study | A sequence of decisions where several answers are defensible and each gets a critique |
| Estimation | Capacity and base-rate drills graded on order of magnitude, with the working shown |
| Approach lab | Pick an implementation and watch it meet a test suite that includes input it fails on |

Nothing is locked. This is a study tool for someone who may have a panel on
graphs tomorrow.

## Architecture

```
DSAConqueror/
  App/        entry point, tab shell, observable progress store, clock
  Core/       pure logic — no SwiftUI anywhere in here
    Algorithms/   reference implementations and value-type structures
    Engines/      frame generators for every algorithm walkthrough
    SQL/          relational model and a stage-by-stage query engine
    Model/        curriculum types, estimation, case studies
    Content/      the curriculum itself, as data
    Progress/     scoring, mastery, streaks, spaced repetition
  Views/      SwiftUI screens, lesson renderers, shared diagram components
```

Three rules carry the design:

**`Core/` imports only Foundation.** The entire logic layer — algorithms,
scoring, review schedule, SQL engine, curriculum — compiles and runs under a
standalone test binary with no simulator, no signing and no test target.

**Walkthroughs are frames, not mutable state.** Each one precomputes a list of
frames as a pure function of its input; the view holds an index into it. That
makes them replayable and scrubbable, and makes malformed intermediate states
unrepresentable.

**The SQL engine executes; it does not pretend.** Query lessons run a real
relational engine — three-valued NULL logic, join fan-out, GROUP BY, HAVING,
window-free aggregation — and render the actual intermediate relation at each
stage. There is no SQL text parser: the query text is *rendered from* the plan,
so the query on screen and the query being executed cannot disagree.

## Tests

```bash
xcrun swiftc -swift-version 5 $(find DSAConqueror/Core -name '*.swift') Tests/dsa_logic_tests.swift -o /tmp/pq-tests && /tmp/pq-tests
```

1,740 assertions covering the algorithms, every step engine and its invariants,
the SQL engine (NULL semantics, three-valued logic, aggregate NULL-skipping,
join cardinality), scoring, mastery, streaks, the review schedule, persistence
round-tripping, and curriculum integrity — unique ids, well-formed questions,
every case-study decision offering both a defensible and an indefensible option,
and every query walkthrough's row-count checkpoint matching what the engine
actually returns.

> Compiled, not interpreted: `swift a.swift b.swift` executes only the **first**
> file and ignores the rest. The suite was once invoked that way and CI exited 0
> without evaluating a single assertion. Note `find` rather than a glob —
> `Core/*.swift` does not recurse and would skip most of the logic layer.

## Install on your iPhone

The app is not on the App Store. To run it on your own device:

1. Open `DSAConqueror.xcodeproj` in Xcode.
2. Connect your iPhone by cable and trust the Mac.
3. Select your iPhone as the run destination.
4. In **Signing & Capabilities**, confirm your team is selected. Automatic
   signing will provision the bundle id `TrurthSeeker.DSAConqueror`.
5. Press **Run**.
6. On the iPhone: **Settings → General → VPN & Device Management** → trust the
   developer certificate.

With a free Apple ID the provisioning profile expires after **7 days** and you
re-run from Xcode to renew it. With a paid Apple Developer account it lasts a
year, and you can distribute via TestFlight instead.

Deployment target is iOS 26.2.

## Build from the command line

```bash
xcodebuild -project DSAConqueror.xcodeproj -scheme DSAConqueror -configuration Release -destination 'generic/platform=iOS Simulator' CODE_SIGNING_ALLOWED=NO build
```

## CI

`.github/workflows/ios-build.yml` runs the logic tests first, then builds for a
generic device and a generic simulator destination. Generic destinations avoid
pinning to a simulator name that disappears when the runner image bumps Xcode.
