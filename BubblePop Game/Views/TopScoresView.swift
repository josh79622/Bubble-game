//
//  TopScores.swift
//  BubblePop Game
//
//  Created by Josh Tsai on 2025/4/15.
//

import SwiftUI

struct TopScoresView: View {
    var showNumber: Int = 5
    @EnvironmentObject var scoreViewModel: ScoreViewModel

    
    var body: some View {
        let number:Int = scoreViewModel.scores.count > showNumber ? showNumber : scoreViewModel.scores.count
        
        if number > -1 {
            VStack(alignment: .leading, spacing: 8) {
                Text("🏆 Top \(number) Players")
                    .font(.headline)
                    .padding(.top)

                ForEach(scoreViewModel.scores.sorted(by: { $0.score > $1.score }).prefix(number)) { player in
                    HStack {
                        Text(player.name)
                            .bold()
                        Spacer()
                        Text("\(player.score)")
                            .monospacedDigit()
                    }
                }
            }
            .padding(.horizontal, 40)
        }
    }
}

#Preview {
    TopScoresView(showNumber: 3)
        .environmentObject(ScoreViewModel())
}
