//
//  TrackView.swift
//  DSAConqueror
//
//  Topic list for a track, plus the topic's own lesson list.
//
//  Nothing is locked. This is a study tool for someone who may have an
//  interview on graphs tomorrow — gating content behind earlier lessons would
//  work against the only thing that matters here.
//

import SwiftUI

struct TrackView: View {

    @Environment(ProgressStore.self) private var progress

    let track: Track

    private var topics: [Topic] { Curriculum.topics(in: track) }

    var body: some View {
        ScrollView {
            LazyVStack(spacing: 14) {
                header

                ForEach(Difficulty.allCases, id: \.self) { difficulty in
                    let group = topics.filter { $0.difficulty == difficulty }
                    if !group.isEmpty {
                        section(difficulty, topics: group)
                    }
                }
            }
            .padding()
            .frame(maxWidth: 700)
            .frame(maxWidth: .infinity)
        }
        .navigationTitle(track.shortTitle)
        #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
        #endif
    }

    // MARK: - Header

    private var header: some View {
        let mastery = progress.state.mastery(of: track)
        let next = progress.state.nextLesson(in: track)

        return VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("\(mastery)% complete")
                        .font(.headline)
                        .monospacedDigit()
                    Text("\(topics.count) topics · \(topics.flatMap(\.lessons).count) lessons")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Image(systemName: track.systemImage)
                    .font(.title2)
                    .foregroundStyle(.tint)
            }

            ProgressView(value: Double(mastery), total: 100)

            if let next {
                NavigationLink(value: LessonRoute(topic: next.topic, lesson: next.lesson)) {
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Continue")
                                .font(.caption.weight(.bold))
                                .foregroundStyle(.secondary)
                            Text(next.lesson.title)
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(.primary)
                            Text(next.topic.title)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                        Image(systemName: "arrow.right.circle.fill")
                            .font(.title2)
                            .foregroundStyle(.tint)
                    }
                    .padding(12)
                    .background(Color.accentColor.opacity(0.10), in: RoundedRectangle(cornerRadius: 12))
                    .contentShape(RoundedRectangle(cornerRadius: 12))
                }
                .buttonStyle(.plain)
            }
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 18))
        .accessibilityElement(children: .contain)
    }

    // MARK: - Sections

    private func section(_ difficulty: Difficulty, topics: [Topic]) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(difficulty.title.uppercased())
                .font(.caption.weight(.bold))
                .foregroundStyle(.secondary)
                .padding(.top, 6)

            ForEach(topics) { topic in
                NavigationLink(value: topic) { card(topic) }
                    .buttonStyle(.plain)
            }
        }
    }

    private func card(_ topic: Topic) -> some View {
        let mastery = progress.state.mastery(of: topic)
        let complete = progress.state.isComplete(topic)

        return HStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(complete ? Color.green.opacity(0.20) : Color.accentColor.opacity(0.14))
                    .frame(width: 46, height: 46)
                Image(systemName: complete ? "checkmark" : topic.systemImage)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(complete ? .green : .accentColor)
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(topic.title)
                    .font(.headline)
                Text(topic.summary)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)

                HStack(spacing: 6) {
                    Text("\(topic.lessons.count) lessons")
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(.secondary)
                    if mastery > 0 && !complete {
                        Text("· \(mastery)%")
                            .font(.caption2.weight(.bold))
                            .foregroundStyle(.tint)
                            .monospacedDigit()
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            Image(systemName: "chevron.right")
                .font(.caption.weight(.semibold))
                .foregroundStyle(.tertiary)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 16))
        .contentShape(RoundedRectangle(cornerRadius: 16))
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(topic.title). \(topic.summary). \(topic.lessons.count) lessons. \(complete ? "Complete" : "\(mastery) percent complete")")
    }
}

// MARK: - Routing

/// A lesson plus its owning topic, so navigation can push straight to a lesson
/// from the review queue or the continue button.
struct LessonRoute: Hashable {
    let topic: Topic
    let lesson: Lesson
}

// MARK: - Topic detail

struct TopicDetailView: View {

    @Environment(ProgressStore.self) private var progress

    let topic: Topic

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                VStack(alignment: .leading, spacing: 8) {
                    if let pattern = topic.pattern {
                        Label(pattern.rawValue, systemImage: pattern.systemImage)
                            .font(.caption.weight(.bold))
                            .padding(.horizontal, 10)
                            .padding(.vertical, 5)
                            .background(Color.secondary.opacity(0.12), in: Capsule())
                    }

                    Text(topic.summary)
                        .font(.title3.weight(.medium))
                        .fixedSize(horizontal: false, vertical: true)

                    if let pattern = topic.pattern {
                        Text(pattern.tagline)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }

                ProgressView(value: Double(progress.state.mastery(of: topic)), total: 100) {
                    Text("\(progress.state.mastery(of: topic))% complete")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.secondary)
                }

                ForEach(topic.lessons) { lesson in
                    NavigationLink(value: LessonRoute(topic: topic, lesson: lesson)) {
                        row(lesson)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding()
            .frame(maxWidth: 700)
            .frame(maxWidth: .infinity)
        }
        .navigationTitle(topic.title)
        #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
        #endif
    }

    private func row(_ lesson: Lesson) -> some View {
        let passed = progress.state.hasPassed(lesson.id)
        let best = progress.state.bestScore(for: lesson.id)

        return HStack(spacing: 12) {
            Image(systemName: passed ? "checkmark.circle.fill" : lesson.kind.systemImage)
                .font(.body)
                .foregroundStyle(passed ? .green : .accentColor)
                .frame(width: 26)

            VStack(alignment: .leading, spacing: 2) {
                Text(lesson.title)
                    .font(.subheadline.weight(.semibold))
                    .frame(maxWidth: .infinity, alignment: .leading)
                Text(lesson.label)
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(.secondary)
            }

            if best > 0 {
                Text("\(best)")
                    .font(.caption.weight(.bold))
                    .monospacedDigit()
                    .foregroundStyle(passed ? .green : .secondary)
            }

            Image(systemName: "chevron.right")
                .font(.caption2.weight(.semibold))
                .foregroundStyle(.tertiary)
        }
        .padding(12)
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 14))
        .contentShape(RoundedRectangle(cornerRadius: 14))
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(lesson.title), \(lesson.label)\(passed ? ", cleared" : "")\(best > 0 ? ", best score \(best)" : "")")
    }
}
