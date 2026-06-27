import Foundation

/// 하나의 네모네모 로직 퍼즐 정의.
/// `solution`은 0/1 정수 배열(JSON 친화적)로 저장하고, 행/열 단서는 앱에서 자동 계산한다.
struct Puzzle: Codable, Identifiable, Hashable {
    let id: String
    let name: String
    let rows: Int
    let cols: Int
    /// 난이도 등급 1(쉬움)~4(매우 어려움). 없으면 1.
    var difficulty: Int = 1
    /// solution[row][col] == 1 이면 칠해야 하는 칸.
    let solution: [[Int]]

    /// solution[row][col] 이 칠해진 칸인지.
    func isSolutionFilled(row: Int, col: Int) -> Bool {
        solution[row][col] == 1
    }

    /// 각 행의 단서 (연속된 칠한 칸 묶음의 길이). 빈 줄은 [0].
    var rowClues: [[Int]] {
        solution.map { Self.clues(for: $0) }
    }

    /// 각 열의 단서.
    var colClues: [[Int]] {
        (0..<cols).map { col in
            let column = (0..<rows).map { solution[$0][col] }
            return Self.clues(for: column)
        }
    }

    /// 한 줄(0/1 배열)에서 연속 묶음 길이 배열을 계산. 모두 0이면 [0].
    static func clues(for line: [Int]) -> [Int] {
        var result: [Int] = []
        var run = 0
        for value in line {
            if value == 1 {
                run += 1
            } else if run > 0 {
                result.append(run)
                run = 0
            }
        }
        if run > 0 { result.append(run) }
        return result.isEmpty ? [0] : result
    }

    /// 현재 칠한 칸들이 정답과 일치하는지 (marked/X는 무시).
    func isSolved(by grid: [[CellState]]) -> Bool {
        for r in 0..<rows {
            for c in 0..<cols {
                if grid[r][c].isFilled != isSolutionFilled(row: r, col: c) {
                    return false
                }
            }
        }
        return true
    }
}
