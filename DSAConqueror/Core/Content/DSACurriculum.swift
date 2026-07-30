//
//  DSACurriculum.swift
//  DSAConqueror
//
//  The DSA track. Each topic pairs the idea, a worked visual walkthrough, and
//  questions that check the trade-off rather than the syntax — which is what
//  interviews actually probe.
//

import Foundation

enum DSACurriculum {

    static let topics: [Topic] = [
        hashMap,
        twoPointers,
        slidingWindow,
        binarySearch,
        prefixSum,
        stack,
        monotonicStack,
        heap,
        linkedList,
        trees,
        graphs,
        topologicalSort,
        unionFind,
        backtracking,
        dynamicProgramming,
        intervals,
        sorting
    ]

    // MARK: - Hash map

    private static let hashMap = Topic(
        id: "dsa-hash-map",
        track: .dsa,
        title: "Hash Maps",
        summary: "Trade memory for time by remembering what you've seen.",
        pattern: .hashMap,
        difficulty: .foundation,
        lessons: [
            Lesson(id: "dsa-hash-map-concept", title: "Why one pass beats two loops", kind: .concept([
                .paragraph("A nested loop asks \"is there a partner for this value?\" by re-scanning the array every time. A hash map answers the same question in one step, because every value you've already walked past is stored with its index."),
                .heading("The shape"),
                .code("""
                func twoSum(_ nums: [Int], _ target: Int) -> [Int] {
                    var seen = [Int: Int]()          // value -> index
                    for (i, value) in nums.enumerated() {
                        if let j = seen[target - value] {
                            return [j, i]
                        }
                        seen[value] = i              // store AFTER checking
                    }
                    return []
                }
                """),
                .callout(icon: "exclamationmark.triangle", text: "Store after checking, not before. Storing first lets a value pair with itself when target == 2 * value."),
                .heading("When it applies"),
                .bullets([
                    "\"Have I seen X before?\" — membership and duplicates",
                    "\"What pairs with X?\" — complement lookups",
                    "Counting frequencies, then reasoning about the counts",
                    "Grouping — anagrams keyed by their sorted letters"
                ]),
                .complexity([
                    ComplexityRow("Lookup / insert", time: "O(1) average", space: "O(n)"),
                    ComplexityRow("Two Sum, brute force", time: "O(n²)", space: "O(1)"),
                    ComplexityRow("Two Sum, hash map", time: "O(n)", space: "O(n)")
                ]),
                .callout(icon: "lightbulb", text: "Say the trade out loud in an interview: you are spending O(n) memory to remove a factor of n from the running time. Naming the trade is most of the credit.")
            ])),
            Lesson(id: "dsa-hash-map-lab", title: "Approach lab: Two Sum", kind: .approachLab),
            Lesson(id: "dsa-hash-map-quiz", title: "Check yourself", kind: .quiz([
                QuizItem(
                    id: "dsa-hash-map-q1",
                    prompt: "Two Sum on an unsorted array. Which approach is correct and fastest?",
                    options: ["Hash map, one pass", "Two pointers from both ends", "Binary search per element", "Sort, then two pointers"],
                    answerIndex: 0,
                    explanation: "Two pointers needs sorted input. Sorting first is O(n log n) and destroys the original indices the question asks for, so the hash map's O(n) wins."
                ),
                QuizItem(
                    id: "dsa-hash-map-q2",
                    prompt: "Why is hash map lookup described as O(1) *average* rather than O(1) worst case?",
                    options: [
                        "Collisions can chain, degrading a bucket to a linear scan",
                        "Hashing a key is inherently slow",
                        "Swift dictionaries are implemented as sorted trees",
                        "Memory allocation dominates the cost"
                    ],
                    answerIndex: 0,
                    explanation: "With adversarial or unlucky keys, many entries land in one bucket and lookup degrades toward O(n). Good hash functions make this rare, not impossible."
                ),
                QuizItem(
                    id: "dsa-hash-map-q3",
                    prompt: "You need to group words that are anagrams of each other. What is the natural key?",
                    options: [
                        "The word's characters sorted",
                        "The word's length",
                        "The word's first character",
                        "A hash of the whole word"
                    ],
                    answerIndex: 0,
                    explanation: "Anagrams share the same multiset of letters, so sorting the characters (or a 26-slot count) produces an identical key for exactly the words that belong together."
                ),
                QuizItem(
                    id: "dsa-hash-map-q4",
                    prompt: "What does a hash map give up compared with an array?",
                    options: [
                        "Ordering — iteration order is not the insertion order",
                        "Constant-time access",
                        "The ability to store duplicates as values",
                        "Support for integer keys"
                    ],
                    answerIndex: 0,
                    explanation: "Hash maps make no ordering promise. If a problem needs order, you need a sorted structure or a separate ordering pass."
                )
            ]))
        ]
    )

    // MARK: - Two pointers

    private static let twoPointers = Topic(
        id: "dsa-two-pointers",
        track: .dsa,
        title: "Two Pointers",
        summary: "Squeeze sorted data from both ends in O(1) space.",
        pattern: .twoPointers,
        difficulty: .foundation,
        lessons: [
            Lesson(id: "dsa-two-pointers-concept", title: "Letting order do the work", kind: .concept([
                .paragraph("When data is sorted, the sum of the two ends tells you which way to move. Too small means the only way to grow is to raise the left value; too large means the only way to shrink is to lower the right. Each step eliminates a whole row of the pair matrix."),
                .code("""
                func twoSumSorted(_ nums: [Int], _ target: Int) -> [Int] {
                    var low = 0, high = nums.count - 1
                    while low < high {
                        let sum = nums[low] + nums[high]
                        if sum == target { return [low, high] }
                        if sum < target { low += 1 } else { high -= 1 }
                    }
                    return []
                }
                """),
                .callout(icon: "exclamationmark.triangle", text: "The precondition is everything. On unsorted input this returns nothing while looking like it worked — a silent wrong answer, the worst kind."),
                .heading("Variants worth knowing"),
                .bullets([
                    "Opposite ends — pair sums, container with most water, valid palindrome",
                    "Same direction, different speed — cycle detection, finding the middle",
                    "Read and write pointers — removing duplicates in place",
                    "Three pointers — 3Sum is a two-pointer scan nested in a loop"
                ]),
                .complexity([
                    ComplexityRow("Scan", time: "O(n)", space: "O(1)"),
                    ComplexityRow("With a sort first", time: "O(n log n)", space: "O(1)–O(n)")
                ])
            ])),
            Lesson(id: "dsa-two-pointers-walk", title: "Watch it converge", kind: .visualizer(.twoPointers)),
            Lesson(id: "dsa-two-pointers-quiz", title: "Check yourself", kind: .quiz([
                QuizItem(
                    id: "dsa-two-pointers-q1",
                    prompt: "The two-pointer sum is below the target. Which move can possibly help?",
                    options: [
                        "Move the left pointer right",
                        "Move the right pointer left",
                        "Move either — both increase the sum",
                        "Restart with both at the ends"
                    ],
                    answerIndex: 0,
                    explanation: "Moving right leftwards only makes the sum smaller. Since the array is sorted, raising the left value is the only way the sum can grow."
                ),
                QuizItem(
                    id: "dsa-two-pointers-q2",
                    prompt: "Why is two pointers preferred over a hash map when the input is already sorted?",
                    options: [
                        "It uses O(1) extra space instead of O(n)",
                        "It has a better time complexity",
                        "It handles duplicates and a hash map cannot",
                        "It works on unsorted data too"
                    ],
                    answerIndex: 0,
                    explanation: "Both are O(n) here. The difference is memory: the pointer scan carries no extra structure at all."
                ),
                QuizItem(
                    id: "dsa-two-pointers-q3",
                    prompt: "3Sum is usually solved by sorting, then for each index running a two-pointer scan. What is the total complexity?",
                    options: ["O(n²)", "O(n log n)", "O(n³)", "O(n² log n)"],
                    answerIndex: 0,
                    explanation: "The sort costs O(n log n), then n iterations each running an O(n) scan gives O(n²), which dominates."
                )
            ]))
        ]
    )

