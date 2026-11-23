//
//  SettingsView.swift
//  HiLoFlip
//
//  Created by Isaac Luke on 11/3/26.
//

import SwiftUI

struct SettingsView: View {
    @AppStorage("player1Name") private var player1Name = "Player 1"
    @AppStorage("player2Name") private var player2Name = "Player 2"
    @AppStorage("showsHints") private var showsHints = true

    var body: some View {
        Form {
            Section("Player Names") {
                TextField("Player 1", text: $player1Name)
                TextField("Player 2", text: $player2Name)
            }
            Section("Gameplay") {
                Toggle("Show play hints", isOn: $showsHints)
            }
        }
        .navigationTitle("Settings")
    }
}

#Preview {
    NavigationStack {
        SettingsView()
    }
}
