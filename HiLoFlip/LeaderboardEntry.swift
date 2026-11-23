//
//  LeaderboardEntry.swift
//  HiLoFlip
//
//  Created by Isaac Luke on 11/23/26.
//

import Foundation

struct LeaderboardEntry: Codable {
    let playerName: String
    let score: Int
    let createdAt: String
}