    // MARK: - Sliding window

    private static let slidingWindow = Topic(
        id: "dsa-sliding-window",
        track: .dsa,
        title: "Sliding Window",
        summary: "Reuse the last window instead of recomputing it.",
        pattern: .slidingWindow,
        difficulty: .foundation,
        lessons: [
            Lesson(id: "dsa-sliding-window-concept", title: "Fixed and variable windows", kind: .concept([
                .paragraph("Recomputing every window from scratch is O(n·k). But consecutive windows overlap almost entirely — only one element leaves and one enters. Updating the running answer instead of rebuilding it drops the cost to O(n)."),
                .heading("Fixed size"),
                .code("""
                func maxWindowSum(_ values: [Int], _ k: Int) -> Int? {
                    guard k > 0, k <= values.count else { return nil }
                    var window = values.prefix(k).reduce(0, +)
                    var best = window
                    for right in k..<values.count {
                        window += values[right] - values[right - k]   // in, out
                        best = max(best, window)
                    }
                    return best
                }
                """),
                .heading("Variable size"),
                .paragraph("When the window is defined by a condition rather than a length, grow on the right and shrink from the left only while the condition is violated. Each index enters and leaves at most once, so it is still O(n)."),
                .code("""
                func shortestAtLeast(_ target: Int, _ values: [Int]) -> Int {
                    var start = 0, total = 0, best = Int.max
                    for (end, value) in values.enumerated() {
                        total += value
                        while total >= target {                // shrink greedily
                            best = min(best, end - start + 1)
                            total -= values[start]
                            start += 1
                        }
                    }
                    return best == Int.max ? 0 : best
                }
                """),
                .callout(icon: "lightbulb", text: "The inner while loop does not make this O(n²). `start` only ever moves forward, so across the whole run it advances at most n times."),
                .complexity([
                    ComplexityRow("Fixed window", time: "O(n)", space: "O(1)"),
                    ComplexityRow("Variable window", time: "O(n)", space: "O(1)–O(k)"),
                    ComplexityRow("Naive recompute", time: "O(n·k)", space: "O(1)")
                ])
            ])),
            Lesson(id: "dsa-sliding-window-walk", title: "Roll the window", kind: .visualizer(.slidingWindow)),
            Lesson(id: "dsa-sliding-window-quiz", title: "Check yourself", kind: .quiz([
                QuizItem(
                    id: "dsa-sliding-window-q1",
                    prompt: "Why does the variable-size window stay O(n) despite a nested while loop?",
                    options: [
                        "The left pointer only moves forward, at most n times total",
                        "The while loop runs at most twice per iteration",
                        "The window size is bounded by a constant",
                        "It is actually O(n²) in the worst case"
                    ],
                    answerIndex: 0,
                    explanation: "Amortised analysis: each index is added once and removed once across the entire run, so the total work is linear regardless of how the loops nest."
                ),
                QuizItem(
                    id: "dsa-sliding-window-q2",
                    prompt: "Longest substring without repeating characters. What must the left edge do when a repeat appears?",
                    options: [
                        "Jump to just past the previous copy of that character",
                        "Advance by exactly one position",
                        "Reset to the start of the string",
                        "Stay put and let the right edge shrink"
                    ],
                    answerIndex: 0,
                    explanation: "Anything less still contains the duplicate; anything more discards valid characters. Note the left edge must never move backwards, so guard with max()."
                ),
                QuizItem(
                    id: "dsa-sliding-window-q3",
                    prompt: "Which problem is NOT a sliding window?",
                    options: [
                        "Maximum sum of any subsequence of length k",
                        "Maximum sum of any k consecutive elements",
                        "Longest substring with at most 2 distinct characters",
                        "Smallest subarray with sum at least S"
                    ],
                    answerIndex: 0,
                    explanation: "A subsequence need not be contiguous, so there is no window to slide — that is a sorting or heap problem instead."
                )
            ]))
        ]
    )

    // MARK: - Binary search

    private static let binarySearch = Topic(
        id: "dsa-binary-search",
        track: .dsa,
        title: "Binary Search",
        summary: "Halve the search space on every comparison.",
        pattern: .binarySearch,
        difficulty: .foundation,
        lessons: [
            Lesson(id: "dsa-binary-search-concept", title: "Searching on the answer", kind: .concept([
                .paragraph("Binary search is not only for finding a value in a sorted array. Any time you can ask a yes/no question whose answer is monotonic — false, false, false, true, true — you can binary search for the boundary."),
                .code("""
                func binarySearch(_ values: [Int], _ target: Int) -> Int? {
                    var low = 0, high = values.count - 1
                    while low <= high {
                        let mid = low + (high - low) / 2   // avoids overflow
                        if values[mid] == target { return mid }
                        if values[mid] < target { low = mid + 1 }
                        else { high = mid - 1 }
                    }
                    return nil
                }
                """),
                .heading("The boundary form you should memorise"),
                .paragraph("Most interview variants are really \"find the first index where a predicate becomes true\". This version never gets the off-by-one wrong:"),
                .code("""
                func lowerBound(_ values: [Int], _ target: Int) -> Int {
                    var low = 0, high = values.count      // note: count, not count - 1
                    while low < high {
                        let mid = low + (high - low) / 2
                        if values[mid] < target { low = mid + 1 }
                        else { high = mid }               // keep mid as a candidate
                    }
                    return low
                }
                """),
                .callout(icon: "exclamationmark.triangle", text: "The two forms use different invariants. Mixing `high = count` with `low <= high` is the classic infinite loop. Pick one and stay inside it."),
                .heading("Search-the-answer problems"),
                .bullets([
                    "Minimum capacity to ship packages in D days",
                    "Koko eating bananas — slowest rate that still finishes in time",
                    "Split an array into k parts minimising the largest sum",
                    "Square root / nth root to a tolerance"
                ]),
                .complexity([
                    ComplexityRow("Search", time: "O(log n)", space: "O(1)"),
                    ComplexityRow("Search the answer", time: "O(n log range)", space: "O(1)")
                ])
            ])),
            Lesson(id: "dsa-binary-search-walk", title: "Discard half each step", kind: .visualizer(.binarySearch)),
            Lesson(id: "dsa-binary-search-quiz", title: "Check yourself", kind: .quiz([
                QuizItem(
                    id: "dsa-binary-search-q1",
                    prompt: "Why write `mid = low + (high - low) / 2` instead of `(low + high) / 2`?",
                    options: [
                        "The sum can overflow for large bounds",
                        "It is faster to compute",
                        "It rounds differently and avoids off-by-one",
                        "It handles empty arrays correctly"
                    ],
                    answerIndex: 0,
                    explanation: "With large indices `low + high` can exceed the integer maximum. The subtraction form can never overflow because the difference is always in range."
                ),
                QuizItem(
                    id: "dsa-binary-search-q2",
                    prompt: "What property must hold to binary search on the answer?",
                    options: [
                        "The feasibility check is monotonic in the candidate",
                        "The input array must be sorted",
                        "The answer must be an array index",
                        "The check must run in constant time"
                    ],
                    answerIndex: 0,
                    explanation: "You need \"if X works, everything above X works\" (or the mirror). That monotonic boundary is what makes halving valid — no sorted array required."
                ),
                QuizItem(
                    id: "dsa-binary-search-q3",
                    prompt: "How many comparisons does binary search need on 1,000,000 sorted items in the worst case?",
                    options: ["About 20", "About 1,000", "About 100", "About 1,000,000"],
                    answerIndex: 0,
                    explanation: "log₂(1,000,000) ≈ 20. Doubling the data adds exactly one comparison — worth stating out loud in an interview."
                ),
                QuizItem(
                    id: "dsa-binary-search-q4",
                    prompt: "You binary search a rotated sorted array like [4,5,6,7,0,1,2]. What is the key insight?",
                    options: [
                        "At any mid, at least one half is still properly sorted",
                        "You must sort the array first",
                        "Binary search cannot apply to rotated arrays",
                        "The pivot is always at the midpoint"
                    ],
                    answerIndex: 0,
                    explanation: "Compare mid against the ends to decide which half is ordered, then check whether the target falls inside that ordered half — discard accordingly."
                )
            ]))
        ]
    )

