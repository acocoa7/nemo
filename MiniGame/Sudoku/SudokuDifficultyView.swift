import SwiftUI

/// 스도쿠 허브: 난이도 등급을 고르고 등급별 완료 개수를 보여준다.
struct SudokuDifficultyView: View {
    let library: SudokuLibrary
    let store: SudokuProgressStore

    private var groups: [(difficulty: Int, puzzles: [SudokuPuzzle])] {
        library.groupedByDifficulty
    }

    var body: some View {
        List {
            ForEach(groups, id: \.difficulty) { group in
                NavigationLink(value: AppRoute.sudokuDifficulty(group.difficulty)) {
                    row(level: group.difficulty, puzzles: group.puzzles)
                }
            }
        }
        .navigationTitle("스도쿠")
        .navigationBarTitleDisplayMode(.inline)
    }

    @ViewBuilder
    private func row(level: Int, puzzles: [SudokuPuzzle]) -> some View {
        let done = store.completedCount(in: puzzles)
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(Difficulty.name(level)).font(.headline)
                Text(Difficulty.stars(level)).foregroundStyle(.orange)
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 4) {
                Text("\(done) / \(puzzles.count)")
                    .font(.subheadline.monospacedDigit())
                    .foregroundStyle(done == puzzles.count ? .green : .secondary)
                Text("완료").font(.caption2).foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 4)
    }
}
