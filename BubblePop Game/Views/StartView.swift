//
//  StartView.swift
//  BubblePop Game
//
//  Created by Josh Tsai on 2025/4/15.
//

import SwiftUI

struct StartView: View {
    @AppStorage("playerName") var playerName: String = "" // using appstorage to remember player name
    @State private var maxBubbles: Int = 15
    @State private var countdownTime: Int = 60
    @State private var showingSettings = false
    @EnvironmentObject var router: RouterManager

    var body: some View {
        NavigationStack(path: $router.path) {
            VStack(spacing: 20) {
                Text("Welcome to")
                    .font(.largeTitle)
                    .bold()
                
                Text("🎈BubblePop🎈")
                    .font(.largeTitle)
                    .bold()

                TextField("Enter your name", text: $playerName)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    .padding(.horizontal, 40)

                Button {
                    router.navigate(to: .game(countdown: countdownTime, maxBubbles: maxBubbles))
                } label: {
                    Label("Play", systemImage: "play.fill")
                        .font(.headline)
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(playerName.isEmpty ? Color.gray : Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(10)
                        .padding(.horizontal, 40)
                }
                .disabled(playerName.isEmpty) // when the name is empty, players cannot click or tap the button

                Button(action: {
                    showingSettings.toggle()
                }) {
                    Label("Settings", systemImage: "gear")
                        .font(.headline)
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(Color.green)
                        .foregroundColor(.white)
                        .cornerRadius(10)
                        .padding(.horizontal, 40)
                }
                .padding(.top, 10)

                TopScoresView(showNumber: 5) // Showing the top 5 players
                Spacer()
            }
            .padding()
            .sheet(isPresented: $showingSettings) { // the settings section
                VStack(spacing: 20) {
                    Text("Game Settings")
                        .font(.headline)

                    VStack(alignment: .leading) { // setting for max bubbles
                        Text("Max Bubbles: \(maxBubbles)")
                        Slider(value: Binding(
                            get: { Double(maxBubbles) },
                            set: { maxBubbles = Int($0) }
                        ), in: 1...20, step: 1)
                    }
                    
                    VStack(alignment: .leading) { // setting for countdown time
                        Text("Countdown: \(countdownTime)s")
                        Slider(value: Binding(
                            get: { Double(countdownTime) },
                            set: { countdownTime = Int($0) }
                        ), in: 10...120, step: 1)
                    }

                    Button("Done") { // closing the settings section
                        showingSettings = false
                    }
                    .padding(.top)
                }
                .padding()
            }
            .navigationDestination(for: AppRoute.self) { route in // router
                switch route {
                case .game(let countdown, let maxBubbles):
                    GameView(countdown: countdown, maxBubbles: maxBubbles)
                case .result(let finalScore):
                    ResultView(finalScore: finalScore)
                }
            }
        }
    }
}

#Preview {
    StartView()
        .environmentObject(ScoreViewModel())
        .environmentObject(RouterManager())
}