    // MARK: - Prefix sum

    private static let prefixSum = Topic(
        id: "dsa-prefix-sum",
        track: .dsa,
        title: "Prefix Sums",
        summary: "Precompute running totals so any range costs one subtraction.",
        pattern: .prefixSum,
        difficulty: .foundation,
        lessons: [
            Lesson(id: "dsa-prefix-sum-concept", title: "Pay once, query forever", kind: .concept([
                .paragraph("If the array does not change but you are asked for many range sums, precompute cumulative totals once. Every later query becomes two array reads and a subtraction."),
                .code("""
                // prefix[i] is the sum of the first i values, so prefix[0] == 0.
                func prefixSums(_ values: [Int]) -> [Int] {
                    var sums = [0]
                    for value in values { sums.append(sums.last! + value) }
                    return sums
                }

                // Inclusive sum of values[lower...upper]
                func rangeSum(_ prefix: [Int], _ lower: Int, _ upper: Int) -> Int {
                    prefix[upper + 1] - prefix[lower]
                }
                """),
                .callout(icon: "lightbulb", text: "The leading zero is not decoration. It removes the special case for ranges that start at index 0, which is where the off-by-one bugs live."),
                .heading("Where it shows up"),
                .bullets([
                    "Subarray sum equals k — combine prefix sums with a hash map",
                    "2D region sums — the same trick with inclusion–exclusion",
                    "Difference arrays — range updates in O(1), reconstruct at the end",
                    "Running averages and balance points"
                ]),
                .complexity([
                    ComplexityRow("Build", time: "O(n)", space: "O(n)"),
                    ComplexityRow("Range query", time: "O(1)", space: "O(1)"),
                    ComplexityRow("Naive per query", time: "O(n)", space: "O(1)")
                ])
            ])),
            Lesson(id: "dsa-prefix-sum-walk", title: "Build the table", kind: .visualizer(.prefixSum)),
            Lesson(id: "dsa-prefix-sum-quiz", title: "Check yourself", kind: .quiz([
                QuizItem(
                    id: "dsa-prefix-sum-q1",
                    prompt: "Why does the prefix array start with a 0?",
                    options: [
                        "So ranges beginning at index 0 need no special case",
                        "To mark the array as uninitialised",
                        "Because the first element is always 0",
                        "To make the array length a power of two"
                    ],
                    answerIndex: 0,
                    explanation: "With the sentinel, rangeSum(0, u) is prefix[u+1] − prefix[0] = prefix[u+1]. Without it you need a branch."
                ),
                QuizItem(
                    id: "dsa-prefix-sum-q2",
                    prompt: "Counting subarrays whose sum equals k. What pairs with prefix sums?",
                    options: [
                        "A hash map of prefix-sum frequencies seen so far",
                        "A second prefix array",
                        "Binary search over the prefix array",
                        "A sliding window"
                    ],
                    answerIndex: 0,
                    explanation: "A subarray sums to k when prefix[j] − prefix[i] = k, so at each j you look up how many earlier prefixes equal prefix[j] − k. A window fails here because negatives break monotonicity."
                ),
                QuizItem(
                    id: "dsa-prefix-sum-q3",
                    prompt: "When is a prefix sum the wrong tool?",
                    options: [
                        "When the underlying array is updated between queries",
                        "When there are many queries",
                        "When the array contains negative numbers",
                        "When ranges overlap"
                    ],
                    answerIndex: 0,
                    explanation: "Any update invalidates every later prefix, costing O(n) to rebuild. Frequent updates plus queries is the case for a Fenwick or segment tree."
                )
            ]))
        ]
    )

    // MARK: - Stack

    private static let stack = Topic(
        id: "dsa-stack",
        track: .dsa,
        title: "Stacks",
        summary: "Match and unwind the most recent thing first.",
        pattern: .stack,
        difficulty: .foundation,
        lessons: [
            Lesson(id: "dsa-stack-concept", title: "Last in, first out", kind: .concept([
                .paragraph("Reach for a stack whenever the thing you need to pair with is the most recent unmatched one. Brackets are the obvious case, but so is undo, expression evaluation, and any place recursion is being made explicit."),
                .code("""
                func isBalanced(_ text: String) -> Bool {
                    let pairs: [Character: Character] = [")": "(", "]": "[", "}": "{"]
                    var stack: [Character] = []
                    for character in text {
                        if "([{".contains(character) {
                            stack.append(character)
                        } else if let expected = pairs[character] {
                            guard stack.popLast() == expected else { return false }
                        }
                    }
                    return stack.isEmpty     // leftovers mean unclosed brackets
                }
                """),
                .callout(icon: "exclamationmark.triangle", text: "Two failure modes, not one: a mismatch mid-string, and a non-empty stack at the end. Forgetting the second is the usual bug."),
                .heading("Recursion is a stack"),
                .paragraph("Every recursive function is using the call stack. Converting recursion to an explicit stack is the standard fix when input depth could blow the stack, and it is a common follow-up question after a recursive answer."),
                .complexity([
                    ComplexityRow("Push / pop", time: "O(1)", space: "O(1)"),
                    ComplexityRow("Bracket matching", time: "O(n)", space: "O(n)")
                ])
            ])),
            Lesson(id: "dsa-stack-walk", title: "Match the brackets", kind: .visualizer(.balancedBrackets)),
            Lesson(id: "dsa-stack-quiz", title: "Check yourself", kind: .quiz([
                QuizItem(
                    id: "dsa-stack-q1",
                    prompt: "Bracket matching finishes the string with no mismatch, but the stack has two items. What is the verdict?",
                    options: [
                        "Unbalanced — two brackets were never closed",
                        "Balanced — no mismatch was found",
                        "Balanced only if both are the same type",
                        "Undefined; depends on the bracket types"
                    ],
                    answerIndex: 0,
                    explanation: "Anything left on the stack was opened and never closed. The final emptiness check is a required half of the algorithm."
                ),
                QuizItem(
                    id: "dsa-stack-q2",
                    prompt: "Why does '([)]' fail even though the counts of each bracket match?",
                    options: [
                        "Brackets must nest, and ')' closes '[' which is still open",
                        "The counts do not actually match",
                        "It does not fail; it is balanced",
                        "The stack overflows"
                    ],
                    answerIndex: 0,
                    explanation: "Counting is not enough — order matters. When ')' arrives, the most recent unmatched opener is '[', so the nesting is invalid."
                ),
                QuizItem(
                    id: "dsa-stack-q3",
                    prompt: "Which is the strongest reason to rewrite a recursive DFS as an explicit stack?",
                    options: [
                        "To avoid a stack overflow on deep inputs",
                        "It is asymptotically faster",
                        "It uses less total memory",
                        "Recursion cannot express DFS"
                    ],
                    answerIndex: 0,
                    explanation: "Same complexity, same memory order — but the heap-allocated stack can grow far beyond the fixed call-stack limit."
                )
            ]))
        ]
    )

    // MARK: - Monotonic stack

