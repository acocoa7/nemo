import SwiftUI

/// 격자 보드. Canvas로 그리고 DragGesture로 연속 칠하기를 처리한다.
struct BoardView: View {
    @Bindable var game: GameState
    let cellSize: CGFloat
    /// 그리기 모드일 때만 칠하기 제스처를 붙인다 (이동 모드에선 패닝에 양보).
    var paintEnabled: Bool = true

    @State private var stroke: (activeType: CellState, adding: Bool)?

    private var rows: Int { game.puzzle.rows }
    private var cols: Int { game.puzzle.cols }
    private var boardWidth: CGFloat { CGFloat(cols) * cellSize }
    private var boardHeight: CGFloat { CGFloat(rows) * cellSize }

    var body: some View {
        let canvas = Canvas { context, _ in
            draw(in: context)
        }
        .frame(width: boardWidth, height: boardHeight)
        .background(Color(.systemBackground))

        if paintEnabled {
            canvas.gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { value in handleDrag(at: value.location) }
                    .onEnded { _ in stroke = nil }
            )
        } else {
            canvas
        }
    }

    // MARK: - 입력

    private func handleDrag(at location: CGPoint) {
        let col = Int(location.x / cellSize)
        let row = Int(location.y / cellSize)
        guard row >= 0, row < rows, col >= 0, col < cols else { return }

        if let stroke {
            // 이어지는 칸: 같은 종류만 바꾼다 (칠한 네모/기존 X 보존).
            game.continueStroke(row: row, col: col,
                                activeType: stroke.activeType, adding: stroke.adding)
        } else {
            // 시작 칸: 현재 툴 기준으로 토글하고, 이 획의 종류/방향을 기록.
            let activeType: CellState = (game.tool == .fill) ? .filled : .marked
            let adding = game.grid[row][col] != activeType
            game.beginStroke(row: row, col: col, to: adding ? activeType : .empty)
            stroke = (activeType, adding)
        }
    }

    // MARK: - 그리기

    private func draw(in context: GraphicsContext) {
        for r in 0..<rows {
            for c in 0..<cols {
                let rect = CGRect(
                    x: CGFloat(c) * cellSize,
                    y: CGFloat(r) * cellSize,
                    width: cellSize,
                    height: cellSize
                )
                let cell = game.grid[r][c]
                let isMistake = game.mistakes.contains(Cell(row: r, col: c))

                if cell == .filled {
                    context.fill(Path(rect), with: .color(isMistake ? .red : .primary))
                } else if isMistake {
                    context.fill(Path(rect), with: .color(.red.opacity(0.3)))
                }

                if cell == .marked {
                    drawMark(in: context, rect: rect)
                }
            }
        }
        drawGridLines(in: context)
    }

    private func drawMark(in context: GraphicsContext, rect: CGRect) {
        let inset = rect.insetBy(dx: cellSize * 0.28, dy: cellSize * 0.28)
        var path = Path()
        path.move(to: CGPoint(x: inset.minX, y: inset.minY))
        path.addLine(to: CGPoint(x: inset.maxX, y: inset.maxY))
        path.move(to: CGPoint(x: inset.maxX, y: inset.minY))
        path.addLine(to: CGPoint(x: inset.minX, y: inset.maxY))
        context.stroke(path, with: .color(.secondary), lineWidth: max(1.5, cellSize * 0.08))
    }

    private func drawGridLines(in context: GraphicsContext) {
        for c in 0...cols {
            let x = CGFloat(c) * cellSize
            var path = Path()
            path.move(to: CGPoint(x: x, y: 0))
            path.addLine(to: CGPoint(x: x, y: boardHeight))
            let thick = (c % 5 == 0)
            context.stroke(path, with: .color(thick ? .primary : .secondary.opacity(0.4)),
                           lineWidth: thick ? 2 : 0.5)
        }
        for r in 0...rows {
            let y = CGFloat(r) * cellSize
            var path = Path()
            path.move(to: CGPoint(x: 0, y: y))
            path.addLine(to: CGPoint(x: boardWidth, y: y))
            let thick = (r % 5 == 0)
            context.stroke(path, with: .color(thick ? .primary : .secondary.opacity(0.4)),
                           lineWidth: thick ? 2 : 0.5)
        }
    }
}
