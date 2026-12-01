//
//  LeaderboardService.swift
//  HiLoFlip
//
//  Created by Isaac Luke on 11/23/26.
//

import Foundation

protocol LeaderboardService {
    func record(_ entry: LeaderboardEntry) async throws
    func topEntries(limit: Int) async throws -> [LeaderboardEntry]
}
