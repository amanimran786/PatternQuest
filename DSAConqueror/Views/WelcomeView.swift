//
//  WelcomeView.swift
//  DSAConqueror
//
//  Onboarding. Shown once.
//

import SwiftUI

struct WelcomeView: View {

    let onStart: () -> Void

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color.blue.opacity(0.20), Color.purple.opacity(0.20)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            ScrollView {
                VStack(spacing: 20) {
                    Image(systemName: "square.stack.3d.up.fill")
                        .font(.system(size: 56))
                        .foregroundStyle(.tint)

                    Text("PatternQuest")
                        .font(.largeTitle.bold())

                    Text("Interview prep for data structures, algorithms, and system design — built around stepping through the idea rather than memorising the answer.")
                        .font(.body)
                        .multilineTextAlignment(.center)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)

                    VStack(alignment: .leading, spacing: 14) {
                        pitch(
                            icon: "chevron.left.forwardslash.chevron.right",
                            title: "\(Curriculum.topics(in: .dsa).count) DSA topics",
                            detail: "Every major pattern, with visual walkthroughs you can step and replay."
                        )
                        pitch(
                            icon: "square.stack.3d.down.right",
                            title: "\(Curriculum.topics(in: .systemDesign).count) system design topics",
                            detail: "Capacity estimation and case studies where you make the calls and get the critique."
                        )
                        pitch(
                            icon: "arrow.triangle.2.circlepath",
                            title: "Spaced review",
                            detail: "Cleared lessons come back on a widening schedule so they survive to interview day."
                        )
                    }
                    .padding()
                    .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 18))

                    Button(action: onStart) {
                        Text("Start learning")
                            .font(.body.weight(.semibold))
                            .frame(maxWidth: .infinity)
                            .frame(height: 50)
                    }
                    .buttonStyle(.borderedProminent)
                }
                .padding()
                .frame(maxWidth: 480)
                .frame(maxWidth: .infinity)
            }
        }
    }

    private func pitch(icon: String, title: String, detail: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: icon)
                .font(.body.weight(.semibold))
                .foregroundStyle(.tint)
                .frame(width: 26)

            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.subheadline.weight(.semibold))
                Text(detail)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    WelcomeView(onStart: {})
}