    private static let monotonicStack = Topic(
        id: "dsa-monotonic-stack",
        track: .dsa,
        title: "Monotonic Stack",
        summary: "Answer \"next greater element\" for everything in one pass.",
        pattern: .monotonicStack,
        difficulty: .core,
        lessons: [
            Lesson(id: "dsa-monotonic-stack-concept", title: "Keeping the stack ordered", kind: .concept([
                .paragraph("Keep the stack sorted by holding indices whose values are still waiting for an answer. When a bigger value arrives, everything smaller on the stack has just found its answer and pops. Each index is pushed once and popped once, so the whole thing is O(n) even though it looks nested."),
                .code("""
                func nextGreater(_ values: [Int]) -> [Int?] {
                    var result = [Int?](repeating: nil, count: values.count)
                    var stack: [Int] = []                  // indices, values decreasing
                    for (i, value) in values.enumerated() {
                        while let top = stack.last, values[top] < value {
                            result[top] = value            // answered
                            stack.removeLast()
                        }
                        stack.append(i)
                    }
                    return result                          // leftovers stay nil
                }
                """),
                .callout(icon: "lightbulb", text: "Whatever remains on the stack at the end genuinely has no answer. That is not an edge case to patch — it is the result."),
                .heading("The family"),
                .bullets([
                    "Daily temperatures — days until it gets warmer",
                    "Largest rectangle in a histogram — the hardest common variant",
                    "Trapping rain water — one of several valid approaches",
                    "Stock span, and \"previous smaller element\" by flipping the comparison"
                ]),
                .complexity([
                    ComplexityRow("Whole pass", time: "O(n)", space: "O(n)"),
                    ComplexityRow("Per element, amortised", time: "O(1)", space: "—")
                ])
            ])),
            Lesson(id: "dsa-monotonic-stack-walk", title: "Pop as answers arrive", kind: .visualizer(.monotonicStack)),
            Lesson(id: "dsa-monotonic-stack-quiz", title: "Check yourself", kind: .quiz([
                QuizItem(
                    id: "dsa-monotonic-stack-q1",
                    prompt: "The loop is nested, yet the algorithm is O(n). Why?",
                    options: [
                        "Each index is pushed once and popped at most once",
                        "The inner loop runs at most twice",
                        "The stack never exceeds a constant size",
                        "It is actually O(n²)"
                    ],
                    answerIndex: 0,
                    explanation: "Total pops can never exceed total pushes, which is n. Amortised over the whole run that is linear work."
                ),
                QuizItem(
                    id: "dsa-monotonic-stack-q2",
                    prompt: "What do indices still on the stack at the end represent?",
                    options: [
                        "Elements with no greater element to their right",
                        "A bug — the stack should be empty",
                        "Elements that appear more than once",
                        "The largest k elements"
                    ],
                    answerIndex: 0,
                    explanation: "They were never popped because nothing bigger ever arrived, which is exactly the definition of having no next greater element."
                ),
                QuizItem(
                    id: "dsa-monotonic-stack-q3",
                    prompt: "To find the *previous smaller* element instead, what changes?",
                    options: [
                        "Keep the stack increasing and pop while the top is larger",
                        "Traverse the array twice",
                        "Use a queue instead of a stack",
                        "Sort the array first"
                    ],
                    answerIndex: 0,
                    explanation: "The direction of the comparison sets which extreme the stack preserves. Flipping it flips the question the pass answers."
                )
            ]))
        ]
    )

    // MARK: - Heap

    private static let heap = Topic(
        id: "dsa-heap",
        track: .dsa,
        title: "Heaps & Top-K",
        summary: "Keep only the k elements that matter.",
        pattern: .heap,
        difficulty: .core,
        lessons: [
            Lesson(id: "dsa-heap-concept", title: "Partial order is enough", kind: .concept([
                .paragraph("Sorting to find the top k does more work than the question asked for. A heap maintains only the property you need — the extreme element is at the root — and costs O(log n) to restore after a change."),
                .heading("Array-backed, no pointers"),
                .paragraph("A binary heap is stored as a plain array. The node at index i has children at 2i+1 and 2i+2, and parent at (i−1)/2. That is why heaps have no memory overhead beyond the array itself."),
                .code("""
                // Insert: append, then swim up while bigger than the parent.
                mutating func insert(_ value: Int) {
                    slots.append(value)
                    var i = slots.count - 1
                    while i > 0 {
                        let parent = (i - 1) / 2
                        guard slots[i] > slots[parent] else { break }
                        slots.swapAt(i, parent)
                        i = parent
                    }
                }
                """),
                .callout(icon: "lightbulb", text: "For \"k largest\", keep a MIN-heap of size k. The root is then the weakest survivor, so you compare and evict in O(log k). Reaching for a max-heap here is the common mistake."),
                .complexity([
                    ComplexityRow("Insert / extract", time: "O(log n)", space: "O(1)"),
                    ComplexityRow("Peek", time: "O(1)", space: "O(1)"),
                    ComplexityRow("Top-k of n, heap", time: "O(n log k)", space: "O(k)"),
                    ComplexityRow("Top-k of n, sort", time: "O(n log n)", space: "O(n)")
                ]),
                .paragraph("When k is small and n is huge — the usual streaming case — O(n log k) with O(k) memory is the difference between feasible and impossible.")
            ])),
            Lesson(id: "dsa-heap-walk", title: "Sift a value up", kind: .visualizer(.heapSiftUp)),
            Lesson(id: "dsa-heap-quiz", title: "Check yourself", kind: .quiz([
                QuizItem(
                    id: "dsa-heap-q1",
                    prompt: "To keep the 10 largest values from a billion-element stream, which structure?",
                    options: [
                        "A min-heap of size 10",
                        "A max-heap of size 10",
                        "A sorted array of all values",
                        "A hash map keyed by value"
                    ],
                    answerIndex: 0,
                    explanation: "The min-heap's root is the smallest of your current top 10, so one comparison decides whether a new value belongs. A max-heap would put the wrong element where you can cheaply reach it."
                ),
                QuizItem(
                    id: "dsa-heap-q2",
                    prompt: "In an array-backed heap, where are the children of index i?",
                    options: ["2i+1 and 2i+2", "i+1 and i+2", "i/2 and i/2+1", "2i and 2i+1"],
                    answerIndex: 0,
                    explanation: "For 0-based arrays it is 2i+1 and 2i+2, with parent (i−1)/2. The 2i / 2i+1 form belongs to 1-based indexing."
                ),
                QuizItem(
                    id: "dsa-heap-q3",
                    prompt: "What does a heap NOT give you?",
                    options: [
                        "A fully sorted ordering of its elements",
                        "O(1) access to the extreme element",
                        "O(log n) insertion",
                        "Storage in a flat array"
                    ],
                    answerIndex: 0,
                    explanation: "A heap only guarantees the parent–child relation. Siblings are unordered, which is exactly the work it skips to stay fast."
                )
            ]))
        ]
    )

    // MARK: - Linked list

