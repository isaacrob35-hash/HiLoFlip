//
//  HiLoFlipCardGame.swift
//  HiLoFlip
//
//  Created by Isaac Luke on 9/25/26.
//

import SwiftUI

@MainActor
@Observable
class HiLoFlipCardGame {
    private static let saveURL = URL.documentsDirectory.appending(path: "savedGame.json")

    var leaderboard: LeaderboardService = NetworkLeaderboardService()

    private(set) var topScores: [LeaderboardEntry] = []
    private(set) var leaderboardState: LoadState = .loading
    private(set) var scoreUploadMessage = ""

    private var model: HiLoGame {
        didSet {
            _ = try? JSONEncoder().encode(model).write(to: Self.saveURL)
        }
    }

    init(playerNames: [String]) {
        if let data = try? Data(contentsOf: Self.saveURL),
           let savedGame = try? JSONDecoder().decode(HiLoGame.self, from: data) {
            model = savedGame
        } else {
            model = HiLoGame(playerNames: playerNames)
        }
    }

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
            return "\(winner) went out!\n\(scoreSummary)\n\(scoreUploadMessage)"
        }
        if !model.hasPlayableCard {
            return "\(currentPlayer.name) can't play. Tap the deck."
        }
        if model.mustPlayAgain {
            return "\(currentPlayer.name), play a second card."
        }
        return "\(currentPlayer.name)'s turn"
    }

    var playHint: String? {
        if model.isRoundOver {
            return nil
        }
        guard let top = model.discardPile.last else {
            return "Play any card to start."
        }
        return model.isTokenHi ? "Play higher than \(top.value)." : "Play lower than \(top.value)."
    }

    private var scoreSummary: String {
        var lines: [String] = []
        for player in model.players {
            lines.append("\(player.name): \(player.score) points")
        }
        return lines.joined(separator: "\n")
    }

    func hand(for player: HiLoGame.Player) -> [HiLoGame.Card] {
        player.hand
    }

    func isCurrentPlayer(_ index: Int) -> Bool {
        index == model.currentPlayerIndex
    }

    func play(_ card: HiLoGame.Card) {
        if model.canPlay(card) {
            model.play(card)
            if model.isRoundOver {
                Task { await recordScores() }
            }
        }
    }

    func drawFromDeck() {
        if canDrawFromDeck {
            model.resolveStuckTurn()
        }
    }

    func resetGame() {
        scoreUploadMessage = ""
        model.resetGame()
    }

    func loadLeaderboard() async {
        leaderboardState = .loading
        do {
            topScores = try await leaderboard.topEntries(limit: 10)
            leaderboardState = .loaded
        } catch {
            leaderboardState = .failed("Couldn't load the leaderboard. Check your internet connection and try again.")
        }
    }

    private func recordScores() async {
        scoreUploadMessage = "Posting scores..."
        do {
            for player in model.players {
                let entry = LeaderboardEntry(playerName: player.name, score: player.score,
                                             createdAt: Date().ISO8601Format())
                try await leaderboard.record(entry)
            }
            scoreUploadMessage = "Scores posted to the class leaderboard."
        } catch {
            scoreUploadMessage = "Couldn't post scores. Check your internet connection."
        }
    }
}
