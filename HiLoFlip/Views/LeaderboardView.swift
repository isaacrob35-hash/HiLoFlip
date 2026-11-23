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
        Group {
            if game.topScores.isEmpty {
                emptyState
            } else {
                scoreList
            }
        }
        .navigationTitle("Leaderboard")
    }

    private var emptyState: some View {
        ContentUnavailableView("No Scores Yet", systemImage: "trophy",
                               description: Text("Finish a round to get on the leaderboard."))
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