    private static let linkedList = Topic(
        id: "dsa-linked-list",
        track: .dsa,
        title: "Linked Lists",
        summary: "Two speeds reveal cycles and midpoints in O(1) space.",
        pattern: .linkedList,
        difficulty: .core,
        lessons: [
            Lesson(id: "dsa-linked-list-concept", title: "Fast and slow pointers", kind: .concept([
                .paragraph("You cannot index into a linked list, so tricks that depend on knowing the length usually require two passes. Two pointers moving at different speeds get the same answers in one pass with no extra memory."),
                .code("""
                // Floyd's cycle detection
                func hasCycle(_ head: Node?) -> Bool {
                    var slow = head, fast = head
                    while fast != nil && fast?.next != nil {
                        slow = slow?.next            // one step
                        fast = fast?.next?.next      // two steps
                        if slow === fast { return true }
                    }
                    return false                     // fast reached nil
                }
                """),
                .paragraph("Why it must terminate: once both pointers are inside the loop, fast closes the gap by exactly one node per round. A gap that shrinks by one every round reaches zero — so if there is a cycle, they always meet."),
                .callout(icon: "lightbulb", text: "Follow-up you should expect: after they meet, reset one pointer to the head and advance both one step at a time. They meet again exactly at the cycle's entry point."),
                .heading("Other uses of the same trick"),
                .bullets([
                    "Middle of the list — when fast hits the end, slow is halfway",
                    "Nth node from the end — start fast n ahead, then move together",
                    "Palindrome check — find the middle, reverse the second half",
                    "Reversal — the three-pointer previous/current/next dance"
                ]),
                .complexity([
                    ComplexityRow("Cycle detection", time: "O(n)", space: "O(1)"),
                    ComplexityRow("With a visited set", time: "O(n)", space: "O(n)")
                ])
            ])),
            Lesson(id: "dsa-linked-list-walk", title: "Watch them meet", kind: .visualizer(.linkedListCycle)),
            Lesson(id: "dsa-linked-list-quiz", title: "Check yourself", kind: .quiz([
                QuizItem(
                    id: "dsa-linked-list-q1",
                    prompt: "Why are fast and slow pointers guaranteed to meet inside a cycle?",
                    options: [
                        "The gap between them shrinks by exactly one each round",
                        "Fast eventually laps slow twice",
                        "The cycle length is always even",
                        "They are not guaranteed to meet"
                    ],
                    answerIndex: 0,
                    explanation: "Relative speed is one node per round, so the gap decreases by one every time and must reach zero — no assumption about the loop's length needed."
                ),
                QuizItem(
                    id: "dsa-linked-list-q2",
                    prompt: "What does reaching nil prove?",
                    options: [
                        "There is no cycle",
                        "There is a cycle",
                        "The list is empty",
                        "The list is sorted"
                    ],
                    answerIndex: 0,
                    explanation: "A cycle has no end, so a pointer inside one can never reach nil. Terminating is the proof of acyclicity."
                ),
                QuizItem(
                    id: "dsa-linked-list-q3",
                    prompt: "Advantage of the two-pointer method over a visited set?",
                    options: [
                        "O(1) space instead of O(n)",
                        "Better time complexity",
                        "It also finds the cycle length",
                        "It works on unsorted lists"
                    ],
                    answerIndex: 0,
                    explanation: "Both are O(n) time. The pointer version carries no extra structure, which is the whole reason interviewers ask for it."
                )
            ]))
        ]
    )

    // MARK: - Trees

    private static let trees = Topic(
        id: "dsa-trees",
        track: .dsa,
        title: "Trees",
        summary: "Recurse into children, combine what comes back.",
        pattern: .tree,
        difficulty: .core,
        lessons: [
            Lesson(id: "dsa-trees-concept", title: "Four traversals, four uses", kind: .concept([
                .paragraph("Almost every tree question is a traversal with something small done at the visit. Choosing the right traversal is usually the entire insight."),
                .bullets([
                    "Pre-order (node, left, right) — copying or serialising a tree",
                    "In-order (left, node, right) — reads a BST in sorted order",
                    "Post-order (left, right, node) — anything needing children's results first, like height or deletion",
                    "Level-order — shortest paths, per-level answers; uses a queue, not recursion"
                ]),
                .code("""
                func maxDepth(_ node: Node?) -> Int {
                    guard let node else { return 0 }              // base case
                    return 1 + max(maxDepth(node.left), maxDepth(node.right))
                }
                """),
                .paragraph("That is post-order: both children are resolved before the node combines them. Most \"compute something about the whole subtree\" problems have this exact shape."),
                .heading("Binary search trees"),
                .paragraph("A BST adds the ordering property: everything left is smaller, everything right is larger. That turns search into binary search, O(log n) when balanced — and O(n) when it degenerates into a linked list, which is why self-balancing trees exist."),
                .callout(icon: "exclamationmark.triangle", text: "Validating a BST by comparing each node only against its immediate children is wrong. You must carry down a valid (min, max) range — a very common interview trap."),
                .complexity([
                    ComplexityRow("Traversal", time: "O(n)", space: "O(h) recursion"),
                    ComplexityRow("BST search, balanced", time: "O(log n)", space: "O(1) iterative"),
                    ComplexityRow("BST search, degenerate", time: "O(n)", space: "O(1)")
                ])
            ])),
            Lesson(id: "dsa-trees-walk", title: "Compare the traversals", kind: .visualizer(.treeTraversal)),
            Lesson(id: "dsa-trees-quiz", title: "Check yourself", kind: .quiz([
                QuizItem(
                    id: "dsa-trees-q1",
                    prompt: "Which traversal of a valid BST produces sorted output?",
                    options: ["In-order", "Pre-order", "Post-order", "Level-order"],
                    answerIndex: 0,
                    explanation: "Left subtree, node, right subtree visits everything smaller before the node and everything larger after — precisely sorted order."
                ),
                QuizItem(
                    id: "dsa-trees-q2",
                    prompt: "Computing the height of a tree naturally uses which traversal?",
                    options: ["Post-order", "Pre-order", "In-order", "Level-order"],
                    answerIndex: 0,
                    explanation: "A node's height depends on its children's heights, so children must be fully resolved first — that is post-order."
                ),
                QuizItem(
                    id: "dsa-trees-q3",
                    prompt: "Why is checking `node.left.value < node.value` insufficient to validate a BST?",
                    options: [
                        "A deep descendant can still violate an ancestor's bound",
                        "It fails on empty trees",
                        "It is too slow",
                        "It is actually sufficient"
                    ],
                    answerIndex: 0,
                    explanation: "A node in the left subtree must be smaller than the ancestor too, not just its parent. You have to pass a narrowing (min, max) range down the recursion."
                ),
                QuizItem(
                    id: "dsa-trees-q4",
                    prompt: "What is the space cost of recursive traversal on a degenerate tree of n nodes?",
                    options: ["O(n)", "O(1)", "O(log n)", "O(n log n)"],
                    answerIndex: 0,
                    explanation: "Recursion depth equals height, and a degenerate tree has height n — the case where an explicit stack or Morris traversal earns its keep."
                )
            ]))
        ]
    )

    // MARK: - Graphs

    private static let graphs = Topic(
        id: "dsa-graphs",
        track: .dsa,
        title: "Graph Traversal",
        summary: "Layers for shortest paths, depth for reachability.",
        pattern: .graph,
        difficulty: .core,
        lessons: [
            Lesson(id: "dsa-graphs-concept", title: "BFS versus DFS", kind: .concept([
                .paragraph("BFS and DFS are the same algorithm with one difference: which end of the pending collection you take from. A queue explores in rings of equal distance; a stack commits to one corridor until it dead-ends."),
                .code("""
                // Identical except for the removal. That single line is the
                // difference between "shortest path" and "some path".
                var pending = [start]
                while !pending.isEmpty {
                    let current = breadthFirst
                        ? pending.removeFirst()   // queue -> BFS
                        : pending.removeLast()    // stack -> DFS
                    ...
                }
                """),
                .callout(icon: "exclamationmark.triangle", text: "Mark nodes as seen when you enqueue them, not when you dequeue. Marking late lets the same node enter the queue several times and the complexity quietly degrades."),
                .heading("Choosing"),
                .bullets([
                    "Shortest path on an unweighted graph — BFS, always",
                    "Does a path exist / count components — either, DFS is usually less code",
                    "Cycle detection, topological order — DFS with colours, or Kahn's algorithm",
                    "Weighted shortest path — neither; that is Dijkstra"
                ]),
                .complexity([
                    ComplexityRow("BFS / DFS", time: "O(V + E)", space: "O(V)"),
                    ComplexityRow("Grid of r×c", time: "O(r·c)", space: "O(r·c)")
                ])
            ])),
            Lesson(id: "dsa-graphs-walk-bfs", title: "BFS: explore in rings", kind: .visualizer(.bfsGrid)),
            Lesson(id: "dsa-graphs-walk-dfs", title: "DFS: commit to a corridor", kind: .visualizer(.dfsGrid)),
            Lesson(id: "dsa-graphs-quiz", title: "Check yourself", kind: .quiz([
                QuizItem(
                    id: "dsa-graphs-q1",
                    prompt: "Why does BFS find the shortest path on an unweighted graph but DFS does not?",
                    options: [
                        "BFS finishes every node at distance d before any at d+1",
                        "BFS visits fewer nodes overall",
                        "DFS can revisit nodes",
                        "DFS does not terminate"
                    ],
                    answerIndex: 0,
                    explanation: "The queue enforces exploration in distance order, so the first time BFS reaches a node it has done so by a shortest route. DFS may reach it down a long detour first."
                ),
                QuizItem(
                    id: "dsa-graphs-q2",
                    prompt: "When should a node be marked visited in BFS?",
                    options: [
                        "When it is enqueued",
                        "When it is dequeued",
                        "After all its neighbours are processed",
                        "Only if it is the goal"
                    ],
                    answerIndex: 0,
                    explanation: "Marking on dequeue allows duplicates to pile up in the queue before any of them is processed, inflating both time and memory."
                ),
                QuizItem(
                    id: "dsa-graphs-q3",
                    prompt: "The graph has weighted edges and you need the cheapest path. What do you use?",
                    options: ["Dijkstra's algorithm", "BFS", "DFS", "Topological sort"],
                    answerIndex: 0,
                    explanation: "BFS counts edges, not cost. With weights you need a priority queue that always expands the cheapest frontier node — that is Dijkstra."
                ),
                QuizItem(
                    id: "dsa-graphs-q4",
                    prompt: "What is the space cost of BFS in the worst case?",
                    options: [
                        "O(V) — the queue can hold a large frontier",
                        "O(1)",
                        "O(E) only",
                        "O(log V)"
                    ],
                    answerIndex: 0,
                    explanation: "On a wide graph the frontier can approach the size of the vertex set — the practical reason DFS is sometimes preferred on very wide graphs."
                )
            ]))
        ]
    )

