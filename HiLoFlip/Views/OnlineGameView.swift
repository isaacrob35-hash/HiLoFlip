//
//  OnlineGameView.swift
//  HiLoFlip
//
//  Created by Isaac Luke on 12/1/26.
//

import SwiftUI

struct OnlineGameView: View {
    @State private var online = OnlineGameViewModel()
    @State private var joinCode = ""
    @AppStorage("player1Name") private var playerName = "Player 1"

    private let columns = [GridItem(.adaptive(minimum: 80))]

    var body: some View {
        content
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color(red: 0, green: 119 / 255, blue: 0).ignoresSafeArea())
            .navigationTitle("Play Online")
            .navigationBarTitleDisplayMode(.inline)
            .onDisappear { online.leaveGame() }
    }

    @ViewBuilder
    private var content: some View {
        switch online.phase {
            case .setup: setupForm
            case .connecting: waitingView("Connecting...")
            case .inGame: gameScreen
            case .failed(let message): errorView(message)
        }
    }

    private var setupForm: some View {
        VStack(spacing: 16) {
            TextField("Your name", text: $playerName)
                .textFieldStyle(.roundedBorder)
            Button("Play the Bot") { create(againstBot: true) }
                .disabled(playerName.isEmpty)
            Button("Create Online Game") { create(againstBot: false) }
                .disabled(playerName.isEmpty)
            joinRow
        }
        .buttonStyle(.borderedProminent)
        .padding(32)
    }

    private var joinRow: some View {
        HStack {
            TextField("Join code", text: $joinCode)
                .textFieldStyle(.roundedBorder)
                .textInputAutocapitalization(.characters)
            Button("Join") {
                Task { await online.joinGame(code: joinCode, playerName: playerName) }
            }
            .disabled(joinCode.count != 4 || playerName.isEmpty)
        }
    }

    private func waitingView(_ message: String) -> some View {
        ProgressView(message)
            .tint(.white)
            .foregroundStyle(.white)
    }

    private func errorView(_ message: String) -> some View {
        VStack(spacing: 16) {
            Text(message)
                .font(.headline)
                .multilineTextAlignment(.center)
            Button("Try Again") { online.leaveGame() }
                .buttonStyle(.borderedProminent)
        }
        .foregroundStyle(.white)
        .padding(32)
    }

    @ViewBuilder
    private var gameScreen: some View {
        if online.isWaitingForPlayers {
            lobby
        } else {
            board
        }
    }

    private var lobby: some View {
        VStack(spacing: 20) {
            Text("Join Code: \(online.joinCode)")
                .font(.largeTitle.bold())
            Text(online.playerList)
                .font(.headline)
            waitingView(online.statusMessage)
            startButton
            noticeText
        }
        .foregroundStyle(.white)
        .padding()
    }

    @ViewBuilder
    private var startButton: some View {
        if online.canStart {
            Button("Start Game") {
                Task { await online.startGame() }
            }
            .buttonStyle(.borderedProminent)
        }
    }

    @ViewBuilder
    private var noticeText: some View {
        if let notice = online.notice {
            Text(notice)
                .font(.subheadline.bold())
                .foregroundStyle(.yellow)
        }
    }

    private var board: some View {
        VStack(spacing: 12) {
            opponentRow
            Spacer(minLength: 0)
            centerRow
            turnStatus
            Spacer(minLength: 0)
            myHand
            actionButtons
        }
        .padding()
    }

    private var opponentRow: some View {
        ForEach(online.opponents, id: \.playerNumber) { player in
            Text("\(player.playerName)\(player.isBot ? " (bot)" : ""): \(player.handCount) cards")
                .font(.headline)
                .foregroundStyle(.white)
        }
    }

    private var centerRow: some View {
        HStack(spacing: 16) {
            deck
            discardPile
            TokenView(side: online.isChipHi ? .hi : .lo, diameter: 90)
        }
    }

    private var deck: some View {
        Color.clear
            .modifier(Cardify(isFaceUp: false))
            .frame(width: 80, height: 124)
            .overlay(alignment: .bottom) {
                Text("\(online.drawCount)")
                    .font(.caption.bold())
                    .foregroundStyle(.white)
                    .padding(.bottom, 4)
            }
    }

    @ViewBuilder
    private var discardPile: some View {
        if let topCard = online.topCard {
            CardView(card: HiLoGame.Card(value: topCard))
        } else {
            RoundedRectangle(cornerRadius: 12)
                .strokeBorder(.white, style: StrokeStyle(lineWidth: 2, dash: [6]))
                .frame(width: 80, height: 124)
        }
    }

    private var turnStatus: some View {
        VStack(spacing: 6) {
            Text(online.lastMoveSummary ?? "")
                .font(.subheadline)
            turnMessage
            Text(online.scoreLine)
                .font(.caption.bold())
            noticeText
        }
        .foregroundStyle(.white)
        .multilineTextAlignment(.center)
    }

    private var turnMessage: some View {
        HStack(spacing: 8) {
            if online.isWaitingForOpponent {
                ProgressView()
                    .tint(.white)
            }
            Text(online.statusMessage)
                .font(.headline)
        }
    }

    private var myHand: some View {
        ScrollView {
            LazyVGrid(columns: columns, spacing: 8) {
                ForEach(online.myHand, id: \.self) { value in
                    handCard(value)
                }
            }
        }
        .frame(maxHeight: 270)
    }

    private func handCard(_ value: Int) -> some View {
        let move = online.move(for: value)
        return CardView(card: HiLoGame.Card(value: value))
            .opacity(move == nil ? 0.5 : 1)
            .onTapGesture {
                if let move {
                    Task { await online.play(move) }
                }
            }
    }

    @ViewBuilder
    private var actionButtons: some View {
        if let flipMove = online.flipMove {
            Button("Flip the Chip") {
                Task { await online.play(flipMove) }
            }
            .buttonStyle(.borderedProminent)
        }
        if online.isGameOver {
            Button("Back to Menu") { online.leaveGame() }
                .buttonStyle(.borderedProminent)
        }
    }

    private func create(againstBot: Bool) {
        Task { await online.createGame(playerName: playerName, againstBot: againstBot) }
    }
}

#Preview {
    NavigationStack {
        OnlineGameView()
    }
}
