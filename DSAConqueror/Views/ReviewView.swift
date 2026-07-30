//
//  ReviewView.swift
//  DSAConqueror
//
//  The spaced-repetition queue. Cleared lessons come back on a widening
//  schedule; missing one sends it back to daily review.
//

import SwiftUI

struct ReviewView: View {

    @Environment(ProgressStore.self) private var progress

    private var due: [(topic: Topic, lesson: Lesson)] {
        progress.state.dueLessonIDs(on: progress.today).compactMap { id in
            guard let topic = Curriculum.topic(forLessonID: id),
                  let lesson = Curriculum.lesson(id: id) else { return nil }
            return (topic, lesson)
        }
    }

    var body: some View {
        NavigationStack {
            Group {
                if due.isEmpty {
                    emptyState
                } else {
                    list
                }
            }
            .navigationTitle("Review")
            .navigationDestination(for: LessonRoute.self) { route in
                LessonView(topic: route.topic, lesson: route.lesson)
            }
        }
    }

    private var list: some View {
        ScrollView {
            LazyVStack(spacing: 12) {
                header

                ForEach(due, id: \.lesson.id) { entry in
                    NavigationLink(value: LessonRoute(topic: entry.topic, lesson: entry.lesson)) {
                        row(entry)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding()
            .frame(maxWidth: 700)
            .frame(maxWidth: .infinity)
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("\(due.count) lesson\(due.count == 1 ? "" : "s") due")
                .font(.headline)
            Text("Each lesson you clear comes back after 1, 2, 4, 8, then 16 days. Missing one resets it to daily until it sticks.")
                .font(.caption)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 16))
    }

    private var emptyState: some View {
        ContentUnavailableView {
            Label("Nothing due", systemImage: "checkmark.circle")
        } description: {
            Text("Clear some lessons and they will come back here on a schedule, so what you learn today is still there on interview day.")
        }
    }

    private func row(_ entry: (topic: Topic, lesson: Lesson)) -> some View {
        let record = progress.state.record(for: entry.lesson.id)
        let overdue = progress.state.dueDay(for: entry.lesson.id).map { progress.today - $0 } ?? 0

        return HStack(spacing: 12) {
            Image(systemName: entry.lesson.kind.systemImage)
                .foregroundStyle(.tint)
                .frame(width: 26)

            VStack(alignment: .leading, spacing: 2) {
                Text(entry.lesson.title)
                    .font(.subheadline.weight(.semibold))
                    .frame(maxWidth: .infinity, alignment: .leading)
                Text(entry.topic.title)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            VStack(alignment: .trailing, spacing: 2) {
                Text(overdue == 0 ? "today" : "\(overdue)d late")
                    .font(.caption2.weight(.bold))
                    .foregroundStyle(overdue > 0 ? .orange : .secondary)
                Text("box \(record.box + 1)")
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
            }
        }
        .padding(12)
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 14))
        .contentShape(RoundedRectangle(cornerRadius: 14))
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(entry.lesson.title), from \(entry.topic.title), \(overdue == 0 ? "due today" : "\(overdue) days overdue")")
    }
}
