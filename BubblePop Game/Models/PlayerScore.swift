//
//  PlayerScore.swift
//  BubblePop Game
//
//  Created by Josh Tsai on 2025/4/15.
//

import Foundation

struct PlayerScore: Codable, Identifiable {
    var id = UUID()
    let name: String
    var score: Double
}
