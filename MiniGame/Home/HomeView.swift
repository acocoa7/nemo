import SwiftUI

/// 미니게임 허브 홈. 카드 그리드에서 게임을 고르면 각 게임의 난이도 선택으로 이어진다.
/// 단일 NavigationStack에서 모든 화면 전환(AppRoute)을 처리한다.
struct HomeView: View {
    let nonogramLibrary: PuzzleLibrary
    let nonogramStore: ProgressStore
    let sudokuLibrary: SudokuLibrary
    let sudokuStore: SudokuProgressStore

    private let columns = [GridItem(.flexible(), spacing: 16),
                           GridItem(.flexible(), spacing: 16)]

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVGrid(columns: columns, spacing: 16) {
                    gameCard(title: "네모네모 로직", icon: "square.grid.3x3.fill",
                             color: .green, route: .nonogram,
                             done: nonogramDone, total: nonogramLibrary.puzzles.count)
                    gameCard(title: "스도쿠", icon: "number.square.fill",
                             color: .blue, route: .sudoku,
                             done: sudokuStore.completedCount(in: sudokuLibrary.puzzles),
                             total: sudokuLibrary.puzzles.count)
                }
                .padding()
            }
            .navigationTitle("공씨네 미니게임")
            .navigationDestination(for: AppRoute.self) { route in
                destination(for: route)
            }
        }
    }

    private var nonogramDone: Int {
        nonogramLibrary.puzzles.filter { nonogramStore.isCompleted($0.id) }.count
    }

    // MARK: - 카드

    private func gameCard(title: String, icon: String, color: Color,
                          route: AppRoute, done: Int, total: Int) -> some View {
        NavigationLink(value: route) {
            VStack(spacing: 12) {
                Image(systemName: icon)
                    .font(.system(size: 52))
                    .foregroundStyle(color)
                Text(title)
                    .font(.headline)
                    .foregroundStyle(.primary)
                Text("\(done) / \(total)")
                    .font(.caption.monospacedDigit())
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 170)
            .background(Color(uiColor: .secondarySystemBackground),
                        in: RoundedRectangle(cornerRadius: 20))
        }
        .buttonStyle(.plain)
    }

    // MARK: - 라우팅

    @ViewBuilder
    private func destination(for route: AppRoute) -> some View {
        switch route {
        case .nonogram:
            DifficultyListView(library: nonogramLibrary, store: nonogramStore)
        case .nonogramDifficulty(let level):
            PuzzleListView(level: level,
                           puzzles: nonogramLibrary.groupedByDifficulty
                               .first { $0.difficulty == level }?.puzzles ?? [],
                           store: nonogramStore)
        case .nonogramPuzzle(let puzzle):
            GameView(puzzle: puzzle, store: nonogramStore)
        case .sudoku:
            SudokuDifficultyView(library: sudokuLibrary, store: sudokuStore)
        case .sudokuDifficulty(let level):
            SudokuPuzzleListView(level: level,
                                 puzzles: sudokuLibrary.groupedByDifficulty
                                     .first { $0.difficulty == level }?.puzzles ?? [],
                                 store: sudokuStore)
        case .sudokuPuzzle(let puzzle):
            SudokuGameView(puzzle: puzzle, store: sudokuStore)
        }
    }
}
