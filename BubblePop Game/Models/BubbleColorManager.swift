//
//  BubbleColorManager.swift
//  BubblePop Game
//
//  Created by Josh Tsai on 2025/4/26.
//

import SwiftUI

struct BubbleColorManager {
    struct BubbleColorOption {
        let color: Color
        let points: Int
        let probability: Double
    }

    // all kinds of bubble options
    static let options: [BubbleColorOption] = [
        BubbleColorOption(color: .red, points: 1, probability: 0.4),
        BubbleColorOption(color: Color(red: 1.0, green: 0.6, blue: 0.8), points: 2, probability: 0.3),
        BubbleColorOption(color: .green, points: 5, probability: 0.15),
        BubbleColorOption(color: .blue, points: 8, probability: 0.1),
        BubbleColorOption(color: .black, points: 10, probability: 0.05)
    ]

    static func randomColorAndPoints() -> (Color, Int) {
        let roll = Double.random(in: 0..<1)
        var cumulative = 0.0

        for option in options {
            cumulative += option.probability
            if roll < cumulative {
                return (option.color, option.points)
            }
        }

        return (.red, 1)
    }
}
