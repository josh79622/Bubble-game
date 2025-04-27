//
//  BubblePop_GameApp.swift
//  BubblePop Game
//
//  Created by Josh Tsai on 2025/4/15.
//

import SwiftUI

@main
struct BubblePop_GameApp: App {
    @StateObject private var scoreViewModel = ScoreViewModel()
    @StateObject private var router = RouterManager()
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(scoreViewModel)
                .environmentObject(router)
        }
    }
}
