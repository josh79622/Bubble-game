import SwiftUI

struct ResultView: View {
    @AppStorage("playerName") var playerName: String = ""
    @EnvironmentObject var scoreViewModel: ScoreViewModel
    @EnvironmentObject var router: RouterManager
    var finalScore: Double

    var body: some View {
        VStack(spacing: 20) {
            Text("🎉 Game Over 🎉")
                .font(.largeTitle)
                .bold()

            Text("\(playerName), your score:")
                .font(.title2)

            Text("\(String(format: "%.1f", finalScore))")
                .font(.system(size: 60, weight: .bold))

            Divider().padding(.horizontal) // split into two sections

            TopScoresView(showNumber: 5)

            Button {
                router.resetToRoot()
            } label: {
                Text("Play Again")
                    .font(.headline)
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(10)
                    .padding(.horizontal)
            }

//            // for clear all the record. it's for testing.
//            Button {
//                scoreViewModel.clearScores()
//            } label: {
//                Text("Clear")
//                    .font(.headline)
//                    .padding()
//                    .frame(maxWidth: .infinity)
//                    .background(Color.blue)
//                    .foregroundColor(.white)
//                    .cornerRadius(10)
//                    .padding(.horizontal)
//            }

            Spacer()
        }
        .padding()
        .navigationBarBackButtonHidden(true)
    }
}

#Preview {
    ResultView(finalScore: 42.5)
        .environmentObject(ScoreViewModel())
        .environmentObject(RouterManager())
}
