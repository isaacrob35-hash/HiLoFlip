//
//  ScoreSubmission.swift
//  HiLoFlip
//
//  Created by Isaac Luke on 12/1/26.
//

import Foundation

struct ScoreSubmission: Encodable {
    let playerName: String
    let score: Int
    let semesterTag: String
}

struct ScoreResponse: Decodable {
    let message: String
}
