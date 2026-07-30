//
//  RootView.swift
//  DSAConqueror
//
//  Owns the progress store and decides between onboarding and the tab shell.
//

import SwiftUI

struct RootView: View {

    @AppStorage("patternquest.hasOnboarded") private var hasOnboarded = false
    @State private var progress = ProgressStore()

    var body: some View {
        Group {
            if hasOnboarded {
                AppTabView()
            } else {
                WelcomeView {
                    withAnimation(.easeInOut(duration: 0.3)) { hasOnboarded = true }
                }
            }
        }
        .environment(progress)
    }
}

#Preview {
    RootView()
}
