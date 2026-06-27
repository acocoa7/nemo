import Foundation
import Observation

/// 한 스도쿠 퍼즐의 진행 상태. 셀이 바뀔 때마다 SudokuProgressStore에 자동 저장한다.
/// 좌표는 네모와 공유하는 `Cell`(row, col)을 사용한다.
@Observable
final class SudokuGame {
    let puzzle: SudokuPuzzle
    private let store: SudokuProgressStore

    var values: [[Int]]              // 0 = 빈칸
    var notes: [[Set<Int>]]          // 칸별 메모 숫자
    let given: [[Bool]]              // 주어진 단서 칸 여부
    var selected: Cell?
    var noteMode = false
    var elapsed: TimeInterval
    private(set) var isComplete = false
    private(set) var conflicts: Set<Cell> = []
    private(set) var hintsUsed = 0

    init(puzzle: SudokuPuzzle, store: SudokuProgressStore) {
        self.puzzle = puzzle
        self.store = store
        self.given = puzzle.givens.map { $0.map { $0 != 0 } }

        if let saved = store.loadProgress(for: puzzle.id), saved.values.count == 9 {
            self.values = saved.values
            self.notes = saved.notes.map { row in row.map { Set($0) } }
            self.elapsed = saved.elapsed
        } else {
            self.values = puzzle.givens
            self.notes = Array(repeating: Array(repeating: Set<Int>(), count: 9), count: 9)
            self.elapsed = 0
        }
        recomputeConflicts()
        self.isComplete = (values == puzzle.solution)
    }

    // MARK: - 입력

    func select(row: Int, col: Int) {
        selected = Cell(row: row, col: col)
    }

    /// 숫자 입력. 노트모드면 메모 토글, 아니면 값 입력(같은 값 누르면 지움). 주어진 칸은 불가.
    func input(_ n: Int) {
        guard !isComplete, let cell = selected, !given[cell.row][cell.col] else { return }
        if noteMode {
            if values[cell.row][cell.col] != 0 { return }
            if notes[cell.row][cell.col].contains(n) {
                notes[cell.row][cell.col].remove(n)
            } else {
                notes[cell.row][cell.col].insert(n)
            }
        } else {
            values[cell.row][cell.col] = (values[cell.row][cell.col] == n) ? 0 : n
            notes[cell.row][cell.col].removeAll()
            recomputeConflicts()
            evaluateCompletion()
        }
        persist()
    }

    func erase() {
        guard !isComplete, let cell = selected, !given[cell.row][cell.col] else { return }
        values[cell.row][cell.col] = 0
        notes[cell.row][cell.col].removeAll()
        recomputeConflicts()
        persist()
    }

    /// 선택한 빈칸(없으면 아무 빈칸) 하나를 정답으로 채운다.
    func hint() {
        guard !isComplete else { return }
        let target = emptyHintTarget()
        guard let cell = target else { return }
        values[cell.row][cell.col] = puzzle.solution[cell.row][cell.col]
        notes[cell.row][cell.col].removeAll()
        hintsUsed += 1
        recomputeConflicts()
        evaluateCompletion()
        persist()
    }

    private func emptyHintTarget() -> Cell? {
        if let s = selected, !given[s.row][s.col], values[s.row][s.col] == 0 {
            return s
        }
        for r in 0..<9 {
            for c in 0..<9 where !given[r][c] && values[r][c] == 0 {
                return Cell(row: r, col: c)
            }
        }
        return nil
    }

    func reset() {
        values = puzzle.givens
        notes = Array(repeating: Array(repeating: Set<Int>(), count: 9), count: 9)
        elapsed = 0
        hintsUsed = 0
        conflicts = []
        isComplete = false
        selected = nil
        persist()
    }

    func tick() {
        guard !isComplete else { return }
        elapsed += 1
        persist()
    }

    // MARK: - 충돌(중복) 계산

    func recomputeConflicts() {
        var found: Set<Cell> = []
        // 행
        for r in 0..<9 { addDuplicates(in: (0..<9).map { Cell(row: r, col: $0) }, into: &found) }
        // 열
        for c in 0..<9 { addDuplicates(in: (0..<9).map { Cell(row: $0, col: c) }, into: &found) }
        // 3×3 박스
        for br in 0..<3 {
            for bc in 0..<3 {
                var cells: [Cell] = []
                for r in 0..<3 { for c in 0..<3 {
                    cells.append(Cell(row: br * 3 + r, col: bc * 3 + c))
                } }
                addDuplicates(in: cells, into: &found)
            }
        }
        conflicts = found
    }

    private func addDuplicates(in cells: [Cell], into found: inout Set<Cell>) {
        var seen: [Int: Cell] = [:]
        for cell in cells {
            let v = values[cell.row][cell.col]
            guard v != 0 else { continue }
            if let prev = seen[v] {
                found.insert(prev)
                found.insert(cell)
            } else {
                seen[v] = cell
            }
        }
    }

    // MARK: - 내부

    private func evaluateCompletion() {
        if values == puzzle.solution {
            isComplete = true
            conflicts = []
            store.recordCompletion(for: puzzle.id, time: elapsed)
        } else {
            isComplete = false
        }
    }

    private func persist() {
        let rawNotes = notes.map { row in row.map { $0.sorted() } }
        store.saveProgress(for: puzzle.id, values: values, notes: rawNotes, elapsed: elapsed)
    }
}
