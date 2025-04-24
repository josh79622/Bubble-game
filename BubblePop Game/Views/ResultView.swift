import SwiftUI

struct ResultView: View {
    @AppStorage("playerName") var playerName: String = ""
    @ObservedObject var scoreViewModel = ScoreViewModel()
    @Environment(\.dismiss) var dismiss
    @Binding var path: NavigationPath
    var finalScore: Double
    var onRestart: () -> Void
    @State private var goToStartView = true

    var body: some View {
        NavigationStack(path: $path) {
            VStack(spacing: 20) {
                Text("🎉 Game Over 🎉")
                    .font(.largeTitle)
                    .bold()

                Text("\(playerName), your score:")
                    .font(.title2)

                Text("\(String(format: "%.1f", finalScore))")
                    .font(.system(size: 60, weight: .bold))

                Divider().padding(.horizontal)

                TopScoresView(showNumber: 5)

                NavigationLink(
                    destination: StartView().environmentObject(scoreViewModel))
                {
                    Text("Play Again")
                        .font(.headline)
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(10)
                        .padding(.horizontal)
                }

                Button {
                    scoreViewModel.clearScores()
                } label: {
                    Text("Clear")
                        .font(.headline)
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(10)
                        .padding(.horizontal)
                }

                Spacer()
            }
            .padding()
            .navigationBarBackButtonHidden(true)
        }
        
    }
}

#Preview {
    ResultView(path: .constant(NavigationPath()), finalScore: 42.5) {
        print("Restart tapped")
    }
    .environmentObject(ScoreViewModel())
}
