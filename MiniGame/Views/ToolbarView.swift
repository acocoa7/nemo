import SwiftUI

/// 게임 하단 도구 모음: 칠하기/X 모드, 그리기/이동, 줌 리셋, 체크/힌트/리셋.
struct ToolbarView: View {
    @Bindable var game: GameState
    @Binding var mode: BoardMode
    var onResetZoom: () -> Void

    var body: some View {
        HStack(spacing: 10) {
            // 칠하기 / X 모드 토글
            Picker("도구", selection: $game.tool) {
                Image(systemName: "square.fill").tag(Tool.fill)
                Image(systemName: "xmark").tag(Tool.mark)
            }
            .pickerStyle(.segmented)
            .frame(width: 96)

            // 그리기 / 이동 모드 토글
            Picker("조작", selection: $mode) {
                Image(systemName: "pencil").tag(BoardMode.draw)
                Image(systemName: "hand.draw").tag(BoardMode.move)
            }
            .pickerStyle(.segmented)
            .frame(width: 96)

            Spacer()

            Button(action: onResetZoom) {
                Label("줌 리셋", systemImage: "arrow.up.left.and.down.right.magnifyingglass")
            }

            Button {
                game.checkMistakes()
            } label: {
                Label("체크", systemImage: "checkmark.seal")
            }

            Button {
                game.hint()
            } label: {
                Label("힌트", systemImage: "lightbulb")
            }

            Button(role: .destructive) {
                game.reset()
            } label: {
                Label("리셋", systemImage: "arrow.counterclockwise")
            }
        }
        .labelStyle(.iconOnly)
        .font(.title3)
        .padding(.horizontal)
        .padding(.vertical, 8)
    }
}
