//
//  LeaderboardView.swift
//  HiLoFlip
//
//  Created by Isaac Luke on 11/23/26.
//

import SwiftUI

struct LeaderboardView: View {
    let game: HiLoFlipCardGame

    var body: some View {
        content
            .navigationTitle("Leaderboard")
            .toolbar {
                Button("Refresh", systemImage: "arrow.clockwise") {
                    Task { await game.loadLeaderboard() }
                }
            }
            .task { await game.loadLeaderboard() }
    }

    @ViewBuilder
    private var content: some View {
        switch game.leaderboardState {
            case .loading: ProgressView("Loading scores...")
            case .loaded: loadedContent
            case .failed(let message): errorView(message)
        }
    }

    @ViewBuilder
    private var loadedContent: some View {
        if game.topScores.isEmpty {
            emptyState
        } else {
            scoreList
        }
    }

    private var emptyState: some View {
        ContentUnavailableView("No Scores Yet", systemImage: "trophy",
                               description: Text("Finish a round to get on the leaderboard."))
    }

    private func errorView(_ message: String) -> some View {
        ContentUnavailableView {
            Label("Can't Load Scores", systemImage: "wifi.slash")
        } description: {
            Text(message)
        } actions: {
            Button("Retry") {
                Task { await game.loadLeaderboard() }
            }
            .buttonStyle(.borderedProminent)
        }
    }

    private var scoreList: some View {
        List(Array(game.topScores.enumerated()), id: \.offset) { index, entry in
            row(rank: index + 1, entry: entry)
        }
    }

    private func row(rank: Int, entry: LeaderboardEntry) -> some View {
        HStack {
            Text("\(rank).")
                .bold()
            nameAndDate(for: entry)
            Spacer()
            Text("\(entry.score)")
                .bold()
        }
    }

    private func nameAndDate(for entry: LeaderboardEntry) -> some View {
        VStack(alignment: .leading) {
            Text(entry.playerName)
            Text(entry.createdAt.prefix(10))
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }
}

#Preview {
    NavigationStack {
        LeaderboardView(game: HiLoFlipCardGame(playerNames: ["Player 1", "Player 2"]))
    }
}
