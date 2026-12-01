//
//  OnlinePhase.swift
//  HiLoFlip
//
//  Created by Isaac Luke on 12/1/26.
//

import Foundation

enum OnlinePhase {
    case setup
    case connecting
    case inGame
    case failed(String)
}
