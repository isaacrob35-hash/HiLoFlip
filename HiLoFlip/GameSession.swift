//
//  GameSession.swift
//  HiLoFlip
//
//  Created by Isaac Luke on 12/1/26.
//

import Foundation

struct GameSession: Codable {
    let id: String
    let status: String
    let version: Int
    let hostPlayer: Int
    let maxPlayers: Int
    let players: [SessionPlayer]
    let currentPlayer: Int?
    let chip: String?
    let topCard: Int?
    let drawCount: Int
    let lastMove: LastMove?
    let winner: Int?
    let winnerTie: Bool
    let you: YourSeat?
}

struct SessionPlayer: Codable {
    let playerNumber: Int
    let playerName: String
    let isBot: Bool
    let handCount: Int
    let score: Int
}

struct LastMove: Codable {
    let summary: String
}

struct YourSeat: Codable {
    let playerNumber: Int
    let hand: [Int]
    let legalMoves: [Move]
}

struct Move: Codable {
    let type: String
    let card: Int?
}

struct NewSession: Encodable {
    let semesterTag: String
    let playerName: String
    let maxPlayers: Int
    let bots: Int?
}

struct JoinRequest: Encodable {
    let playerName: String
}

struct Joined: Decodable {
    let playerToken: String
    let session: GameSession
}

struct MoveRequest: Encodable {
    let type: String
    let card: Int?
    let expectedVersion: Int
}