    // MARK: - Topological sort

    private static let topologicalSort = Topic(
        id: "dsa-topological-sort",
        track: .dsa,
        title: "Topological Sort",
        summary: "Order tasks so every dependency comes first.",
        pattern: .graph,
        difficulty: .advanced,
        lessons: [
            Lesson(id: "dsa-topological-sort-concept", title: "Kahn's algorithm", kind: .concept([
                .paragraph("Given dependencies, produce an order where nothing appears before something it needs. Repeatedly take any node with no remaining prerequisites, emit it, and remove its edges."),
                .code("""
                func topologicalOrder(_ graph: Graph) -> [Int]? {
                    var degrees = graph.inDegrees()
                    var ready = (0..<graph.count).filter { degrees[$0] == 0 }
                    var order: [Int] = []
                    while !ready.isEmpty {
                        let node = ready.removeFirst()
                        order.append(node)
                        for next in graph.outgoing(from: node) {
                            degrees[next] -= 1
                            if degrees[next] == 0 { ready.append(next) }
                        }
                    }
                    // Anything left never hit in-degree 0 — it is in a cycle.
                    return order.count == graph.count ? order : nil
                }
                """),
                .callout(icon: "lightbulb", text: "This is a cycle detector for free. If the emitted count falls short of the node count, the leftovers form a cycle — which is how \"can you finish all courses?\" is really answered."),
                .heading("Where it shows up"),
                .bullets([
                    "Course prerequisites and build dependency graphs",
                    "Task scheduling with ordering constraints",
                    "Package or module resolution",
                    "Spreadsheet formula recalculation order"
                ]),
                .complexity([
                    ComplexityRow("Kahn's algorithm", time: "O(V + E)", space: "O(V)")
                ])
            ])),
            Lesson(id: "dsa-topological-sort-walk", title: "Peel off the free nodes", kind: .visualizer(.topologicalSort)),
            Lesson(id: "dsa-topological-sort-quiz", title: "Check yourself", kind: .quiz([
                QuizItem(
                    id: "dsa-topological-sort-q1",
                    prompt: "Kahn's algorithm emits fewer nodes than the graph contains. What does that mean?",
                    options: [
                        "The graph has a cycle, so no valid order exists",
                        "The graph is disconnected",
                        "The starting node was chosen badly",
                        "The algorithm has a bug"
                    ],
                    answerIndex: 0,
                    explanation: "Nodes in a cycle each wait on another cycle member, so none ever reaches in-degree 0 — that is precisely the cycle-detection signal."
                ),
                QuizItem(
                    id: "dsa-topological-sort-q2",
                    prompt: "Can a graph have more than one valid topological order?",
                    options: [
                        "Yes, whenever several nodes are simultaneously free",
                        "No, the order is always unique",
                        "Only if the graph is disconnected",
                        "Only for graphs with under 10 nodes"
                    ],
                    answerIndex: 0,
                    explanation: "Any node with in-degree 0 is a legal next pick, so ties give multiple valid orders. Interview answers should say \"a\" valid order, not \"the\"."
                ),
                QuizItem(
                    id: "dsa-topological-sort-q3",
                    prompt: "Which graph type does topological sort require?",
                    options: [
                        "Directed acyclic",
                        "Undirected connected",
                        "Weighted directed",
                        "Any graph at all"
                    ],
                    answerIndex: 0,
                    explanation: "Direction encodes \"must come before\", and a cycle makes the requirement self-contradictory."
                )
            ]))
        ]
    )

    // MARK: - Union find

    private static let unionFind = Topic(
        id: "dsa-union-find",
        track: .dsa,
        title: "Union Find",
        summary: "Merge sets and answer connectivity in near-constant time.",
        pattern: .unionFind,
        difficulty: .advanced,
        lessons: [
            Lesson(id: "dsa-union-find-concept", title: "Disjoint sets", kind: .concept([
                .paragraph("Union find answers \"are these two in the same group?\" while groups keep merging. Each element points at a parent; the root identifies the set. Two optimisations make it effectively constant time."),
                .bullets([
                    "Union by size — always hang the smaller tree under the larger, keeping trees shallow",
                    "Path compression — on the way back from a find, point every node straight at the root"
                ]),
                .code("""
                mutating func find(_ x: Int) -> Int {
                    var root = x
                    while parent[root] != root { root = parent[root] }
                    var current = x                      // second pass: compress
                    while parent[current] != root {
                        let next = parent[current]
                        parent[current] = root
                        current = next
                    }
                    return root
                }
                """),
                .callout(icon: "lightbulb", text: "With both optimisations the amortised cost is O(α(n)), the inverse Ackermann function — under 5 for any input that fits in the universe. Treat it as constant, but know the name."),
                .heading("Where it shows up"),
                .bullets([
                    "Number of connected components",
                    "Cycle detection in an undirected graph — a union that changes nothing is a cycle",
                    "Kruskal's minimum spanning tree",
                    "Accounts merge, friend circles, percolation"
                ]),
                .complexity([
                    ComplexityRow("Find / union", time: "O(α(n)) ≈ O(1)", space: "O(n)"),
                    ComplexityRow("Without optimisation", time: "O(n) worst", space: "O(n)")
                ])
            ])),
            Lesson(id: "dsa-union-find-walk", title: "Merge the sets", kind: .visualizer(.unionFind)),
            Lesson(id: "dsa-union-find-quiz", title: "Check yourself", kind: .quiz([
                QuizItem(
                    id: "dsa-union-find-q1",
                    prompt: "During an undirected cycle check, union(a, b) reports the two were already joined. What does that mean?",
                    options: [
                        "This edge closes a cycle",
                        "The edge is a duplicate and can be ignored",
                        "The graph is disconnected",
                        "a and b are the same node"
                    ],
                    answerIndex: 0,
                    explanation: "They were already connected by some earlier path, so adding a direct edge creates a second route between them — a cycle."
                ),
                QuizItem(
                    id: "dsa-union-find-q2",
                    prompt: "What does path compression do?",
                    options: [
                        "Repoints nodes directly at the root during find",
                        "Removes nodes from the structure",
                        "Sorts elements by set size",
                        "Compresses memory usage"
                    ],
                    answerIndex: 0,
                    explanation: "Flattening the path makes every later find on those nodes immediate — the cost of one traversal is paid forward."
                ),
                QuizItem(
                    id: "dsa-union-find-q3",
                    prompt: "Union find is a poor fit for which task?",
                    options: [
                        "Listing the shortest path between two nodes",
                        "Counting connected components",
                        "Detecting cycles while adding edges",
                        "Building a minimum spanning tree"
                    ],
                    answerIndex: 0,
                    explanation: "It tracks membership, not routes. It can tell you two nodes are connected but keeps no information about how."
                )
            ]))
        ]
    )

