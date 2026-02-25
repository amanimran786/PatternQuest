//
//  AppTabView.swift
//  DSAConqueror
//

import SwiftUI

struct AppTabView: View {
    enum Tab: Hashable { case game }
    @State private var selection: Tab = .game

    var body: some View {
        TabView(selection: $selection) {
            GameView()
                .tabItem { Label("Game", systemImage: "trophy.fill") }
                .tag(Tab.game)
        }
    }
}

#Preview {
    AppTabView()
}
