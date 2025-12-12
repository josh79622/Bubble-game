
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
    let position: CGPoint // bubble's position on the assigned area.
    let points: Int // the points players can get after pop it.
    let createdTime: Date // The time that this bubble was made.
    let disappearTime: Int // How many seconds the bubble needs to disappear
    var opacity: Double = 1.0 // The bubble slowly disappears

    func pop() -> Int {
        return points
    }
}

// for showing after players pop the bubble.
struct ScoreDisplay: Identifiable {
    let id = UUID()
    let text: String
    let position: CGPoint
}

struct GameView: View {
    let countdown: Int // get from ResultView's settings
    let maxBubbles: Int // get from ResultView's settings
    @AppStorage("playerName") var playerName: String = "Default Name" // Get the player name for recording their scores.
    @EnvironmentObject var scoreViewModel: ScoreViewModel // The viewModel for recording and fetching scores
    @EnvironmentObject var router: RouterManager // for directing to the result view
    @State private var timeRemaining: Double // The remaining time
    @State private var TimeRemainingINT: Int = 0
    @State private var timerCancellable: AnyCancellable? // for canceling the timer
    @State private var bubbles: [Bubble] = [] // All the bubbles showing on screen
    @State private var score: Double = 0 // the score that players get so far
    @State private var preCountdown: Int = 3 // pre countdown
    @State private var preTimer: AnyCancellable? // for canceling the pre countdown timer
    @State private var bubbleAreaSize: CGSize = .zero // The size of the area that bubbles can show on
    @State private var previousTapColour: Color? = nil // to record if players get combo points
    @State private var scoreDisplays: [ScoreDisplay] = [] // for showing the points players get after pop the bubbles

    init(countdown: Int, maxBubbles: Int) { // to initialise the remaining time
        self.countdown = countdown
        self.maxBubbles = maxBubbles
        _timeRemaining = State(initialValue: Double(countdown))
    }

    var body: some View {
        VStack {
            Spacer(minLength: 120)
            
            headerView // The timer and the points
            
            Rectangle() // The area that bubbles show up and down
                .fill(Color.gray.opacity(0.1)) // background colour
                .frame(height: 500)
                .cornerRadius(12)
                .background(
                    GeometryReader { innerGeo in
                        Color.clear.onAppear {
                            bubbleAreaSize = innerGeo.size // to get the size of this area
                        }
                    }
                )
                .overlay(bubbleLayer) // the view of showing bubbles
                .padding()

            Spacer()
        }
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) { // Do the pre countdown 0.2 seconds after the view is loaded
                startPreCountdown()
            }
        }
        .onChange(of: TimeRemainingINT) { // everytime the int-remaining time changes, the invisible bubbles would be removed and generate new bubbles
            var newBubbles: [Bubble] = []
            for bubble in bubbles{
                if bubble.opacity != 0 {
                    newBubbles += [bubble]
                }
            }
            bubbles = newBubbles
            generateBubbles()
        }
        .onDisappear { // when leaving this view, update the score and cancel the timer.
//            updatePlayerScore() // cancel the updateScore here
            timerCancellable?.cancel()
            preTimer?.cancel()
        }
        .background(Color.white)
        .edgesIgnoringSafeArea(.all)
    }
    
    private var headerView: some View {
        VStack {
            if preCountdown > 0 { // pre countdown
                Text("Game starts in: \(preCountdown)")
                    .font(.largeTitle)
                    .padding()
            } else { // real countdown
                Text("Time Remaining: \(Int(timeRemaining))")
                    .font(.largeTitle)
                    .bold()
                Text("Score: \(String(format: "%.1f", score))")
                    .font(.title2)
            }
        }
    }

    private var bubbleLayer: some View {
        ZStack { // for two layers, bubbles and the points players get after poping
            ForEach(bubbles) { bubble in // to display all the bubbles
                ZStack {
                    Circle() // make the bubble circle
                        .fill(bubble.color)
                        .frame(width: 60, height: 60)

                    Circle() // make the reflection on bubble's surface
                        .fill(Color.white.opacity(0.3))
                        .frame(width: 20, height: 20)
                        .offset(x: -15, y: -15)
                        .blur(radius: 1)
                }
                .opacity(bubble.opacity) // for slowing vanish the bubbles
                .position(bubble.position) // set the position
                .onTapGesture {
                    if let index = bubbles.firstIndex(where: { $0.id == bubble.id }) {
                        var gained = Double(bubbles[index].pop())
                        if previousTapColour == bubble.color { // if pop the sam colour bubbles, get extra points
                            gained *= 1.5
                        }
                        score += gained // add the points to total points
                        previousTapColour = bubble.color

                        // Show score display
                        let display = ScoreDisplay(text: "+\(String(format: "%.1f", gained))", position: bubble.position)
                        scoreDisplays.append(display) // create one scoredisplay to show the points players get after poping

                        // Animate removal after 1 second
                        DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
                            withAnimation {
                                scoreDisplays.removeAll { $0.id == display.id }
                            }
                        }

                        bubbles.remove(at: index)
                    }
                }
            }
            // Score displays overlay
            ForEach(scoreDisplays) { display in
                Text(display.text)
                    .font(.headline)
                    .foregroundColor(.yellow)
                    .position(display.position)
                    .transition(.opacity)
            }
        }
    }

    private func updatePlayerScore() { // update the score of this player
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

        for _ in remainingBubbles..<maxBubbles { // the bubbles need to be added up to max number
            var attempts = 0

            while attempts < 20 { // try 20 times for making each bubble on the valid position
                let position = CGPoint( // get a random position within the area
                    x: CGFloat.random(in: minX...maxX),
                    y: CGFloat.random(in: minY...maxY)
                )
                
                // bubbles cannot overlap all other bubbles
                if newBubbles.allSatisfy({ distance($0.position, position) > bubbleRadius * 2 }) && bubbles.allSatisfy({ distance($0.position, position) > bubbleRadius * 2 }) {
                    let (color, points) = BubbleColorManager.randomColorAndPoints() // get the colour by different probabilities
                    newBubbles.append(
                        Bubble(
                            color: color,
                            position: position,
                            points: points,
                            createdTime: Date(),
                            disappearTime: Int.random(in: 1...3),
                            opacity: 1.0
                        )
                    )
                    break
                }
                attempts += 1
            }
        }

        bubbles += newBubbles // add new made bubbles to all bubbles array
    }

    // to get the distance between two points(bubbles)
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

    private func startTimer() { // start to count down
        timerCancellable = Timer
            .publish(every: 0.1, on: .main, in: .common) // make it change every 0.1 seconds for making the vanishing more smooth
            .autoconnect()
            .sink { _ in
                if timeRemaining > 0 {
                    timeRemaining = max(timeRemaining - 0.1, 0)
                    TimeRemainingINT = Int(timeRemaining) // get the remainint time (int version)
                    for i in bubbles.indices {
                        // get the opacity
                        bubbles[i].opacity = computeOpacity(for: bubbles[i])
                    }
                } else {
                    // time's up, update the score and direct to resultView
                    updatePlayerScore()
                    timerCancellable?.cancel()
                    router.navigate(to: .result(finalScore: score))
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
}

#Preview {
    GameView(countdown: 60, maxBubbles: 10)
        .environmentObject(ScoreViewModel())
        .environmentObject(RouterManager())
}
