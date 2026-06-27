import SwiftUI

/// 보드 조작 모드. 큰 판에서 한 손가락 드래그 충돌을 피하기 위해 그리기/이동을 분리한다.
enum BoardMode {
    case draw   // 칠하기
    case move   // 화면 이동(패닝)
}

/// 한 퍼즐을 푸는 게임 화면. 단서·보드·타이머·도구 모음을 조립한다.
struct GameView: View {
    @State private var game: GameState

    // 줌/이동 상태 — userScale은 '화면맞춤(fit)' 대비 상대 배율(기본 1배).
    @State private var userScale: CGFloat = 1
    @State private var lastUserScale: CGFloat = 1
    @State private var panOffset: CGSize = .zero
    @State private var lastPan: CGSize = .zero
    @State private var mode: BoardMode = .draw

    /// 모든 칸이 손가락으로 누르기 편한 기준 셀 크기.
    private let baseCell: CGFloat = 30

    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    init(puzzle: Puzzle, store: ProgressStore) {
        _game = State(initialValue: GameState(puzzle: puzzle, store: store))
    }

    var body: some View {
        VStack(spacing: 0) {
            statusBar

            GeometryReader { geo in
                boardContainer(in: geo.size)
            }
            .clipped()

            ToolbarView(game: game, mode: $mode, onResetZoom: resetZoom)
        }
        .navigationTitle(game.puzzle.name)
        .navigationBarTitleDisplayMode(.inline)
        .onReceive(timer) { _ in game.tick() }
        .overlay { if game.isComplete { completionBanner } }
    }

    // MARK: - 상단 상태바 (타이머 / 힌트)

    private var statusBar: some View {
        HStack {
            Label(TimeFormatter.string(from: game.elapsed), systemImage: "clock")
                .monospacedDigit()
            Spacer()
            if game.hintsUsed > 0 {
                Label("\(game.hintsUsed)", systemImage: "lightbulb.fill")
                    .foregroundStyle(.orange)
            }
        }
        .font(.subheadline)
        .padding(.horizontal)
        .padding(.vertical, 6)
    }

    // MARK: - 보드 컨테이너 (줌/이동)

    private func boardContainer(in available: CGSize) -> some View {
        let maxRowClues = game.puzzle.rowClues.map(\.count).max() ?? 1
        let maxColClues = game.puzzle.colClues.map(\.count).max() ?? 1
        let contentW = CGFloat(game.puzzle.cols + maxRowClues) * baseCell
        let contentH = CGFloat(game.puzzle.rows + maxColClues) * baseCell

        // 화면맞춤 배율(작은 판은 1배 그대로) × 사용자 줌 배율을 셀 크기에 직접 반영.
        let pad: CGFloat = 16
        let fit = max(0.05, min(1, min((available.width - pad) / contentW,
                                       (available.height - pad) / contentH)))
        let cellSize = max(5, baseCell * fit * userScale)

        let composite = boardComposite(cellSize: cellSize,
                                       maxRowClues: maxRowClues, maxColClues: maxColClues)
            .offset(panOffset)

        return ZStack {
            Color(.systemBackground)
            if mode == .move {
                composite.gesture(panGesture)
            } else {
                composite
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .contentShape(Rectangle())
        .simultaneousGesture(magnifyGesture)
    }

    private func boardComposite(cellSize: CGFloat, maxRowClues: Int, maxColClues: Int) -> some View {
        let rowCluesWidth = CGFloat(maxRowClues) * cellSize
        let colCluesHeight = CGFloat(maxColClues) * cellSize
        let boardWidth = CGFloat(game.puzzle.cols) * cellSize
        let boardHeight = CGFloat(game.puzzle.rows) * cellSize

        return VStack(spacing: 0) {
            HStack(spacing: 0) {
                Color.clear.frame(width: rowCluesWidth, height: colCluesHeight)
                ColumnCluesRow(game: game, cellSize: cellSize, height: colCluesHeight)
                    .frame(width: boardWidth, height: colCluesHeight)
            }
            HStack(spacing: 0) {
                RowCluesColumn(game: game, cellSize: cellSize, width: rowCluesWidth)
                    .frame(width: rowCluesWidth, height: boardHeight)
                BoardView(game: game, cellSize: cellSize, paintEnabled: mode == .draw)
            }
        }
    }

    // MARK: - 제스처

    private var magnifyGesture: some Gesture {
        MagnifyGesture()
            .onChanged { value in
                userScale = min(max(lastUserScale * value.magnification, 0.5), 8)
            }
            .onEnded { _ in lastUserScale = userScale }
    }

    private var panGesture: some Gesture {
        DragGesture()
            .onChanged { value in
                panOffset = CGSize(width: lastPan.width + value.translation.width,
                                   height: lastPan.height + value.translation.height)
            }
            .onEnded { _ in lastPan = panOffset }
    }

    private func resetZoom() {
        withAnimation(.easeInOut(duration: 0.2)) {
            userScale = 1
            lastUserScale = 1
            panOffset = .zero
            lastPan = .zero
        }
    }

    // MARK: - 완료 배너

    private var completionBanner: some View {
        VStack(spacing: 12) {
            Image(systemName: "party.popper.fill")
                .font(.system(size: 44))
                .foregroundStyle(.yellow)
            Text("완성!")
                .font(.largeTitle.bold())
            Text(TimeFormatter.string(from: game.elapsed))
                .font(.title2.monospacedDigit())
                .foregroundStyle(.secondary)
        }
        .padding(32)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 20))
        .shadow(radius: 10)
    }
}
