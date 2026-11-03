//
//  SettingsView.swift
//  HiLoFlip
//
//  Created by Isaac Luke on 11/3/26.
//

import SwiftUI

struct SettingsView: View {
    @Bindable var game: HiLoFlipCardGame

    var body: some View {
        Form {
            Section("Player Names") {
                ForEach(game.playerNames.indices, id: \.self) { index in
                    TextField("Player \(index + 1)", text: $game.playerNames[index])
                }
            }
        }
        .navigationTitle("Settings")
    }
}

#Preview {
    NavigationStack {
        SettingsView(game: HiLoFlipCardGame(playerNames: ["Player 1", "Player 2"]))
    }
}
