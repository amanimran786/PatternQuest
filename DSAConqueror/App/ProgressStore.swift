//
//  ProgressStore.swift
//  DSAConqueror
//
//  Observable wrapper that persists ProgressState. All the rules live in
//  ProgressState; this type only handles storage, the clock, and change
//  tracking.
//

import Foundation
import Observation

/// Days since the reference date, computed through Calendar so daylight saving
/// cannot shift a day boundary.
enum AppClock {

    static func day(_ now: Date = Date(), calendar: Calendar = .current) -> Int {
        let reference = Date(timeIntervalSince1970: 0)
        let components = calendar.dateComponents(
            [.day],
            from: calendar.startOfDay(for: reference),
            to: calendar.startOfDay(for: now)
        )
        return components.day ?? 0
    }
}

@Observable
final class ProgressStore {

    private static let storageKey = "patternquest.progress.v2"

    private(set) var state: ProgressState

    @ObservationIgnored private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults

        if let data = defaults.data(forKey: Self.storageKey),
           let decoded = try? JSONDecoder().decode(ProgressState.self, from: data) {
            state = decoded
        } else {
            state = ProgressState()
        }
    }

    var today: Int { AppClock.day() }

    func record(score: Int, for lessonID: String) {
        state.record(score: score, for: lessonID, day: today)
        persist()
    }

    func resetAll() {
        state.reset()
        persist()
    }

    // MARK: Convenience reads used by the views

    var dueToday: [Lesson] {
        state.dueLessonIDs(on: today).compactMap { Curriculum.lesson(id: $0) }
    }

    var streak: Int { state.currentStreak(today: today) }

    private func persist() {
        guard let data = try? JSONEncoder().encode(state) else { return }
        defaults.set(data, forKey: Self.storageKey)
    }
}
