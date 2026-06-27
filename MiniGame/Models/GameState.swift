import Foundation
import Observation

/// 툴바에서 선택하는 입력 모드.
enum Tool {
    case fill   // 칠하기
    case mark   // X 표시
}

/// 한 퍼즐의 진행 상태를 관리. 셀이 바뀔 때마다 ProgressStore에 자동 저장한다.
@Observable
final class GameState {
    let puzzle: Puzzle
    private let store: ProgressStore

    var grid: [[CellState]]
    var tool: Tool = .fill
    /// 경과 시간(초). 타이머가 1초마다 증가시킨다.
    var elapsed: TimeInterval
    private(set) var isComplete: Bool = false
    /// 오답 체크 시 잘못 칠한 칸들 (일시 강조용).
    var mistakes: Set<Cell> = []
    private(set) var hintsUsed: Int = 0

    init(puzzle: Puzzle, store: ProgressStore) {
        self.puzzle = puzzle
        self.store = store
        if let saved = store.loadProgress(for: puzzle.id),
           saved.grid.count == puzzle.rows {
            self.grid = saved.grid.map { $0.map { CellState(rawValue: $0) ?? .empty } }
            self.elapsed = saved.elapsed
        } else {
            self.grid = Array(
                repeating: Array(repeating: CellState.empty, count: puzzle.cols),
                count: puzzle.rows
            )
            self.elapsed = 0
        }
        self.isComplete = puzzle.isSolved(by: grid)
    }

    // MARK: - 입력

    /// 드래그/탭의 시작 칸: 목표 상태를 강제로 적용 (반대 종류도 덮어쓸 수 있음).
    func beginStroke(row: Int, col: Int, to state: CellState) {
        guard !isComplete else { return }
        guard grid[row][col] != state else { return }
        setCell(row: row, col: col, to: state)
    }

    /// 드래그로 이어지는 칸: 같은 종류만 토글한다 (반대 종류 보존).
    /// - adding: true면 빈 칸만 activeType으로, false면 activeType 칸만 비운다.
    func continueStroke(row: Int, col: Int, activeType: CellState, adding: Bool) {
        guard !isComplete else { return }
        let current = grid[row][col]
        if adding {
            if current == .empty { setCell(row: row, col: col, to: activeType) }
        } else {
            if current == activeType { setCell(row: row, col: col, to: .empty) }
        }
    }

    private func setCell(row: Int, col: Int, to state: CellState) {
        grid[row][col] = state
        mistakes.remove(Cell(row: row, col: col))
        evaluateCompletion()
        persist()
    }

    // MARK: - 도움 기능

    /// 정답과 어긋난 칸(칠하면 안 되는데 칠한 칸)을 찾아 강조한다.
    func checkMistakes() {
        var found: Set<Cell> = []
        for r in 0..<puzzle.rows {
            for c in 0..<puzzle.cols where grid[r][c].isFilled {
                if !puzzle.isSolutionFilled(row: r, col: c) {
                    found.insert(Cell(row: r, col: c))
                }
            }
        }
        mistakes = found
    }

    /// 아직 안 칠한 정답 칸 하나를 자동으로 채운다.
    func hint() {
        guard !isComplete else { return }
        for r in 0..<puzzle.rows {
            for c in 0..<puzzle.cols {
                if puzzle.isSolutionFilled(row: r, col: c) && !grid[r][c].isFilled {
                    hintsUsed += 1
                    setCell(row: r, col: c, to: .filled)
                    return
                }
            }
        }
    }

    func reset() {
        grid = Array(
            repeating: Array(repeating: CellState.empty, count: puzzle.cols),
            count: puzzle.rows
        )
        elapsed = 0
        hintsUsed = 0
        mistakes = []
        isComplete = false
        persist()
    }

    // MARK: - 타이머

    func tick() {
        guard !isComplete else { return }
        elapsed += 1
        persist()
    }

    // MARK: - 라인 완성 여부 (단서 흐리게 표시용)

    /// 그 줄의 칠한 칸 묶음이 단서 숫자와 맞으면 true (정답 위치와 무관 — 단서 누설 방지).
    func isRowComplete(_ row: Int) -> Bool {
        let line = grid[row].map { $0.isFilled ? 1 : 0 }
        return Puzzle.clues(for: line) == puzzle.rowClues[row]
    }

    func isColComplete(_ col: Int) -> Bool {
        let line = (0..<puzzle.rows).map { grid[$0][col].isFilled ? 1 : 0 }
        return Puzzle.clues(for: line) == puzzle.colClues[col]
    }

    // MARK: - 내부

    private func evaluateCompletion() {
        if puzzle.isSolved(by: grid) {
            isComplete = true
            mistakes = []
            store.recordCompletion(for: puzzle.id, time: elapsed)
        } else {
            isComplete = false
        }
    }

    private func persist() {
        let raw = grid.map { $0.map { $0.rawValue } }
        store.saveProgress(for: puzzle.id, grid: raw, elapsed: elapsed)
    }
}
