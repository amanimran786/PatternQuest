//
//  ContentView.swift
//  DSAConqueror
//
//  Created by Aman Imran on 2/25/26.
//

import SwiftUI

struct ContentView: View {
    @State private var showWelcome: Bool = true

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color.blue.opacity(0.2), Color.purple.opacity(0.2)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            VStack(spacing: 16) {
                Text("DSA Conqueror")
                    .font(.largeTitle.bold())
                    .multilineTextAlignment(.center)

                Text("Build your problem-solving skills with interactive levels and algorithm demos.")
                    .font(.body)
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.secondary)
                    .padding(.horizontal)

                Button("Get Started") {
                    withAnimation { showWelcome = false }
                }
                .buttonStyle(.borderedProminent)
                .opacity(showWelcome ? 1 : 0)
            }
            .padding()
            .frame(maxWidth: 560)
        }
    }
}

#Preview {
    ContentView()
}
