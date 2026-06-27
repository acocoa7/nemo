import Foundation

/// 번들에 포함된 puzzles.json을 로드해 제공한다.
struct PuzzleLibrary {
    let puzzles: [Puzzle]

    init() {
        guard let url = Bundle.main.url(forResource: "puzzles", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let decoded = try? JSONDecoder().decode([Puzzle].self, from: data) else {
            assertionFailure("puzzles.json 을 로드하지 못했습니다.")
            self.puzzles = []
            return
        }
        self.puzzles = decoded
    }

    /// 크기별로 그룹화 (작은 것부터).
    var groupedBySize: [(size: Int, puzzles: [Puzzle])] {
        let groups = Dictionary(grouping: puzzles) { $0.rows }
        return groups.keys.sorted().map { size in
            (size, groups[size] ?? [])
        }
    }

    /// 난이도별로 그룹화 (쉬움→매우 어려움). 그룹 안에서는 크기→이름 순.
    var groupedByDifficulty: [(difficulty: Int, puzzles: [Puzzle])] {
        let groups = Dictionary(grouping: puzzles) { $0.difficulty }
        return groups.keys.sorted().map { level in
            let sorted = (groups[level] ?? []).sorted {
                $0.rows != $1.rows ? $0.rows < $1.rows
                    : $0.name.localizedStandardCompare($1.name) == .orderedAscending
            }
            return (level, sorted)
        }
    }
}

/// 난이도 등급 표시용 헬퍼.
enum Difficulty {
    static func name(_ level: Int) -> String {
        switch level {
        case 1: return "쉬움"
        case 2: return "보통"
        case 3: return "어려움"
        default: return "매우 어려움"
        }
    }

    static func stars(_ level: Int) -> String {
        String(repeating: "★", count: level) + String(repeating: "☆", count: max(0, 4 - level))
    }
}
