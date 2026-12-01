//
//  OnlineGameViewModel.swift
//  HiLoFlip
//
//  Created by Isaac Luke on 12/1/26.
//

import SwiftUI

@MainActor
@Observable
class OnlineGameViewModel {
    private(set) var phase: OnlinePhase = .setup
    private(set) var session: GameSession?
    private(set) var notice: String?

    @ObservationIgnored @AppStorage("playerToken") private var playerToken = ""

    private let api = GameAPI()
    private var pollingTask: Task<Void, Never>?

    var joinCode: String {
        session?.id ?? ""
    }

    var myHand: [Int] {
        session?.you?.hand ?? []
    }

    var topCard: Int? {
        session?.topCard
    }

    var drawCount: Int {
        session?.drawCount ?? 0
    }

    var isChipHi: Bool {
        session?.chip == "hi"
    }

    var lastMoveSummary: String? {
        session?.lastMove?.summary
    }

    var isWaitingForPlayers: Bool {
        session?.status == "waiting"
    }

    var isGameOver: Bool {
        session?.status == "finished"
    }

    var isMyTurn: Bool {
        session?.status == "active" && session?.currentPlayer == session?.you?.playerNumber
    }

    var isWaitingForOpponent: Bool {
        session?.status == "active" && !isMyTurn
    }

    var canStart: Bool {
        isWaitingForPlayers && isHost && isFull
    }

    var opponents: [SessionPlayer] {
        session?.players.filter { $0.playerNumber != session?.you?.playerNumber } ?? []
    }

    var playerList: String {
        session?.players.map { $0.playerName }.joined(separator: " vs ") ?? ""
    }

    var scoreLine: String {
        session?.players.map { "\($0.playerName): \($0.score)" }.joined(separator: "   ") ?? ""
    }

    var flipMove: Move? {
        legalMoves.first { $0.type == "flip" }
    }

    var statusMessage: String {
        if isWaitingForPlayers {
            return lobbyMessage
        }
        if isGameOver {
            return winnerMessage
        }
        return isMyTurn ? turnHint : "Waiting for \(currentPlayerName)..."
    }

    private var isHost: Bool {
        session?.hostPlayer == session?.you?.playerNumber
    }

    private var isFull: Bool {
        session?.players.count == session?.maxPlayers
    }

    private var legalMoves: [Move] {
        isMyTurn ? (session?.you?.legalMoves ?? []) : []
    }

    private var lobbyMessage: String {
        if !isFull {
            return "Waiting for an opponent to join..."
        }
        return isHost ? "Everyone's here. Start the game!" : "Waiting for the host to start..."
    }

    private var turnHint: String {
        if flipMove != nil {
            return "No card fits. Flip the chip!"
        }
        if legalMoves.contains(where: { $0.type == "reset" }) {
            return "Pick any card to start a new pile."
        }
        return "Your turn! Tap a card to play it."
    }

    private var winnerMessage: String {
        if session?.winnerTie == true {
            return "Game over: it's a tie!"
        }
        let winner = session?.players.first { $0.playerNumber == session?.winner }
        return "Game over! \(winner?.playerName ?? "Someone") wins."
    }

    private var currentPlayerName: String {
        let current = session?.players.first { $0.playerNumber == session?.currentPlayer }
        return current?.playerName ?? "your opponent"
    }

    func move(for card: Int) -> Move? {
        legalMoves.first { $0.card == card }
    }

    func createGame(playerName: String, againstBot: Bool) async {
        phase = .connecting
        do {
            let request = NewSession(semesterTag: GameAPI.semesterTag, playerName: playerName,
                                     maxPlayers: 2, bots: againstBot ? 1 : nil)
            let joined: Joined = try await api.post("sessions", body: request)
            enter(joined)
            if againstBot {
                await startGame()
            }
        } catch {
            phase = .failed("Couldn't create a game. Check your internet connection and try again.")
        }
    }

    func joinGame(code: String, playerName: String) async {
        phase = .connecting
        let cleanCode = code.trimmingCharacters(in: .whitespaces).uppercased()
        do {
            let joined: Joined = try await api.post("sessions/\(cleanCode)/players",
                                                    body: JoinRequest(playerName: playerName))
            enter(joined)
        } catch {
            phase = .failed("Couldn't join that game. Check the four-letter code and try again.")
        }
    }

    func startGame() async {
        do {
            session = try await api.post("sessions/\(joinCode)/start", body: [String: String](),
                                         playerToken: playerToken)
            notice = nil
        } catch {
            notice = "Couldn't start the game. Tap Start to try again."
        }
    }

    func play(_ move: Move) async {
        guard let session else { return }
        let request = MoveRequest(type: move.type, card: move.card, expectedVersion: session.version)
        do {
            self.session = try await api.post("sessions/\(session.id)/moves", body: request,
                                              playerToken: playerToken)
            notice = nil
        } catch {
            notice = "That move didn't go through. Try again."
            await refresh()
        }
    }

    func leaveGame() {
        pollingTask?.cancel()
        pollingTask = nil
        session = nil
        notice = nil
        phase = .setup
    }

    private func enter(_ joined: Joined) {
        playerToken = joined.playerToken
        session = joined.session
        phase = .inGame
        startPolling()
    }

    private func startPolling() {
        pollingTask?.cancel()
        pollingTask = Task {
            while !Task.isCancelled && !isGameOver {
                try? await Task.sleep(for: .seconds(2))
                if !isMyTurn && !Task.isCancelled {
                    await refresh()
                }
            }
        }
    }

    private func refresh() async {
        guard session != nil else { return }
        do {
            session = try await api.get("sessions/\(joinCode)", playerToken: playerToken)
            notice = nil
        } catch {
            notice = "Lost connection to the game. Trying again..."
        }
    }
}
