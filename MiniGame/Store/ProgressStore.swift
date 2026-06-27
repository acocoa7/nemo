import Foundation
import Observation

/// 퍼즐별 진행 상태(미완성 grid + 경과 시간)와 완료 기록(베스트 타임)을 영속화한다.
/// 저장 위치: Documents/progress.json
@Observable
final class ProgressStore {
    struct Progress: Codable {
        var grid: [[Int]]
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
        return docs.appendingPathComponent("progress.json")
    }

    init() {
        load()
    }

    // MARK: - 진행 상태

    func loadProgress(for id: String) -> Progress? {
        data.progress[id]
    }

    func saveProgress(for id: String, grid: [[Int]], elapsed: TimeInterval) {
        data.progress[id] = Progress(grid: grid, elapsed: elapsed)
        persist()
    }

    // MARK: - 완료 기록

    func isCompleted(_ id: String) -> Bool {
        data.records[id] != nil
    }

    func bestTime(for id: String) -> TimeInterval? {
        data.records[id]?.bestTime
    }

    func recordCompletion(for id: String, time: TimeInterval) {
        if let existing = data.records[id] {
            if time < existing.bestTime {
                data.records[id] = Record(bestTime: time)
            }
        } else {
            data.records[id] = Record(bestTime: time)
        }
        // 완료 후에는 미완성 진행 데이터 제거 (다음에 새로 시작).
        data.progress[id] = nil
        persist()
    }

    // MARK: - 영속화

    private func load() {
        guard let raw = try? Data(contentsOf: fileURL),
              let decoded = try? JSONDecoder().decode(SavedData.self, from: raw) else {
            return
        }
        data = decoded
    }

    private func persist() {
        guard let encoded = try? JSONEncoder().encode(data) else { return }
        try? encoded.write(to: fileURL, options: .atomic)
    }
}
