//
//  InstructionsView.swift
//  HiLoFlip
//
//  Created by Isaac Luke on 11/3/26.
//

import SwiftUI

struct InstructionsView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                basics
                specialCards
            }
            .padding()
        }
        .navigationTitle("How to Play")
    }

    private var basics: some View {
        VStack(alignment: .leading, spacing: 18) {
            rule("Goal", "Be the first player to play every card in your hand.")
            rule("Hi or Lo", "If the chip shows HI, play a card higher than the top of the discard pile. If it shows LO, play a lower card.")
            rule("Your Turn", "Only your hand is face up. Drag a card onto the discard pile to play it. A card that doesn't fit snaps back.")
            rule("Stuck?", "If no card fits, tap the glowing deck. The chip flips, and if you still can't play you draw a card. If nothing fits after that, the pile is cleared and you can play any card.")
            rule("Going Out", "Play your last card to end the round. You win every card in the discard pile plus a 10-point bonus.")
        }
    }

    private var specialCards: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text("Special Cards")
                .font(.title2.bold())
            rule("Ends in 0 (star)", "Worth 10 points at the end of the round. Every other card you collect is worth 1.")
            rule("Ends in 1 (skip)", "The next player draws a card and loses their turn.")
            rule("Ends in 2 (two cards)", "You must play a second card right away.")
        }
    }

    private func rule(_ heading: String, _ text: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(heading)
                .font(.title3.bold())
            Text(text)
                .font(.body)
                .foregroundStyle(.secondary)
        }
    }
}

#Preview {
    NavigationStack {
        InstructionsView()
    }
}
