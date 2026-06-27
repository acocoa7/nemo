import Foundation

/// 스도쿠 퍼즐. givens[r][c] == 0 이면 빈칸, 그 외 1~9는 주어진 단서.
struct SudokuPuzzle: Codable, Identifiable, Hashable {
    let id: String
    let name: String
    /// 난이도 등급 1(쉬움)~4(매우 어려움).
    var difficulty: Int = 1
    let givens: [[Int]]      // 9×9, 0=빈칸
    let solution: [[Int]]    // 9×9, 1~9
}
