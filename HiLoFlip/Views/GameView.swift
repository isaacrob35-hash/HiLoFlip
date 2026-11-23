//
//  GameView.swift
//  HiLoFlip
//
//  Created by Isaac Luke on 9/7/26.
//

import SwiftUI

struct GameView: View {
    let game: HiLoFlipCardGame
    let isNewGame: Bool
    @AppStorage("player1Name") private var player1Name = "Player 1"
    @AppStorage("player2Name") private var player2Name = "Player 2"
    @AppStorage("showsHints") private var showsHints = true
    @Environment(\.dismiss) private var dismiss
    @Namespace private var cardNamespace
    @State private var showingQuitConfirm = false
    @State private var draggedCard: HiLoGame.Card?
    @State private var dragOffset = CGSize.zero
    @State private var discardFrame = CGRect.zero

    private let columns = [GridItem(.adaptive(minimum: 80))]

    var body: some View {
        board
            .background(Color(red: 0, green: 119 / 255, blue: 0).ignoresSafeArea())
            .navigationBarBackButtonHidden(true)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) { quitButton }
            }
            .confirmationDialog("Quit this game?", isPresented: $showingQuitConfirm, titleVisibility: .visible) {
                quitChoices
            }
            .onAppear { startGame() }
    }

    private func startGame() {
        if isNewGame {
            game.resetGame()
        }
        game.playerNames = [player1Name, player2Name]
    }

    private var board: some View {
        VStack(spacing: 8) {
            playerName(at: 0)
            hand(for: 0)
            Spacer(minLength: 0)
            centerRow
            Spacer(minLength: 0)
            hand(for: 1)
            playerName(at: 1)
        }
        .padding(.horizontal)
    }

    private func playerName(at index: Int) -> some View {
        Text(game.players[index].name)
            .font(.headline)
            .foregroundStyle(.white)
            .opacity(game.isCurrentPlayer(index) ? 1 : 0.6)
    }

    private var centerRow: some View {
        VStack(spacing: 8) {
            HStack(spacing: 16) {
                deckView
                discardView
                TokenView(side: game.isTokenHi ? .hi : .lo, diameter: 90)
            }
            messages
        }
    }

    private var messages: some View {
        VStack(spacing: 4) {
            Text(game.statusMessage)
                .font(.subheadline.bold())
            if showsHints, let hint = game.playHint {
                Text(hint)
                    .font(.subheadline)
            }
        }
        .foregroundStyle(.white)
        .multilineTextAlignment(.center)
    }

    private var deckView: some View {
        Color.clear
            .modifier(Cardify(isFaceUp: false))
            .frame(width: 80, height: 124)
            .opacity(game.cardsInDeck > 0 ? 1 : 0.3)
            .shadow(color: game.canDrawFromDeck ? .yellow : .clear, radius: 12)
            .onTapGesture {
                withAnimation {
                    game.drawFromDeck()
                }
            }
    }

    private var discardView: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 12)
                .strokeBorder(.white, style: StrokeStyle(lineWidth: 2, dash: [6]))
            if let topCard = game.topDiscard {
                CardView(card: topCard)
                    .matchedGeometryEffect(id: topCard.id, in: cardNamespace)
            }
        }
        .frame(width: 80, height: 124)
        .background(discardFrameReader)
    }

    private var discardFrameReader: some View {
        GeometryReader { geometry in
            Color.clear
                .onAppear { discardFrame = geometry.frame(in: .global) }
                .onChange(of: geometry.frame(in: .global)) { _, newFrame in
                    discardFrame = newFrame
                }
        }
    }

    private func hand(for index: Int) -> some View {
        LazyVGrid(columns: columns, spacing: 8) {
            ForEach(game.hand(for: game.players[index])) { card in
                handCard(card, playerIndex: index)
            }
        }
        .zIndex(game.isCurrentPlayer(index) ? 1 : 0)
    }

    private func handCard(_ card: HiLoGame.Card, playerIndex: Int) -> some View {
        let isDragging = draggedCard?.id == card.id
        return CardView(card: card)
            .matchedGeometryEffect(id: card.id, in: cardNamespace)
            .scaleEffect(isDragging ? 1.15 : 1)
            .shadow(color: .black.opacity(isDragging ? 0.5 : 0), radius: 12, y: 8)
            .offset(isDragging ? dragOffset : .zero)
            .zIndex(isDragging ? 1 : 0)
            .gesture(dragGesture(for: card, playerIndex: playerIndex))
    }

    private func dragGesture(for card: HiLoGame.Card, playerIndex: Int) -> some Gesture {
        DragGesture(coordinateSpace: .global)
            .onChanged { value in
                if game.isCurrentPlayer(playerIndex) {
                    draggedCard = card
                    dragOffset = value.translation
                }
            }
            .onEnded { value in
                if draggedCard?.id == card.id {
                    drop(card, at: value.location)
                }
            }
    }

    private func drop(_ card: HiLoGame.Card, at location: CGPoint) {
        withAnimation(.spring) {
            if discardFrame.contains(location) {
                game.play(card)
            }
            draggedCard = nil
            dragOffset = .zero
        }
    }

    private var quitButton: some View {
        Button("Quit") {
            showingQuitConfirm = true
        }
        .foregroundStyle(.white)
    }

    @ViewBuilder
    private var quitChoices: some View {
        Button("Quit Game", role: .destructive) { dismiss() }
        Button("Keep Playing", role: .cancel) { }
    }
}

#Preview {
    NavigationStack {
        GameView(game: HiLoFlipCardGame(playerNames: ["Player 1", "Player 2"]), isNewGame: true)
    }
}