    // MARK: - Backtracking

    private static let backtracking = Topic(
        id: "dsa-backtracking",
        track: .dsa,
        title: "Backtracking",
        summary: "Choose, explore, undo — enumerate without repeating work.",
        pattern: .backtracking,
        difficulty: .advanced,
        lessons: [
            Lesson(id: "dsa-backtracking-concept", title: "The choose/explore/undo loop", kind: .concept([
                .paragraph("Backtracking is DFS over the space of partial solutions. Every problem in the family has the same three-line skeleton — the interesting part is the pruning."),
                .code("""
                func explore(_ index: Int) {
                    if isComplete { record(current); return }
                    for choice in options(at: index) {
                        guard isValid(choice) else { continue }   // prune early
                        current.append(choice)      // choose
                        explore(index + 1)          // explore
                        current.removeLast()        // undo
                    }
                }
                """),
                .callout(icon: "exclamationmark.triangle", text: "The undo is not optional and it is where bugs hide. Forget it and later branches inherit state from earlier ones, producing answers that look almost right."),
                .heading("Pruning is the whole game"),
                .paragraph("Naive N-Queens tries every arrangement. Checking column and diagonal conflicts before recursing cuts the tree by orders of magnitude. In an interview, the pruning rule is what earns the credit — the skeleton is boilerplate."),
                .bullets([
                    "Subsets and combinations — take it or skip it at each index",
                    "Permutations — track which elements are already used",
                    "N-Queens, Sudoku — validity check before descending",
                    "Word search on a grid — mark the cell, recurse, unmark"
                ]),
                .complexity([
                    ComplexityRow("Subsets", time: "O(2ⁿ)", space: "O(n) depth"),
                    ComplexityRow("Permutations", time: "O(n!)", space: "O(n) depth")
                ]),
                .paragraph("Exponential is expected here. Say so plainly, then show the pruning that makes it tractable in practice.")
            ])),
            Lesson(id: "dsa-backtracking-quiz", title: "Check yourself", kind: .quiz([
                QuizItem(
                    id: "dsa-backtracking-q1",
                    prompt: "What happens if you forget the undo step?",
                    options: [
                        "Later branches inherit state from earlier ones",
                        "The recursion never terminates",
                        "It is only a performance problem",
                        "Nothing — the undo is optional"
                    ],
                    answerIndex: 0,
                    explanation: "The shared partial solution keeps stale choices, so sibling branches build on decisions that were never made in them."
                ),
                QuizItem(
                    id: "dsa-backtracking-q2",
                    prompt: "How many subsets does a set of n distinct elements have?",
                    options: ["2ⁿ", "n!", "n²", "2n"],
                    answerIndex: 0,
                    explanation: "Each element is independently in or out, giving 2ⁿ — which is also the lower bound on any algorithm that must list them all."
                ),
                QuizItem(
                    id: "dsa-backtracking-q3",
                    prompt: "In an interview, what most improves a backtracking answer?",
                    options: [
                        "Pruning invalid branches before recursing",
                        "Converting the recursion to a loop",
                        "Memoising the results",
                        "Sorting the input first"
                    ],
                    answerIndex: 0,
                    explanation: "Pruning is the difference between exploring the whole tree and exploring a sliver of it. Memoisation belongs to overlapping-subproblem DP, which backtracking usually does not have."
                )
            ]))
        ]
    )

    // MARK: - Dynamic programming

    private static let dynamicProgramming = Topic(
        id: "dsa-dynamic-programming",
        track: .dsa,
        title: "Dynamic Programming",
        summary: "Solve each subproblem once and write the answer down.",
        pattern: .dynamicProgramming,
        difficulty: .advanced,
        lessons: [
            Lesson(id: "dsa-dp-concept", title: "Finding the recurrence", kind: .concept([
                .paragraph("DP applies when a problem has optimal substructure (the best answer is built from best answers to smaller versions) and overlapping subproblems (the same smaller version is needed repeatedly). Without overlap you have plain recursion; without substructure, DP does not apply at all."),
                .heading("Write the recurrence first"),
                .paragraph("Every DP is one recurrence plus a base case. Get those on paper before writing any code — the implementation is mechanical afterwards."),
                .code("""
                // "Best total from non-adjacent values" — the house robber shape.
                // best[i] = max(best[i-1],            skip this one
                //               best[i-2] + value[i]) take it
                func maxNonAdjacent(_ values: [Int]) -> Int {
                    var skip = 0, take = 0
                    for value in values {
                        let newTake = skip + value
                        skip = max(skip, take)      // rolling: only two states
                        take = newTake
                    }
                    return max(skip, take)
                }
                """),
                .callout(icon: "lightbulb", text: "If the recurrence only reaches back a fixed number of rows, you do not need the whole table. Collapsing O(n) memory to O(1) is a standard follow-up — have it ready."),
                .heading("Top-down or bottom-up"),
                .bullets([
                    "Memoised recursion — closest to the recurrence, easiest to derive under pressure",
                    "Bottom-up table — no recursion depth limit, and easier to space-optimise",
                    "Start top-down to find the recurrence, then convert if asked"
                ]),
                .complexity([
                    ComplexityRow("1D (house robber)", time: "O(n)", space: "O(1) rolled"),
                    ComplexityRow("2D (LCS, edit distance)", time: "O(n·m)", space: "O(min(n,m)) rolled"),
                    ComplexityRow("Naive recursion", time: "O(2ⁿ)", space: "O(n)")
                ])
            ])),
            Lesson(id: "dsa-dp-walk", title: "Fill the LCS table", kind: .visualizer(.dpTable)),
            Lesson(id: "dsa-dp-quiz", title: "Check yourself", kind: .quiz([
                QuizItem(
                    id: "dsa-dp-q1",
                    prompt: "Which pair of properties signals a DP problem?",
                    options: [
                        "Optimal substructure and overlapping subproblems",
                        "Sorted input and a monotonic predicate",
                        "A cycle-free graph and weighted edges",
                        "Constant space and linear time"
                    ],
                    answerIndex: 0,
                    explanation: "Without overlap, memoising buys nothing and you just have recursion. Without optimal substructure, combining sub-answers is invalid."
                ),
                QuizItem(
                    id: "dsa-dp-q2",
                    prompt: "In the LCS table, what do you do when the two characters match?",
                    options: [
                        "Take the diagonal value and add 1",
                        "Take the larger of above and left",
                        "Take the smaller of above and left",
                        "Reset the cell to 0"
                    ],
                    answerIndex: 0,
                    explanation: "A match extends the best answer for both strings minus their last character — that is the diagonal cell, plus one for the new pair."
                ),
                QuizItem(
                    id: "dsa-dp-q3",
                    prompt: "A DP recurrence only looks back two rows. What follows?",
                    options: [
                        "Space can be reduced to O(1) with rolling variables",
                        "It cannot be written bottom-up",
                        "Time complexity also drops",
                        "It needs memoisation instead of a table"
                    ],
                    answerIndex: 0,
                    explanation: "Rows older than the lookback are dead. Keeping only the live ones is a free memory win and a very common follow-up."
                ),
                QuizItem(
                    id: "dsa-dp-q4",
                    prompt: "Naive recursive Fibonacci is exponential. Why does memoisation make it linear?",
                    options: [
                        "Each of the n distinct subproblems is computed once",
                        "It removes the recursion",
                        "It uses less memory per call",
                        "It converts multiplication into addition"
                    ],
                    answerIndex: 0,
                    explanation: "The exponential blowup is entirely recomputation. There are only n distinct inputs, so caching them bounds the work at n."
                )
            ]))
        ]
    )

