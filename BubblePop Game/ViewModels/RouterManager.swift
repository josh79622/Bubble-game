//
//  RouterManager.swift
//  BubblePop Game
//
//  Created by Josh Tsai on 2025/4/25.
//

import SwiftUI

class RouterManager: ObservableObject {
    @Published var path = NavigationPath()

    func navigate(to route: AppRoute) {
        path.append(route)
    }

    func resetToRoot() {
        path = NavigationPath()
    }
}

enum AppRoute: Hashable {
    case game(countdown: Int, maxBubbles: Int)
    case result(finalScore: Double)
}
