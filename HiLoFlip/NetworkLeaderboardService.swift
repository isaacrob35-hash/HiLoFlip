//
//  NetworkLeaderboardService.swift
//  HiLoFlip
//
//  Created by Isaac Luke on 12/1/26.
//

import Foundation

struct NetworkLeaderboardService: LeaderboardService {
    private let api = GameAPI()

    func record(_ entry: LeaderboardEntry) async throws {
        let submission = ScoreSubmission(playerName: entry.playerName, score: entry.score,
                                         semesterTag: GameAPI.semesterTag)
        let _: ScoreResponse = try await api.post("scores", body: submission)
    }

    func topEntries(limit: Int) async throws -> [LeaderboardEntry] {
        let query = [URLQueryItem(name: "semesterTag", value: GameAPI.semesterTag)]
        let entries: [LeaderboardEntry] = try await api.get("scores", query: query)
        return Array(entries.prefix(limit))
    }
}
