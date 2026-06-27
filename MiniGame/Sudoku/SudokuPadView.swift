import SwiftUI

/// 숫자 패드: 1~9 입력, 지우기, 메모 토글, 힌트.
struct SudokuPadView: View {
    @Bindable var game: SudokuGame

    var body: some View {
        VStack(spacing: 10) {
            // 1~9 숫자 버튼 (남은 개수 표시)
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 9), spacing: 8) {
                ForEach(1...9, id: \.self) { n in
                    Button { game.input(n) } label: {
                        Text("\(n)")
                            .font(.title2.monospacedDigit())
                            .frame(maxWidth: .infinity, minHeight: 40)
                            .background(Color(uiColor: .systemGray6),
                                        in: RoundedRectangle(cornerRadius: 8))
                    }
                    .buttonStyle(.plain)
                    .disabled(remaining(n) == 0)
                    .opacity(remaining(n) == 0 ? 0.3 : 1)
                }
            }

            // 보조 도구
            HStack(spacing: 10) {
                toolButton("지우기", "eraser", active: false) { game.erase() }
                toolButton("메모", "pencil", active: game.noteMode) { game.noteMode.toggle() }
                toolButton("힌트", "lightbulb", active: false) { game.hint() }
            }
        }
        .padding(.horizontal)
        .padding(.bottom, 8)
    }

    /// 보드에 아직 안 놓인 숫자 개수(9개 다 놓이면 0).
    private func remaining(_ n: Int) -> Int {
        var count = 0
        for r in 0..<9 { for c in 0..<9 where game.values[r][c] == n { count += 1 } }
        return max(0, 9 - count)
    }

    private func toolButton(_ title: String, _ icon: String, active: Bool,
                            _ action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 2) {
                Image(systemName: icon).font(.title3)
                Text(title).font(.caption2)
            }
            .frame(maxWidth: .infinity, minHeight: 44)
            .background(active ? Color.accentColor.opacity(0.2) : Color(uiColor: .systemGray6),
                        in: RoundedRectangle(cornerRadius: 8))
            .foregroundStyle(active ? Color.accentColor : .primary)
        }
        .buttonStyle(.plain)
    }
}
