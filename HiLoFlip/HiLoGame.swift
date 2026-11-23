//
//  HiLoGame.swift
//  HiLoFlip
//
//  Created by Isaac Luke on 9/25/26.
//

import Foundation

struct HiLoGame: Codable {
    static let handSize = 7
    static let goingOutBonus = 10

    private(set) var deck: [Card] = []
    private(set) var players: [Player] = []
    private(set) var discardPile: [Card] = []
    private(set) var isTokenHi = true
    private(set) var currentPlayerIndex = 0
    private(set) var mustPlayAgain = false

    init(playerNames: [String]) {
        for name in playerNames {
            players.append(Player(name: name))
        }
        resetGame()
    }

    var nextPlayerIndex: Int {
        (currentPlayerIndex + 1) % players.count
    }

    var winnerName: String? {
        for player in players where player.hand.isEmpty {
            return player.name
        }
        return nil
    }

    var isRoundOver: Bool {
        winnerName != nil
    }

    var hasPlayableCard: Bool {
        for card in players[currentPlayerIndex].hand where canPlay(card) {
            return true
        }
        return false
    }

    var playerNames: [String] {
        get {
            var names: [String] = []
            for player in players {
                names.append(player.name)
            }
            return names
        }
        set {
            for index in newValue.indices where index < players.count {
                players[index].name = newValue[index]
            }
        }
    }

    func canPlay(_ card: Card) -> Bool {
        if isRoundOver || !isInCurrentHand(card) {
            return false
        }
        guard let top = discardPile.last else {
            return true
        }
        return isTokenHi ? card.value > top.value : card.value < top.value
    }

    mutating func play(_ card: Card) {
        guard canPlay(card),
              let index = players[currentPlayerIndex].hand.firstIndex(where: { $0.value == card.value }) else {
            return
        }
        var played = players[currentPlayerIndex].hand.remove(at: index)
        played.isFaceUp = true
        discardPile.append(played)
        if players[currentPlayerIndex].hand.isEmpty {
            scoreRound()
        } else {
            finishTurn(after: played)
        }
    }

    mutating func resolveStuckTurn() {
        if isRoundOver || hasPlayableCard {
            return
        }
        isTokenHi = Bool.random()
        if hasPlayableCard {
            return
        }
        draw(into: currentPlayerIndex)
        updateFaceUp()
        if !hasPlayableCard {
            discardPile = []
        }
    }

    mutating func resetGame() {
        isTokenHi = Bool.random()
        currentPlayerIndex = 0
        mustPlayAgain = false
        discardPile = []
        for index in players.indices {
            players[index] = Player(name: players[index].name)
        }
        dealCards()
    }

    private func isInCurrentHand(_ card: Card) -> Bool {
        players[currentPlayerIndex].hand.contains { $0.value == card.value }
    }

    private mutating func finishTurn(after card: Card) {
        mustPlayAgain = card.isMustPlaySecondCard
        if mustPlayAgain {
            return
        }
        if card.isSkipCard {
            draw(into: nextPlayerIndex)
            currentPlayerIndex = (currentPlayerIndex + 2) % players.count
        } else {
            currentPlayerIndex = nextPlayerIndex
        }
        updateFaceUp()
    }

    private mutating func scoreRound() {
        players[currentPlayerIndex].collectedCards += discardPile
        players[currentPlayerIndex].score = Self.goingOutBonus
        discardPile = []
        for index in players.indices {
            players[index].score += points(for: players[index].collectedCards)
        }
    }

    private func points(for cards: [Card]) -> Int {
        var total = 0
        for card in cards {
            total += card.isTenPointCard ? 10 : 1
        }
        return total
    }

    private mutating func dealCards() {
        deck = []
        for value in 1...100 {
            deck.append(Card(value: value))
        }
        deck.shuffle()
        for index in players.indices {
            for _ in 1...Self.handSize {
                draw(into: index)
            }
        }
        updateFaceUp()
    }

    private mutating func draw(into playerIndex: Int) {
        if let card = deck.popLast() {
            players[playerIndex].hand.append(card)
        }
    }

    private mutating func updateFaceUp() {
        for playerIndex in players.indices {
            for cardIndex in players[playerIndex].hand.indices {
                players[playerIndex].hand[cardIndex].isFaceUp = playerIndex == currentPlayerIndex
            }
        }
    }

    struct Card: Identifiable, Codable {
        let value: Int
        fileprivate(set) var isFaceUp = true

        var id: Int { value }

        var isSpecialCard: Bool {
            isTenPointCard || isSkipCard || isMustPlaySecondCard
        }

        var isTenPointCard: Bool { value % 10 == 0 }
        var isSkipCard: Bool { value % 10 == 1 }
        var isMustPlaySecondCard: Bool { value % 10 == 2 }

        init(value: Int) {
            self.value = value
        }
    }

    struct Player: Codable {
        fileprivate(set) var name: String
        fileprivate(set) var hand: [Card] = []
        fileprivate(set) var collectedCards: [Card] = []
        fileprivate(set) var score = 0

        init(name: String) {
            self.name = name
        }
    }
}
