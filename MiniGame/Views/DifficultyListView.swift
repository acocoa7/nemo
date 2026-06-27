import SwiftUI

/// 네모네모 로직 허브: 난이도 등급을 고르고 등급별 완료 개수를 보여준다.
/// (홈의 단일 NavigationStack 안에서 푸시되는 콘텐츠 뷰 — 자체 스택 없음)
struct DifficultyListView: View {
    let library: PuzzleLibrary
    let store: ProgressStore

    private var groups: [(difficulty: Int, puzzles: [Puzzle])] {
        library.groupedByDifficulty
    }

    var body: some View {
        List {
            ForEach(groups, id: \.difficulty) { group in
                NavigationLink(value: AppRoute.nonogramDifficulty(group.difficulty)) {
                    row(level: group.difficulty, puzzles: group.puzzles)
                }
            }
        }
        .navigationTitle("네모네모 로직")
        .navigationBarTitleDisplayMode(.inline)
    }

    @ViewBuilder
    private func row(level: Int, puzzles: [Puzzle]) -> some View {
        let done = puzzles.filter { store.isCompleted($0.id) }.count
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(Difficulty.name(level))
                    .font(.headline)
                Text(Difficulty.stars(level))
                    .foregroundStyle(.orange)
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 4) {
                Text("\(done) / \(puzzles.count)")
                    .font(.subheadline.monospacedDigit())
                    .foregroundStyle(done == puzzles.count ? .green : .secondary)
                Text("완료")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 4)
    }
}
