import SwiftUI

/// 한 난이도에 속한 스도쿠 퍼즐 목록.
struct SudokuPuzzleListView: View {
    let level: Int
    let puzzles: [SudokuPuzzle]
    let store: SudokuProgressStore

    var body: some View {
        List {
            ForEach(puzzles) { puzzle in
                NavigationLink(value: AppRoute.sudokuPuzzle(puzzle)) {
                    HStack(spacing: 10) {
                        Image(systemName: store.isCompleted(puzzle.id) ? "checkmark.circle.fill" : "circle")
                            .foregroundStyle(store.isCompleted(puzzle.id) ? .green : .secondary)
                        Text(puzzle.name)
                        Spacer()
                        if let best = store.bestTime(for: puzzle.id) {
                            Text(TimeFormatter.string(from: best))
                                .font(.subheadline.monospacedDigit())
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }
        }
        .navigationTitle(Difficulty.name(level))
        .navigationBarTitleDisplayMode(.inline)
    }
}
