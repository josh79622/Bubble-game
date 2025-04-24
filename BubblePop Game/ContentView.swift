//
//  ContentView.swift
//  BubblePop Game
//
//  Created by Josh Tsai on 2025/4/15.
//

import SwiftUI

struct ContentView: View {
    @State private var isGameStarted = false
    var body: some View {
        if (isGameStarted) {
            
        } else {
            StartView()
        }
    }
}

#Preview {
    ContentView()
}
