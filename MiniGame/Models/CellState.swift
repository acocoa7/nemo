import Foundation

/// 보드의 한 칸 상태.
/// - empty: 아무 표시 없음
/// - filled: 칠한 칸 (정답 판정 대상)
/// - marked: X 표시 (빈칸 확정 메모, 정답 판정에는 영향 없음)
enum CellState: Int, Codable {
    case empty = 0
    case filled = 1
    case marked = 2

    var isFilled: Bool { self == .filled }
}

/// 격자 좌표.
struct Cell: Hashable, Codable {
    let row: Int
    let col: Int
}
