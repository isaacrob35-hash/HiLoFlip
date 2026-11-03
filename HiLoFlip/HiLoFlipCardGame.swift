//
//  HiLoFlipCardGame.swift
//  HiLoFlip
//
//  Created by Isaac Luke on 9/25/26.
//

import SwiftUI

@Observable
class HiLoFlipCardGame {
    private var model: HiLoGame

    init(playerNames: [String]) {
        model = HiLoGame(playerNames: playerNames)
    }

    // MARK: - Read-only game state

    var players: [HiLoGame.Player] {
        model.players
    }

    var currentPlayer: HiLoGame.Player {
        model.players[model.currentPlayerIndex]
    }

    var isTokenHi: Bool {
        model.isTokenHi
    }

    var topDiscard: HiLoGame.Card? {
        model.discardPile.last
    }

    var cardsInDeck: Int {
        model.deck.count
    }

    var canDrawFromDeck: Bool {
        !model.isRoundOver && !model.hasPlayableCard
    }

    var playerNames: [String] {
        get { model.playerNames }
        set { model.playerNames = newValue }
    }

    var statusMessage: String {
        if let winner = model.winnerName {
            return "\(winner) played every card and wins the round!"
        }
        if !model.hasPlayableCard {
            return "\(currentPlayer.name) can't play. Tap the deck."
        }
        if model.mustPlayAgain {
            return "\(currentPlayer.name), play a second card."
        }
        return "\(currentPlayer.name)'s turn: \(playHint)"
    }

    private var playHint: String {
        if model.discardPile.isEmpty {
            return "play any card to start"
        }
        return model.isTokenHi ? "play higher" : "play lower"
    }

    func hand(for player: HiLoGame.Player) -> [HiLoGame.Card] {
        player.hand
    }

    func isCurrentPlayer(_ index: Int) -> Bool {
        index == model.currentPlayerIndex
    }

    // MARK: - Intents

    func play(_ card: HiLoGame.Card) {
        if model.canPlay(card) {
            model.play(card)
        }
    }

    func drawFromDeck() {
        if canDrawFromDeck {
            model.resolveStuckTurn()
        }
    }

    func resetGame() {
        model.resetGame()
    }
}
