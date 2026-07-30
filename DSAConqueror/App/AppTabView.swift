//
//  AppTabView.swift
//  DSAConqueror
//

import SwiftUI

struct AppTabView: View {

    @Environment(ProgressStore.self) private var progress

    var body: some View {
        TabView {
            // Four tracks plus review and progress is more than a tab bar can
            // hold comfortably, so the tracks share one browsable tab.
            Tab("Learn", systemImage: "book.fill") {
                LearnView()
            }

            Tab("Review", systemImage: "arrow.triangle.2.circlepath") {
                ReviewView()
            }
            .badge(progress.dueToday.count)

            Tab("Progress", systemImage: "chart.bar.fill") {
                DashboardView()
            }
        }
    }
}
