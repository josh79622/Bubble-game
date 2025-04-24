//
//  GameView.swift
//  BubblePop Game
//
//  Created by Josh Tsai on 2025/4/15.
//

import SwiftUI
import Combine

struct Bubble: Identifiable {
    let id = UUID()
    let color: Color
    let position: CGPoint
    let points: Int
    let createdTime: Date
    let disappearTime: Int
    var opacity: Double = 1.0

    func pop() -> Int {
        return points
    }
}

struct GameView: View {
    let countdown: Int
    let maxBubbles: Int
    @Binding var path: NavigationPath
    @AppStorage("playerName") var playerName: String = "Default Name"
    @EnvironmentObject var scoreViewModel: ScoreViewModel
    @State private var timeRemaining: Double
    @State private var TimeRemainingINT: Int = 0
    @State private var timerCancellable: AnyCancellable?
    @State private var bubbles: [Bubble] = []
    @State private var score: Double = 0
    @State private var preCountdown: Int = 3
    @State private var preTimer: AnyCancellable?
    @State private var bubbleAreaSize: CGSize = .zero
    @State private var previousTapColour: Color? = nil
    @State private var navigateToResult: Bool = false

    init(countdown: Int, maxBubbles: Int, path: Binding<NavigationPath>) {
        self.countdown = countdown
        self.maxBubbles = maxBubbles
        self._path = path
        _timeRemaining = State(initialValue: Double(countdown))
    }

    var body: some View {
        VStack {
            Spacer(minLength: 60)
            
            headerView

            ZStack {
                GeometryReader { geo in
                    VStack {
                        Rectangle()
                            .fill(Color.gray.opacity(0.1))
                            .frame(height: 500)
                            .cornerRadius(12)
                            .background(
                                GeometryReader { innerGeo in
                                    Color.clear.onAppear {
                                        bubbleAreaSize = innerGeo.size
                                    }
                                }
                            )
                            .overlay(bubbleLayer)
                            .padding()
                    }
                }
            }

            NavigationLink(destination: ResultView(path: $path, finalScore: score, onRestart: {
                // Restart action
            }), isActive: $navigateToResult) {
                EmptyView()
            }
            Spacer()
        }
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                
                startPreCountdown()
            }
        }
        .onChange(of: TimeRemainingINT) {
            var newBubbles: [Bubble] = []
            for bubble in bubbles{
                if bubble.opacity != 0 {
                    newBubbles += [bubble]
                }
            }
            bubbles = newBubbles
            generateBubbles()
        }
        .onDisappear {
            updatePlayerScore()
            timerCancellable?.cancel()
            preTimer?.cancel()
        }
        .background(Color.white)
        .edgesIgnoringSafeArea(.all)
    }
    
    private var headerView: some View {
        VStack {
            if preCountdown > 0 {
                Text("Game starts in: \(preCountdown)")
                    .font(.largeTitle)
                    .padding()
            } else {
                Text("Time Remaining: \(Int(timeRemaining))")
                    .font(.largeTitle)
                    .bold()
                Text("Score: \(String(format: "%.1f", score))")
                    .font(.title2)
            }
        }
    }

    private var bubbleLayer: some View {
        ZStack {
            ForEach(bubbles) { bubble in
                ZStack {
                    Circle()
                        .fill(bubble.color)
                        .frame(width: 60, height: 60)

                    Circle()
                        .fill(Color.white.opacity(0.3))
                        .frame(width: 20, height: 20)
                        .offset(x: -15, y: -15)
                        .blur(radius: 1)
                }
                .opacity(bubble.opacity)
                .position(bubble.position)
                .onTapGesture {
                    if let index = bubbles.firstIndex(where: { $0.id == bubble.id }) {
                        var gained = Double(bubbles[index].pop())
                        if previousTapColour == bubble.color {
                            gained *= 1.5
                        }
                        score += gained
                        previousTapColour = bubble.color
                        bubbles.remove(at: index)
                    }
                }
            }
        }
    }

    private func updatePlayerScore() {
        scoreViewModel.addScore(name: playerName, score: score)
    }

    private func generateBubbles() {
        let remainingBubbles = bubbles.count
        let width = bubbleAreaSize.width
        let height = bubbleAreaSize.height
        let bubbleRadius: CGFloat = 30
        let minX = bubbleRadius
        let maxX = width - bubbleRadius
        let minY = bubbleRadius
        let maxY = height - bubbleRadius
        var newBubbles: [Bubble] = []

        for _ in remainingBubbles..<maxBubbles {
            var attempts = 0
            var valid = false
            var newBubble: Bubble!

            while attempts < 20 && !valid {
                let position = CGPoint(
                    x: CGFloat.random(in: minX...maxX),
                    y: CGFloat.random(in: minY...maxY)
                )
                if newBubbles.allSatisfy({ distance($0.position, position) > bubbleRadius * 2 }) && bubbles.allSatisfy({ distance($0.position, position) > bubbleRadius * 2 }) {
                    let (color, points) = randomBubbleColorAndPoints()
                    newBubble = Bubble(
                        color: color,
                        position: position,
                        points: points,
                        createdTime: Date(),
                        disappearTime: Int.random(in: 1...3),
                        opacity: 1.0
                    )
                    valid = true
                }
                attempts += 1
            }

            if valid {
                newBubbles.append(newBubble)
            }
        }

        bubbles += newBubbles
    }

    private func distance(_ a: CGPoint, _ b: CGPoint) -> CGFloat {
        return sqrt(pow(a.x - b.x, 2) + pow(a.y - b.y, 2))
    }

    private func startPreCountdown() {
        // Delay countdown start until bubbleAreaSize is ready
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            preTimer = Timer
                .publish(every: 1, on: .main, in: .common)
                .autoconnect()
                .sink { _ in
                    if preCountdown > 1 {
                        preCountdown -= 1
                    } else {
                        preCountdown = 0
                        preTimer?.cancel()
                        generateBubbles()
                        startTimer()
                    }
                }
        }
    }

    private func startTimer() {
        timerCancellable = Timer
            .publish(every: 0.1, on: .main, in: .common)
            .autoconnect()
            .sink { _ in
                if timeRemaining > 0 {
                    timeRemaining = max(timeRemaining - 0.1, 0)
                    TimeRemainingINT = Int(timeRemaining)
                    for i in bubbles.indices {
                        bubbles[i].opacity = computeOpacity(for: bubbles[i])
                    }
                } else {
                    updatePlayerScore()
                    timerCancellable?.cancel()
                    navigateToResult = true
                }
            }
    }
    
    private func computeOpacity(for bubble: Bubble) -> Double {
        let elapsed = Date().timeIntervalSince(bubble.createdTime)
        let showTime: Double = Double(bubble.disappearTime) / 2
        let fadingTime: Double = Double(bubble.disappearTime) - showTime
        if elapsed < showTime {
            return 1.0
        } else if elapsed < Double(bubble.disappearTime) {
            return 1.0 - (elapsed - showTime) / fadingTime
        } else {
            return 0.0
        }
    }

    private func randomBubbleColorAndPoints() -> (Color, Int) {
        let roll = Double.random(in: 0..<1)
        switch roll {
        case 0..<0.40:
            return (.red, 1)
        case 0.40..<0.70:
            return (Color(red: 1.0, green: 0.6, blue: 0.8), 2)
        case 0.70..<0.85:
            return (.green, 5)
        case 0.85..<0.95:
            return (.blue, 8)
        default:
            return (.black, 10)
        }
    }
}

#Preview {
    GameView(countdown: 60, maxBubbles: 10, path: .constant(NavigationPath()))
        .environmentObject(ScoreViewModel())
}
