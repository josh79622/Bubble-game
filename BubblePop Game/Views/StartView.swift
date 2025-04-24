//
//  StartView.swift
//  BubblePop Game
//
//  Created by Josh Tsai on 2025/4/15.
//

import SwiftUI

struct StartView: View {
    @AppStorage("playerName") var playerName: String = ""
    @State private var maxBubbles: Int = 15
    @State private var countdownTime: Int = 60
    @State private var showingSettings = false
    @State private var path = NavigationPath()

    var body: some View {
        NavigationStack(path: $path) {
            VStack(spacing: 20) {
                Text("🎈 Welcome to BubblePop 🎈")
                    .font(.largeTitle)
                    .bold()

                TextField("Enter your name", text: $playerName)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    .padding(.horizontal, 40)

                NavigationLink(
                    destination: GameView(countdown: countdownTime, maxBubbles: maxBubbles, path: $path)
                ) {
                    Label("Play", systemImage: "play.fill")
                        .font(.headline)
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(playerName.isEmpty ? Color.gray : Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(10)
                        .padding(.horizontal, 40)
                }
                .disabled(playerName.isEmpty)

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

                TopScoresView(showNumber: 5)
                Spacer()
            }
            .padding()
            .sheet(isPresented: $showingSettings) {
                VStack(spacing: 20) {
                    Text("Game Settings")
                        .font(.headline)

                    VStack(alignment: .leading) {
                        Text("Max Bubbles: \(maxBubbles)")
                        Slider(value: Binding(
                            get: { Double(maxBubbles) },
                            set: { maxBubbles = Int($0) }
                        ), in: 1...20, step: 1)
                    }
                    
                    VStack(alignment: .leading) {
                        Text("Countdown: \(countdownTime)s")
                        Slider(value: Binding(
                            get: { Double(countdownTime) },
                            set: { countdownTime = Int($0) }
                        ), in: 10...120, step: 1)
                    }

                    Button("Done") {
                        showingSettings = false
                    }
                    .padding(.top)
                }
                .padding()
            }
        }
    }
}

#Preview {
    StartView()
        .environmentObject(ScoreViewModel())
}
