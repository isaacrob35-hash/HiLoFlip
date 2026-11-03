//
//  HomeView.swift
//  HiLoFlip
//
//  Created by Isaac Luke on 11/3/26.
//

import SwiftUI

struct HomeView: View {
    @State private var game = HiLoFlipCardGame(playerNames: ["Player 1", "Player 2"])
    @State private var path: [GameRoute] = []

    var body: some View {
        NavigationStack(path: $path) {
            menu
                .navigationDestination(for: GameRoute.self) { route in
                    destination(for: route)
                }
        }
        .environment(game)
    }

    private var menu: some View {
        VStack(spacing: 18) {
            title
            Button { startNewGame() } label: { menuLabel("New Game") }
            NavigationLink(value: GameRoute.settings) { menuLabel("Settings") }
            NavigationLink(value: GameRoute.instructions) { menuLabel("Instructions") }
        }
        .padding(32)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Theme.felt.ignoresSafeArea())
    }

    private var title: some View {
        VStack(spacing: 12) {
            TokenView(side: .hi, diameter: 110)
            Text("HiLo Flip")
                .font(.system(size: 44, weight: .black, design: .rounded))
                .foregroundStyle(.white)
        }
        .padding(.bottom, 24)
    }

    @ViewBuilder
    private func destination(for route: GameRoute) -> some View {
        switch route {
            case .game: GameView()
            case .settings: SettingsView()
            case .instructions: InstructionsView()
        }
    }

    private func menuLabel(_ text: String) -> some View {
        Text(text)
            .font(.title2.bold())
            .foregroundStyle(Theme.felt)
            .frame(maxWidth: .infinity)
            .padding()
            .background(.white)
            .clipShape(Capsule())
            .shadow(radius: 4)
    }

    private func startNewGame() {
        game.resetGame()
        path.append(.game)
    }
}

#Preview {
    HomeView()
}
