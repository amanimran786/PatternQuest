//
//  DashboardView.swift
//  DSAConqueror
//
//  Progress overview: streak, per-track mastery, and the reset control.
//

import SwiftUI

struct DashboardView: View {

    @Environment(ProgressStore.self) private var progress

    @State private var isConfirmingReset = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    streakCard
                    trackCards
                    activityStrip

                    Button(role: .destructive) {
                        isConfirmingReset = true
                    } label: {
                        Label("Reset all progress", systemImage: "trash")
                            .frame(maxWidth: .infinity)
                            .frame(height: 44)
                    }
                    .buttonStyle(.bordered)
                    .padding(.top, 8)
                }
                .padding()
                .frame(maxWidth: 700)
                .frame(maxWidth: .infinity)
            }
            .navigationTitle("Progress")
            .confirmationDialog(
                "Reset all progress?",
                isPresented: $isConfirmingReset,
                titleVisibility: .visible
            ) {
                Button("Reset everything", role: .destructive) { progress.resetAll() }
                Button("Cancel", role: .cancel) { }
            } message: {
                Text("Every score, your streak, and the review schedule are cleared. This cannot be undone.")
            }
        }
    }

    // MARK: - Streak

    private var streakCard: some View {
        let streak = progress.streak
        let longest = progress.state.longestStreak

        return HStack(spacing: 12) {
            figure("\(streak)", caption: "day streak", tint: streak > 0 ? .orange : .secondary)
            Divider().frame(height: 50)
            figure("\(progress.state.totalXP)", caption: "XP")
            Divider().frame(height: 50)
            figure("\(longest)", caption: "best streak")
        }
        .padding()
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 18))
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(streak) day streak, \(progress.state.totalXP) XP, best streak \(longest) days")
    }

    /// XP reaches four digits well before the curriculum is finished, so these
    /// have to shrink rather than wrap — a wrapped "200" reads as "20" then "0".
    private func figure(_ value: String, caption: String, tint: Color = .primary) -> some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.system(size: 40, weight: .bold, design: .rounded))
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.4)
                .contentTransition(.numericText())
                .foregroundStyle(tint)
            Text(caption)
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - Tracks

    private var trackCards: some View {
        VStack(spacing: 12) {
            ForEach(Track.allCases) { track in
                let topics = Curriculum.topics(in: track)
                let lessons = topics.flatMap(\.lessons)
                let passed = lessons.filter { progress.state.hasPassed($0.id) }.count
                let mastery = progress.state.mastery(of: track)

                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        Label(track.title, systemImage: track.systemImage)
                            .font(.headline)
                        Spacer()
                        Text("\(mastery)%")
                            .font(.headline)
                            .monospacedDigit()
                            .foregroundStyle(mastery == 100 ? .green : .secondary)
                    }

                    ProgressView(value: Double(mastery), total: 100)
                        .tint(mastery == 100 ? .green : .accentColor)

                    Text("\(passed) of \(lessons.count) lessons cleared across \(topics.count) topics")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 16))
                .accessibilityElement(children: .combine)
                .accessibilityLabel("\(track.title): \(mastery) percent, \(passed) of \(lessons.count) lessons cleared")
            }
        }
    }

    // MARK: - Activity

    /// Last three weeks of activity, most recent on the right.
    private var activityStrip: some View {
        let today = progress.today
        let days = Array((today - 20)...today)

        return VStack(alignment: .leading, spacing: 10) {
            Text("Last 3 weeks")
                .font(.caption.weight(.bold))
                .foregroundStyle(.secondary)

            HStack(spacing: 5) {
                ForEach(days, id: \.self) { day in
                    RoundedRectangle(cornerRadius: 4)
                        .fill(progress.state.wasActive(on: day) ? Color.accentColor : Color.secondary.opacity(0.15))
                        .frame(height: 26)
                }
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Activity over the last 21 days: \(days.filter { progress.state.wasActive(on: $0) }.count) active days")
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 16))
    }
}
