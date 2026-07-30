//
//  CaseStudyLessonView.swift
//  DSAConqueror
//
//  System design case studies as a sequence of decisions. Several options are
//  defensible and get a critique rather than a tick, because that is how the
//  real interview goes — you are judged on the trade-off you name, not on
//  matching a reference answer.
//

import SwiftUI

struct CaseStudyLessonView: View {

    let study: CaseStudy
    let onScore: (Int) -> Void

    @State private var stage = 0
    @State private var picked: Int?
    @State private var soundChoices = 0
    @State private var isFinished = false

    private var decision: DesignDecision? {
        study.decisions.indices.contains(stage) ? study.decisions[stage] : nil
    }
    private var hasAnswered: Bool { picked != nil }
    private var score: Int { soundChoices * 100 / max(1, study.decisions.count) }

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    if isFinished {
                        summary
                    } else {
                        if stage == 0 && !hasAnswered { brief }
                        if let decision { decisionSection(decision) }
                    }
                }
                .padding()
                .frame(maxWidth: 680)
                .frame(maxWidth: .infinity)
            }
            .onChange(of: picked) { _, newValue in
                guard newValue != nil else { return }
                withAnimation(.easeInOut(duration: 0.3)) {
                    proxy.scrollTo(continueID, anchor: .bottom)
                }
            }
        }
    }

    private var continueID: String { "continue" }

    // MARK: - Brief

    private var brief: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(study.scenario)
                .font(.title3.weight(.semibold))
                .fixedSize(horizontal: false, vertical: true)

            requirementList("Functional requirements", items: study.functionalRequirements, icon: "checklist")
            requirementList("Constraints", items: study.constraints, icon: "gauge.with.dots.needle.33percent")
        }
    }

    private func requirementList(_ title: String, items: [String], icon: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Label(title, systemImage: icon)
                .font(.caption.weight(.bold))
                .foregroundStyle(.secondary)

            ForEach(Array(items.enumerated()), id: \.offset) { _, item in
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Circle().fill(Color.accentColor).frame(width: 4, height: 4).padding(.top, 6)
                    Text(item).font(.subheadline).fixedSize(horizontal: false, vertical: true)
                }
            }
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 14))
    }

    // MARK: - Decision

    private func decisionSection(_ decision: DesignDecision) -> some View {
        VStack(alignment: .leading, spacing: 18) {
            ProgressView(value: Double(stage), total: Double(study.decisions.count)) {
                Text("Decision \(stage + 1) of \(study.decisions.count) · \(decision.title)")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
            }

            Text(decision.prompt)
                .font(.title3.weight(.semibold))
                .fixedSize(horizontal: false, vertical: true)

            VStack(spacing: 10) {
                ForEach(decision.options.indices, id: \.self) { option in
                    optionRow(decision: decision, option: option)
                }
            }

            if hasAnswered {
                takeaway(decision)

                Button(action: advance) {
                    Text(stage == study.decisions.count - 1 ? "See the architecture" : "Next decision")
                        .font(.body.weight(.semibold))
                        .frame(maxWidth: .infinity)
                        .frame(height: 48)
                }
                .buttonStyle(.borderedProminent)
                .id(continueID)
                .padding(.bottom, 8)
            }
        }
    }

    private func optionRow(decision: DesignDecision, option: Int) -> some View {
        let choice = decision.options[option]
        let revealed = hasAnswered

        return Button {
            guard !hasAnswered else { return }
            withAnimation(.easeInOut(duration: 0.2)) {
                picked = option
                if choice.isSound { soundChoices += 1 }
            }
        } label: {
            VStack(alignment: .leading, spacing: 8) {
                HStack(alignment: .top, spacing: 12) {
                    Image(systemName: revealed
                          ? (choice.isSound ? "checkmark.circle.fill" : "exclamationmark.triangle.fill")
                          : (picked == option ? "largecircle.fill.circle" : "circle"))
                        .foregroundStyle(revealed ? (choice.isSound ? .green : .orange) : .accentColor)
                        .frame(width: 22)

                    Text(choice.label)
                        .font(.body.weight(.medium))
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }

                // The critique is the lesson, so it is shown for every option
                // once answered — not just the one that was chosen.
                if revealed {
                    Text(choice.critique)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.leading, 34)
                }
            }
            .padding(12)
            .background(background(choice: choice, option: option), in: RoundedRectangle(cornerRadius: 12))
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(border(choice: choice, option: option), lineWidth: picked == option ? 2 : 1)
            )
            .contentShape(RoundedRectangle(cornerRadius: 12))
        }
        .buttonStyle(.plain)
        .allowsHitTesting(!hasAnswered)
        .accessibilityLabel(choice.label)
        .accessibilityValue(revealed ? (choice.isSound ? "Defensible. \(choice.critique)" : "Weak. \(choice.critique)") : "")
    }

    private func takeaway(_ decision: DesignDecision) -> some View {
        Label {
            Text(decision.takeaway).fixedSize(horizontal: false, vertical: true)
        } icon: {
            Image(systemName: "lightbulb")
        }
        .font(.subheadline.weight(.medium))
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.accentColor.opacity(0.10), in: RoundedRectangle(cornerRadius: 14))
        .transition(.opacity)
    }

    // MARK: - Summary

    private var summary: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(systemName: score >= ProgressState.passingScore ? "building.2.fill" : "arrow.clockwise.circle")
                    .font(.system(size: 44))
                    .foregroundStyle(score >= ProgressState.passingScore ? .green : .orange)
                VStack(alignment: .leading, spacing: 2) {
                    Text("\(soundChoices) of \(study.decisions.count) defensible")
                        .font(.title3.weight(.bold))
                    Text("Score \(score)")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .monospacedDigit()
                }
            }

            VStack(alignment: .leading, spacing: 10) {
                Label("One workable architecture", systemImage: "square.stack.3d.up")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(.secondary)

                ForEach(Array(study.referenceArchitecture.enumerated()), id: \.offset) { _, line in
                    Text(line)
                        .font(.subheadline)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            .padding()
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 14))

            Text("There is no single right diagram. Being able to justify each box, and name what it costs you, is the bar.")
                .font(.footnote)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)

            Button {
                restart()
            } label: {
                Text("Run it again")
                    .font(.body.weight(.semibold))
                    .frame(maxWidth: .infinity)
                    .frame(height: 48)
            }
            .buttonStyle(.borderedProminent)
        }
    }

    // MARK: - Flow

    private func advance() {
        withAnimation(.easeInOut(duration: 0.25)) {
            if stage == study.decisions.count - 1 {
                isFinished = true
                onScore(score)
            } else {
                stage += 1
                picked = nil
            }
        }
    }

    private func restart() {
        withAnimation(.easeInOut(duration: 0.25)) {
            stage = 0
            picked = nil
            soundChoices = 0
            isFinished = false
        }
    }

    // MARK: - Styling

    private func background(choice: DesignOption, option: Int) -> Color {
        guard hasAnswered else {
            return picked == option ? Color.accentColor.opacity(0.15) : Color.secondary.opacity(0.08)
        }
        return (choice.isSound ? Color.green : Color.orange).opacity(picked == option ? 0.18 : 0.08)
    }

    private func border(choice: DesignOption, option: Int) -> Color {
        guard hasAnswered else {
            return picked == option ? Color.accentColor : Color.secondary.opacity(0.25)
        }
        return choice.isSound ? .green : .orange
    }
}
