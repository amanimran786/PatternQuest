//
//  LessonView.swift
//  DSAConqueror
//
//  Routes a lesson to the renderer for its kind and funnels every score into
//  the one place that records progress.
//

import SwiftUI

struct LessonView: View {

    @Environment(ProgressStore.self) private var progress

    let topic: Topic
    let lesson: Lesson

    var body: some View {
        content
            .navigationTitle(lesson.title)
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            #endif
            .toolbar {
                ToolbarItem(placement: .automatic) {
                    if progress.state.hasPassed(lesson.id) {
                        Label("Cleared", systemImage: "checkmark.seal.fill")
                            .labelStyle(.iconOnly)
                            .foregroundStyle(.green)
                            .accessibilityLabel("Lesson cleared")
                    }
                }
            }
    }

    @ViewBuilder
    private var content: some View {
        switch lesson.kind {
        case .concept(let blocks):
            ConceptLessonView(
                blocks: blocks,
                isComplete: progress.state.hasPassed(lesson.id),
                onComplete: { record(100) }
            )

        case .quiz(let items):
            QuizLessonView(items: items, onScore: record)

        case .estimation(let drills):
            EstimationLessonView(drills: drills, onScore: record)

        case .caseStudy(let study):
            CaseStudyLessonView(study: study, onScore: record)

        case .approachLab:
            ApproachLabView(onScore: record)

        case .query(let scenario):
            QueryLessonView(scenario: scenario, onScore: record)

        case .visualizer(let kind):
            walkthrough(kind)
        }
    }

    @ViewBuilder
    private func walkthrough(_ kind: VisualizerKind) -> some View {
        switch kind {
        case .slidingWindow: SlidingWindowWalkthrough(onScore: record)
        case .twoPointers: TwoPointersWalkthrough(onScore: record)
        case .binarySearch: BinarySearchWalkthrough(onScore: record)
        case .prefixSum: PrefixSumWalkthrough(onScore: record)
        case .monotonicStack: MonotonicStackWalkthrough(onScore: record)
        case .heapSiftUp: HeapWalkthrough(onScore: record)
        case .mergeSort: MergeSortWalkthrough(onScore: record)
        case .bfsGrid: GridSearchWalkthrough(breadthFirst: true, onScore: record)
        case .dfsGrid: GridSearchWalkthrough(breadthFirst: false, onScore: record)
        case .balancedBrackets: BracketWalkthrough(onScore: record)
        case .linkedListCycle: LinkedListWalkthrough(onScore: record)
        case .treeTraversal: TreeWalkthrough(onScore: record)
        case .unionFind: UnionFindWalkthrough(onScore: record)
        case .topologicalSort: TopologicalWalkthrough(onScore: record)
        case .dpTable: DPTableWalkthrough(onScore: record)
        }
    }

    private func record(_ score: Int) {
        progress.record(score: score, for: lesson.id)
    }
}
