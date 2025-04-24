//
//  ScoreViewModel.swift
//  BubblePop Game
//
//  Created by Josh Tsai on 2025/4/15.
//

import Foundation

class ScoreViewModel: ObservableObject {
    @Published var scores: [PlayerScore] = []
    private let key = "playerScores"

    init() {
        loadScores()
    }

    func addScore(name: String, score: Double) {
        let newScore = PlayerScore(name: name, score: score)
        if let index = scores.firstIndex(where: { $0.name == name }) {
            if score > scores[index].score {
                scores[index].score = score
            }
        } else {
            scores.append(newScore)
        }
        saveScores()
    }

    func clearScores() {
        scores.removeAll()
        UserDefaults.standard.removeObject(forKey: key)
    }

    private func saveScores() {
        if let encoded = try? JSONEncoder().encode(scores) {
            UserDefaults.standard.set(encoded, forKey: key)
        }
    }

    private func loadScores() {
        if let savedData = UserDefaults.standard.data(forKey: key),
           let decoded = try? JSONDecoder().decode([PlayerScore].self, from: savedData) {
            scores = decoded
        }
    }
}
