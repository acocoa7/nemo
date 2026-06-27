import SwiftUI

/// 단서 숫자 하나를 격자 칸 크기의 박스에 담아 표시. 옅은 칩 배경으로 인접 숫자와 구분된다.
private struct ClueChip: View {
    let value: Int
    let cellSize: CGFloat
    let dimmed: Bool

    var body: some View {
        Text("\(value)")
            .font(.system(size: cellSize * 0.5).monospacedDigit().weight(.semibold))
            .minimumScaleFactor(0.5)
            .foregroundStyle(dimmed ? .secondary : .primary)
            .frame(width: cellSize, height: cellSize)
            .background(
                RoundedRectangle(cornerRadius: cellSize * 0.18)
                    .fill(Color(uiColor: .systemGray5))
                    .opacity(dimmed ? 0.25 : 0.7)
                    .padding(cellSize * 0.07)
            )
            .opacity(dimmed ? 0.5 : 1)
    }
}

/// 보드 왼쪽의 행 단서. 각 숫자는 cellSize 박스를 차지하고, 보드에 붙도록 오른쪽 정렬.
struct RowCluesColumn: View {
    let game: GameState
    let cellSize: CGFloat
    let width: CGFloat

    private var clues: [[Int]] { game.puzzle.rowClues }

    var body: some View {
        VStack(spacing: 0) {
            ForEach(clues.indices, id: \.self) { r in
                HStack(spacing: 0) {
                    Spacer(minLength: 0)
                    ForEach(clues[r].indices, id: \.self) { i in
                        ClueChip(value: clues[r][i], cellSize: cellSize,
                                 dimmed: game.isRowComplete(r))
                    }
                }
                .frame(width: width, height: cellSize)
            }
        }
    }
}

/// 보드 위쪽의 열 단서. 각 숫자는 cellSize 박스를 차지하고, 보드에 붙도록 아래쪽 정렬.
struct ColumnCluesRow: View {
    let game: GameState
    let cellSize: CGFloat
    let height: CGFloat

    private var clues: [[Int]] { game.puzzle.colClues }

    var body: some View {
        HStack(spacing: 0) {
            ForEach(clues.indices, id: \.self) { c in
                VStack(spacing: 0) {
                    Spacer(minLength: 0)
                    ForEach(clues[c].indices, id: \.self) { i in
                        ClueChip(value: clues[c][i], cellSize: cellSize,
                                 dimmed: game.isColComplete(c))
                    }
                }
                .frame(width: cellSize, height: height)
            }
        }
    }
}
