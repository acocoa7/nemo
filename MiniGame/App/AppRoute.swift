import Foundation

/// 미니게임 허브의 모든 화면 전환을 표현하는 라우트. 홈의 단일 NavigationStack에서 사용한다.
enum AppRoute: Hashable {
    case nonogram                       // 네모 허브(난이도 목록)
    case nonogramDifficulty(Int)
    case nonogramPuzzle(Puzzle)

    case sudoku                         // 스도쿠 허브(난이도 목록)
    case sudokuDifficulty(Int)
    case sudokuPuzzle(SudokuPuzzle)
}
