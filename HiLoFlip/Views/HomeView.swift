//
//  HomeView.swift
//  HiLoFlip
//
//  Created by Isaac Luke on 11/3/26.
//

import SwiftUI

enum Route: Hashable {
    case continueGame, newGame, leaderboard, settings, instructions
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
        VStack(spacing: 24) {
            Color.clear
                .modifier(Cardify(isFaceUp: false))
                .frame(width: 120, height: 186)
            NavigationLink("Continue Game", value: Route.continueGame)
            NavigationLink("New Game", value: Route.newGame)
            NavigationLink("Leaderboard", value: Route.leaderboard)
            NavigationLink("Settings", value: Route.settings)
            NavigationLink("Instructions", value: Route.instructions)
        }
        .font(.title2)
        .buttonStyle(.borderedProminent)
    }

    @ViewBuilder
    private func destination(for route: Route) -> some View {
        switch route {
            case .continueGame: GameView(game: game, isNewGame: false)
            case .newGame: GameView(game: game, isNewGame: true)
            case .leaderboard: LeaderboardView(game: game)
            case .settings: SettingsView()
            case .instructions: InstructionsView()
        }
    }
}

#Preview {
    HomeView()
}
