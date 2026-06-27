import SwiftUI

/// 9×9 스도쿠 보드. 탭으로 칸 선택, 선택/동일 숫자/충돌 강조, 메모(3×3 작은 숫자) 표시.
struct SudokuBoardView: View {
    @Bindable var game: SudokuGame

    var body: some View {
        GeometryReader { geo in
            let side = min(geo.size.width, geo.size.height)
            let cell = side / 9

            VStack(spacing: 0) {
                ForEach(0..<9, id: \.self) { r in
                    HStack(spacing: 0) {
                        ForEach(0..<9, id: \.self) { c in
                            cellView(row: r, col: c, size: cell)
                        }
                    }
                }
            }
            .frame(width: side, height: side)
            .overlay { gridLines(side: side, cell: cell) }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
        }
    }

    // MARK: - 셀

    @ViewBuilder
    private func cellView(row r: Int, col c: Int, size: CGFloat) -> some View {
        let value = game.values[r][c]
        let cell = Cell(row: r, col: c)
        let isConflict = game.conflicts.contains(cell)

        ZStack {
            background(row: r, col: c)
            if value != 0 {
                Text("\(value)")
                    .font(.system(size: size * 0.55, weight: game.given[r][c] ? .bold : .regular))
                    .foregroundStyle(isConflict ? .red : (game.given[r][c] ? .primary : Color.accentColor))
            } else if !game.notes[r][c].isEmpty {
                notesView(game.notes[r][c], size: size)
            }
        }
        .frame(width: size, height: size)
        .contentShape(Rectangle())
        .onTapGesture { game.select(row: r, col: c) }
    }

    private func background(row r: Int, col c: Int) -> some View {
        let sel = game.selected
        var color = Color.clear
        if let s = sel {
            let sameUnit = s.row == r || s.col == c
                || (s.row / 3 == r / 3 && s.col / 3 == c / 3)
            let selValue = game.values[s.row][s.col]
            if s.row == r && s.col == c {
                color = Color.accentColor.opacity(0.30)          // 선택 칸
            } else if selValue != 0 && game.values[r][c] == selValue {
                color = Color.accentColor.opacity(0.22)          // 같은 숫자
            } else if sameUnit {
                color = Color.accentColor.opacity(0.08)          // 같은 행/열/박스
            }
        }
        return Rectangle().fill(color)
    }

    private func notesView(_ notes: Set<Int>, size: CGFloat) -> some View {
        VStack(spacing: 0) {
            ForEach(0..<3, id: \.self) { nr in
                HStack(spacing: 0) {
                    ForEach(0..<3, id: \.self) { nc in
                        let n = nr * 3 + nc + 1
                        Text(notes.contains(n) ? "\(n)" : " ")
                            .font(.system(size: size * 0.2))
                            .foregroundStyle(.secondary)
                            .frame(width: size / 3, height: size / 3)
                    }
                }
            }
        }
    }

    // MARK: - 격자선

    private func gridLines(side: CGFloat, cell: CGFloat) -> some View {
        Canvas { ctx, _ in
            for i in 0...9 {
                let p = CGFloat(i) * cell
                let thick = (i % 3 == 0)
                var v = Path()
                v.move(to: CGPoint(x: p, y: 0)); v.addLine(to: CGPoint(x: p, y: side))
                var h = Path()
                h.move(to: CGPoint(x: 0, y: p)); h.addLine(to: CGPoint(x: side, y: p))
                let color: Color = thick ? .primary : .secondary.opacity(0.4)
                ctx.stroke(v, with: .color(color), lineWidth: thick ? 2 : 0.5)
                ctx.stroke(h, with: .color(color), lineWidth: thick ? 2 : 0.5)
            }
        }
        .allowsHitTesting(false)
    }
}
