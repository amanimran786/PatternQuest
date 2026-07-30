//
//  LearnView.swift
//  DSAConqueror
//
//  Track picker and the navigation host for everything under it.
//

import SwiftUI

struct LearnView: View {

    @Environment(ProgressStore.self) private var progress

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVStack(spacing: 14) {
                    resumeCard

                    ForEach(Track.allCases) { track in
                        NavigationLink(value: track) { card(track) }
                            .buttonStyle(.plain)
                    }
                }
                .padding()
                .frame(maxWidth: 700)
                .frame(maxWidth: .infinity)
            }
            .navigationTitle("PatternQuest")
            .navigationDestination(for: Track.self) { TrackView(track: $0) }
            .navigationDestination(for: Topic.self) { TopicDetailView(topic: $0) }
            .navigationDestination(for: LessonRoute.self) { route in
                LessonView(topic: route.topic, lesson: route.lesson)
            }
        }
    }

    // MARK: - Resume

    /// Offers the next uncleared lesson from whichever track is furthest along
    /// but unfinished, so "continue" means something on a four-track app.
    private var resumeCard: some View {
        let next = Track.allCases
            .compactMap { track -> (Track, Topic, Lesson)? in
                guard let step = progress.state.nextLesson(in: track) else { return nil }
                return (track, step.topic, step.lesson)
            }
            .max { progress.state.mastery(of: $0.0) < progress.state.mastery(of: $1.0) }

        return Group {
            if let next {
                NavigationLink(value: LessonRoute(topic: next.1, lesson: next.2)) {
                    HStack(spacing: 14) {
                        VStack(alignment: .leading, spacing: 3) {
                            Text("Continue")
                                .font(.caption.weight(.bold))
                                .foregroundStyle(.secondary)
                            Text(next.2.title)
                                .font(.headline)
                                .foregroundStyle(.primary)
                                .multilineTextAlignment(.leading)
                            Text("\(next.0.shortTitle) · \(next.1.title)")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)

                        Image(systemName: "arrow.right.circle.fill")
                            .font(.title)
                            .foregroundStyle(.tint)
                    }
                    .padding()
                    .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 18))
                    .contentShape(RoundedRectangle(cornerRadius: 18))
                }
                .buttonStyle(.plain)
            } else {
                Label("Every lesson cleared", systemImage: "trophy.fill")
                    .font(.headline)
                    .foregroundStyle(.yellow)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 18))
            }
        }
    }

    // MARK: - Track card

    private func card(_ track: Track) -> some View {
        let topics = Curriculum.topics(in: track)
        let lessons = topics.flatMap(\.lessons)
        let mastery = progress.state.mastery(of: track)

        return HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .fill(mastery == 100 ? Color.green.opacity(0.20) : Color.accentColor.opacity(0.14))
                    .frame(width: 50, height: 50)
                Image(systemName: track.systemImage)
                    .font(.system(size: 21, weight: .semibold))
                    .foregroundStyle(mastery == 100 ? .green : .accentColor)
            }

            VStack(alignment: .leading, spacing: 5) {
                Text(track.title)
                    .font(.headline)
                    .multilineTextAlignment(.leading)

                Text("\(topics.count) topics · \(lessons.count) lessons")
                    .font(.caption)
                    .foregroundStyle(.secondary)

                ProgressView(value: Double(mastery), total: 100)
                    .tint(mastery == 100 ? .green : .accentColor)
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            Text("\(mastery)%")
                .font(.subheadline.weight(.bold))
                .monospacedDigit()
                .foregroundStyle(mastery == 100 ? .green : .secondary)

            Image(systemName: "chevron.right")
                .font(.caption.weight(.semibold))
                .foregroundStyle(.tertiary)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 16))
        .contentShape(RoundedRectangle(cornerRadius: 16))
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(track.title), \(topics.count) topics, \(lessons.count) lessons, \(mastery) percent complete")
    }
}
