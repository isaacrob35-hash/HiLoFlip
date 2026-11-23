//
//  LocalLeaderboardService.swift
//  HiLoFlip
//
//  Created by Isaac Luke on 11/23/26.
//

import Foundation

struct LocalLeaderboardService: LeaderboardService {
    private let fileURL = URL.documentsDirectory.appending(path: "leaderboard.json")

    func record(_ entry: LeaderboardEntry) {
        var entries = allEntries()
        entries.append(entry)
        _ = try? JSONEncoder().encode(entries).write(to: fileURL)
    }

    func topEntries(limit: Int) -> [LeaderboardEntry] {
        let sorted = allEntries().sorted(by: { $0.score > $1.score })
        return Array(sorted.prefix(limit))
    }

    private func allEntries() -> [LeaderboardEntry] {
        guard let data = try? Data(contentsOf: fileURL),
              let entries = try? JSONDecoder().decode([LeaderboardEntry].self, from: data) else {
            return []
        }
        return entries
    }
}
