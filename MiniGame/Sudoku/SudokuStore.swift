import Foundation
import Observation

/// 번들에 포함된 sudoku.json을 로드해 제공한다.
struct SudokuLibrary {
    let puzzles: [SudokuPuzzle]

    init() {
        guard let url = Bundle.main.url(forResource: "sudoku", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let decoded = try? JSONDecoder().decode([SudokuPuzzle].self, from: data) else {
            assertionFailure("sudoku.json 을 로드하지 못했습니다.")
            self.puzzles = []
            return
        }
        self.puzzles = decoded
    }

    /// 난이도별로 그룹화 (쉬움→매우 어려움). 그룹 안에서는 이름 순.
    var groupedByDifficulty: [(difficulty: Int, puzzles: [SudokuPuzzle])] {
        let groups = Dictionary(grouping: puzzles) { $0.difficulty }
        return groups.keys.sorted().map { level in
            let sorted = (groups[level] ?? []).sorted {
                $0.name.localizedStandardCompare($1.name) == .orderedAscending
            }
            return (level, sorted)
        }
    }
}

/// 스도쿠 진행 상태(값+메모+경과)와 완료 기록(베스트 타임)을 영속화한다.
/// 저장 위치: Documents/sudoku_progress.json
@Observable
final class SudokuProgressStore {
    struct Progress: Codable {
        var values: [[Int]]
        var notes: [[[Int]]]   // 각 칸의 메모 숫자 목록
        var elapsed: TimeInterval
    }

    struct Record: Codable {
        var bestTime: TimeInterval
    }

    private struct SavedData: Codable {
        var progress: [String: Progress] = [:]
        var records: [String: Record] = [:]
    }

    private var data = SavedData()

    private var fileURL: URL {
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        return docs.appendingPathComponent("sudoku_progress.json")
    }

    init() { load() }

    // MARK: - 진행 상태

    func loadProgress(for id: String) -> Progress? {
        data.progress[id]
    }

    func saveProgress(for id: String, values: [[Int]], notes: [[[Int]]], elapsed: TimeInterval) {
        data.progress[id] = Progress(values: values, notes: notes, elapsed: elapsed)
        persist()
    }

    // MARK: - 완료 기록

    func isCompleted(_ id: String) -> Bool { data.records[id] != nil }

    func bestTime(for id: String) -> TimeInterval? { data.records[id]?.bestTime }

    func completedCount(in puzzles: [SudokuPuzzle]) -> Int {
        puzzles.filter { isCompleted($0.id) }.count
    }

    func recordCompletion(for id: String, time: TimeInterval) {
        if let existing = data.records[id] {
            if time < existing.bestTime {
                data.records[id] = Record(bestTime: time)
            }
        } else {
            data.records[id] = Record(bestTime: time)
        }
        data.progress[id] = nil
        persist()
    }

    // MARK: - 영속화

    private func load() {
        guard let raw = try? Data(contentsOf: fileURL),
              let decoded = try? JSONDecoder().decode(SavedData.self, from: raw) else { return }
        data = decoded
    }

    private func persist() {
        guard let encoded = try? JSONEncoder().encode(data) else { return }
        try? encoded.write(to: fileURL, options: .atomic)
    }
}
