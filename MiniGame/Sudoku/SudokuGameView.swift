import SwiftUI

/// 스도쿠 게임 화면: 타이머·힌트 상태, 보드, 숫자 패드.
struct SudokuGameView: View {
    @State private var game: SudokuGame

    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    init(puzzle: SudokuPuzzle, store: SudokuProgressStore) {
        _game = State(initialValue: SudokuGame(puzzle: puzzle, store: store))
    }

    var body: some View {
        VStack(spacing: 12) {
            statusBar

            SudokuBoardView(game: game)
                .padding(.horizontal, 8)

            SudokuPadView(game: game)
        }
        .navigationTitle("스도쿠 \(game.puzzle.name)")
        .navigationBarTitleDisplayMode(.inline)
        .onReceive(timer) { _ in game.tick() }
        .overlay { if game.isComplete { completionBanner } }
    }

    private var statusBar: some View {
        HStack {
            Label(TimeFormatter.string(from: game.elapsed), systemImage: "clock")
                .monospacedDigit()
            Spacer()
            if game.hintsUsed > 0 {
                Label("\(game.hintsUsed)", systemImage: "lightbulb.fill")
                    .foregroundStyle(.orange)
            }
            Button { game.reset() } label: {
                Image(systemName: "arrow.counterclockwise")
            }
        }
        .font(.subheadline)
        .padding(.horizontal)
        .padding(.top, 6)
    }

    private var completionBanner: some View {
        VStack(spacing: 12) {
            Image(systemName: "party.popper.fill")
                .font(.system(size: 44))
                .foregroundStyle(.yellow)
            Text("완성!").font(.largeTitle.bold())
            Text(TimeFormatter.string(from: game.elapsed))
                .font(.title2.monospacedDigit())
                .foregroundStyle(.secondary)
        }
        .padding(32)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 20))
        .shadow(radius: 10)
    }
}
