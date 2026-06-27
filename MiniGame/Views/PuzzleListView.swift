import SwiftUI

/// 한 난이도에 속한 퍼즐들을 크기별 섹션으로 보여주는 세부 목록.
struct PuzzleListView: View {
    let level: Int
    let puzzles: [Puzzle]
    let store: ProgressStore

    /// 크기별로 묶어 정렬 (작은 것부터).
    private var bySize: [(size: Int, puzzles: [Puzzle])] {
        let groups = Dictionary(grouping: puzzles) { $0.rows }
        return groups.keys.sorted().map { ($0, groups[$0] ?? []) }
    }

    var body: some View {
        List {
            ForEach(bySize, id: \.size) { group in
                Section("\(group.size) × \(group.size)") {
                    ForEach(group.puzzles) { puzzle in
                        NavigationLink(value: AppRoute.nonogramPuzzle(puzzle)) {
                            row(for: puzzle)
                        }
                    }
                }
            }
        }
        .navigationTitle(Difficulty.name(level))
        .navigationBarTitleDisplayMode(.inline)
    }

    @ViewBuilder
    private func row(for puzzle: Puzzle) -> some View {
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

/// 경과 시간 포맷 (mm:ss).
enum TimeFormatter {
    static func string(from interval: TimeInterval) -> String {
        let total = Int(interval)
        return String(format: "%02d:%02d", total / 60, total % 60)
    }
}
