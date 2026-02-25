//
//  SlidingWindowDemo.swift
//  DSAConqueror
//
//  Minimal interactive sliding window visualization.
//

import SwiftUI

struct SlidingWindowDemo: View {
    @State private var array: [Int] = [1, 3, -1, -3, 5, 3, 6, 7]
    @State private var left: Int = 0
    @State private var right: Int = 0
    @State private var k: Int = 3
    @State private var autoPlay = false

    var body: some View {
        VStack(spacing: 16) {
            HStack(spacing: 12) {
                Stepper("k = \(k)", value: $k, in: 1...max(1, array.count))
                Toggle("Auto", isOn: $autoPlay)
                    .toggleStyle(.switch)
            }
            .padding(.horizontal)

            ArrayStrip(array: array, left: left, right: right, k: k)
                .frame(height: 120)
                .padding(.horizontal)

            HStack(spacing: 12) {
                Button("Reset") { left = 0; right = 0 }
                Button("Step") { step() }
                    .buttonStyle(.borderedProminent)
            }
        }
        .onChange(of: autoPlay) { _, newValue in
            if newValue { Task { await runAuto() } }
        }
        .padding()
        .navigationTitle("Sliding Window")
    }

    func step() {
        guard array.indices.contains(right) else { return }
        if right - left + 1 < k {
            right = min(right + 1, array.count - 1)
        } else if right - left + 1 == k {
            left = min(left + 1, array.count - 1)
            right = min(right + 1, array.count - 1)
        }
        if right - left + 1 > k { left = min(left + 1, array.count - 1) }
    }

    func runAuto() async {
        while autoPlay && right < array.count - 1 {
            try? await Task.sleep(nanoseconds: 500_000_000)
            await MainActor.run { step() }
        }
        autoPlay = false
    }
}

private struct ArrayStrip: View {
    let array: [Int]
    let left: Int
    let right: Int
    let k: Int

    var body: some View {
        GeometryReader { geo in
            let width = geo.size.width
            let count = max(1, array.count)
            let boxW = max(40.0, min(80.0, width / CGFloat(count)))
            let spacing = max(4.0, (width - CGFloat(count) * boxW) / CGFloat(max(1, count - 1)))

            ZStack(alignment: .topLeading) {
                HStack(spacing: spacing) {
                    ForEach(array.indices, id: \.self) { idx in
                        VStack(spacing: 6) {
                            Text("\(array[idx])")
                                .frame(width: boxW, height: 40)
                                .background(Color.blue.opacity(0.15))
                                .overlay(RoundedRectangle(cornerRadius: 8).stroke(.blue.opacity(0.4)))
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                            if idx == left { Text("L").font(.caption).foregroundStyle(.secondary) }
                            if idx == right { Text("R").font(.caption).foregroundStyle(.secondary) }
                        }
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                if right >= left && right < array.count {
                    let count = right - left + 1
                    let x = CGFloat(left) * (boxW + spacing)
                    let w = CGFloat(count) * boxW + CGFloat(max(0, count - 1)) * spacing
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(style: StrokeStyle(lineWidth: 3, dash: [8]))
                        .foregroundStyle(count == k ? .green : .orange)
                        .frame(width: w, height: 60)
                        .offset(x: x, y: -8)
                        .animation(.easeInOut(duration: 0.25), value: left)
                        .animation(.easeInOut(duration: 0.25), value: right)
                        .animation(.easeInOut(duration: 0.25), value: k)
                }
            }
        }
    }
}

#Preview {
    SlidingWindowDemo()
}