    // MARK: - Intervals

    private static let intervals = Topic(
        id: "dsa-intervals",
        track: .dsa,
        title: "Intervals",
        summary: "Sort by start, then merge or sweep.",
        pattern: .intervals,
        difficulty: .core,
        lessons: [
            Lesson(id: "dsa-intervals-concept", title: "Sort first, then it's easy", kind: .concept([
                .paragraph("Nearly every interval problem opens with a sort. Once intervals are ordered by start, an overlap can only involve the one immediately before, which collapses a quadratic comparison into a single pass."),
                .code("""
                func merge(_ intervals: [ClosedRange<Int>]) -> [ClosedRange<Int>] {
                    let sorted = intervals.sorted { $0.lowerBound < $1.lowerBound }
                    var merged: [ClosedRange<Int>] = []
                    for interval in sorted {
                        if let last = merged.last, interval.lowerBound <= last.upperBound {
                            merged[merged.count - 1] =
                                last.lowerBound...max(last.upperBound, interval.upperBound)
                        } else {
                            merged.append(interval)
                        }
                    }
                    return merged
                }
                """),
                .callout(icon: "exclamationmark.triangle", text: "Use max() when extending. The next interval may start inside the previous one but end before it — taking its end unconditionally silently truncates the range."),
                .heading("The sweep line"),
                .paragraph("For \"how many meetings overlap at once\", forget the intervals and keep the endpoints: +1 at each start, −1 at each end, sort, then sweep and track the running maximum."),
                .complexity([
                    ComplexityRow("Sort", time: "O(n log n)", space: "O(n)"),
                    ComplexityRow("Merge pass", time: "O(n)", space: "O(n)"),
                    ComplexityRow("Sweep line", time: "O(n log n)", space: "O(n)")
                ])
            ])),
            Lesson(id: "dsa-intervals-quiz", title: "Check yourself", kind: .quiz([
                QuizItem(
                    id: "dsa-intervals-q1",
                    prompt: "After sorting by start time, which intervals can overlap the current one?",
                    options: [
                        "Only the most recently merged interval",
                        "Any interval seen so far",
                        "Only the very next interval",
                        "All of them — sorting does not help"
                    ],
                    answerIndex: 0,
                    explanation: "Sorted starts mean anything earlier ends no later than the running merge, so comparing against the last merged interval is sufficient."
                ),
                QuizItem(
                    id: "dsa-intervals-q2",
                    prompt: "Minimum meeting rooms for a set of intervals. Best approach?",
                    options: [
                        "Sweep the endpoints, tracking a running count",
                        "Merge all overlapping intervals and count them",
                        "Sort by end time and count",
                        "Use a hash map of start times"
                    ],
                    answerIndex: 0,
                    explanation: "The answer is the peak simultaneous overlap. Merging loses that information — a merged block says nothing about how many meetings stacked inside it."
                ),
                QuizItem(
                    id: "dsa-intervals-q3",
                    prompt: "Why use max() when extending a merged interval's end?",
                    options: [
                        "The new interval may be entirely contained in the current one",
                        "To handle negative values",
                        "To keep the list sorted",
                        "It is only a style preference"
                    ],
                    answerIndex: 0,
                    explanation: "[1,10] followed by [2,3] overlaps, but taking 3 as the new end would drop everything from 4 to 10."
                )
            ]))
        ]
    )

    // MARK: - Sorting

    private static let sorting = Topic(
        id: "dsa-sorting",
        track: .dsa,
        title: "Sorting",
        summary: "Know the trade-offs, not just the calls.",
        pattern: .sorting,
        difficulty: .core,
        lessons: [
            Lesson(id: "dsa-sorting-concept", title: "What interviewers actually ask", kind: .concept([
                .paragraph("You will rarely implement a sort. You will regularly be asked why one is chosen over another, what stability means, and why O(n log n) is a floor for comparison sorts."),
                .heading("Merge sort"),
                .paragraph("Split until single elements, then merge sorted halves. Because both halves are already ordered, merging is one linear pass. Stable, predictable, and the natural fit for linked lists and data too large for memory."),
                .code("""
                func merge(_ left: [Int], _ right: [Int]) -> [Int] {
                    var result: [Int] = [], i = 0, j = 0
                    while i < left.count && j < right.count {
                        if left[i] <= right[j] { result.append(left[i]); i += 1 }
                        else                   { result.append(right[j]); j += 1 }
                    }
                    return result + left[i...] + right[j...]
                }
                """),
                .callout(icon: "lightbulb", text: "`<=` rather than `<` is what makes the merge stable: on a tie the left element goes first, preserving the original relative order."),
                .complexity([
                    ComplexityRow("Merge sort", time: "O(n log n) always", space: "O(n)"),
                    ComplexityRow("Quick sort", time: "O(n log n) avg, O(n²) worst", space: "O(log n)"),
                    ComplexityRow("Heap sort", time: "O(n log n) always", space: "O(1)"),
                    ComplexityRow("Counting sort", time: "O(n + k)", space: "O(k)")
                ]),
                .paragraph("The O(n log n) bound applies to comparison sorts. Counting and radix sort beat it by not comparing — they exploit knowledge of the key range, which is why they are the right answer when asked to sort ages or bytes.")
            ])),
            Lesson(id: "dsa-sorting-walk", title: "Merge the halves", kind: .visualizer(.mergeSort)),
            Lesson(id: "dsa-sorting-quiz", title: "Check yourself", kind: .quiz([
                QuizItem(
                    id: "dsa-sorting-q1",
                    prompt: "What does it mean for a sort to be stable?",
                    options: [
                        "Equal elements keep their original relative order",
                        "It never hits its worst case",
                        "It uses constant extra memory",
                        "It performs the same on all inputs"
                    ],
                    answerIndex: 0,
                    explanation: "Stability matters when sorting by a secondary key after a primary one — an unstable sort silently scrambles the earlier ordering."
                ),
                QuizItem(
                    id: "dsa-sorting-q2",
                    prompt: "Why can counting sort beat O(n log n)?",
                    options: [
                        "It does not compare elements to each other",
                        "It uses more memory",
                        "It is only faster on small inputs",
                        "It is not actually faster"
                    ],
                    answerIndex: 0,
                    explanation: "The n log n bound is a theorem about comparison sorts. Counting sort indexes by value instead, escaping the bound at the cost of needing a bounded key range."
                ),
                QuizItem(
                    id: "dsa-sorting-q3",
                    prompt: "You must sort data far larger than memory. Which algorithm suits it?",
                    options: [
                        "Merge sort — it works well on sequential chunks",
                        "Quick sort — best average case",
                        "Heap sort — constant space",
                        "Insertion sort — simple"
                    ],
                    answerIndex: 0,
                    explanation: "External merge sort sorts chunks that fit in memory, then merges them with sequential reads — exactly the access pattern disks and networks reward."
                ),
                QuizItem(
                    id: "dsa-sorting-q4",
                    prompt: "When does quick sort degrade to O(n²)?",
                    options: [
                        "When pivots repeatedly split off almost nothing",
                        "When the input contains duplicates",
                        "When the input is very large",
                        "It never does"
                    ],
                    answerIndex: 0,
                    explanation: "Consistently extreme pivots — classically an already-sorted array with a first-element pivot — give n levels of recursion instead of log n. Randomised or median-of-three pivots avoid it."
                )
            ]))
        ]
    )
}
