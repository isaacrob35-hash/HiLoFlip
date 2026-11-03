//
//  HomeView.swift
//  HiLoFlip
//
//  Created by Isaac Luke on 11/3/26.
//

import SwiftUI

enum Route: Hashable {
    case game, settings, instructions
}

struct HomeView: View {
    @State private var game = HiLoFlipCardGame(playerNames: ["Player 1", "Player 2"])

    var body: some View {
        NavigationStack {
            menu
                .navigationTitle("HiLo Flip")
                .navigationDestination(for: Route.self) { route in
                    destination(for: route)
                }
        }
    }

    private var menu: some View {
        VStack(spacing: 30) {
            Color.clear
                .modifier(Cardify(isFaceUp: false))
                .frame(width: 120, height: 186)
            NavigationLink("New Game", value: Route.game)
            NavigationLink("Settings", value: Route.settings)
            NavigationLink("Instructions", value: Route.instructions)
        }
        .font(.title2)
        .buttonStyle(.borderedProminent)
    }

    @ViewBuilder
    private func destination(for route: Route) -> some View {
        switch route {
            case .game: GameView(game: game)
            case .settings: SettingsView(game: game)
            case .instructions: InstructionsView()
        }
    }
}

#Preview {
    HomeView()
}
