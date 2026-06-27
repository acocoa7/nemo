# MiniGame — 미니게임 (네모네모 로직 + 스도쿠)

SwiftUI로 만든 iOS 미니게임 허브 앱. 홈 카드에서 게임을 골라 플레이한다.

## 저장소
- GitHub: https://github.com/acocoa7/MiniGame (기본 브랜치: `main`)

```bash
git clone https://github.com/acocoa7/MiniGame.git
cd MiniGame
```

## 게임
**네모네모 로직 (노노그램/피크로스)** — 내장 퍼즐 220개(5×5~25×25)
- 칠하기 / X 표시 / 지우기 (탭 + 드래그 연속 칠하기), 단서 자동 흐리게
- 오답 체크·힌트·리셋, 핀치 줌 + 이동(그리기/이동 모드)

**스도쿠** — 내장 퍼즐 200개(난이도별 50개, 유일해 보장)
- 숫자 입력, 메모(연필), 지우기, 힌트
- 행/열/3×3 중복(충돌) 빨강 표시, 선택·같은 숫자 강조

**공통**: 난이도 4등급(쉬움/보통/어려움/매우 어려움) 분류, 등급별 완료 수,
타이머·진행 자동 저장(이어하기)·베스트 타임, 다크모드 자동 대응.

## 프로젝트 구조
```
MiniGame/
  MiniGameApp.swift            진입점 → HomeView
  App/AppRoute.swift       화면 전환 라우트(단일 NavigationStack)
  Home/HomeView.swift      미니게임 카드 그리드
  Models/ Store/ Views/    네모 게임 (Puzzle/GameState, PuzzleLibrary/ProgressStore, Board/Clue/...)
  Sudoku/                  스도쿠 게임 (SudokuPuzzle/Game/Store + 뷰)
  Resources/               puzzles.json(네모) · sudoku.json(스도쿠)
  Assets.xcassets/         AppIcon · AccentColor
tools/                     genpuzzles.py(네모) · gensudoku.py(스도쿠) 오프라인 생성기
```

## 실행 방법

### Xcode에서 (권장)
```
open MiniGame.xcodeproj
```
열고 ⌘R 로 실행.

### 명령줄에서
이 머신은 `xcode-select`가 CommandLineTools를 가리키므로 `DEVELOPER_DIR`로 전체 Xcode를 지정한다.
(영구 전환하려면: `sudo xcode-select -s /Applications/Xcode.app/Contents/Developer`)

```bash
export DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer
xcodebuild -project MiniGame.xcodeproj -scheme MiniGame \
  -destination 'platform=iOS Simulator,name=iPhone 17' \
  -derivedDataPath build CODE_SIGNING_ALLOWED=NO build

xcrun simctl boot "iPhone 17"
xcrun simctl install booted build/Build/Products/Debug-iphonesimulator/MiniGame.app
xcrun simctl launch booted com.kong.minigame
```

## 퍼즐 / 난이도
- 목록은 **난이도 4등급**(쉬움/보통/어려움/매우 어려움)으로 그룹화된다. 각 항목에 크기와 번호 표시.
- 난이도는 생성 시 **라인 솔버 패스 수 + 크기**로 점수화해 4분위로 등급을 매긴다(`difficulty` 필드 1~4).
- 퍼즐은 `tools/genpuzzles.py`가 생성한다(유일해·논리풀이 보장). 개수/밀도는 스크립트 상단 상수로 조정 후
  `python3 tools/genpuzzles.py` 재실행 → `MiniGame/Resources/puzzles.json` 갱신.

## 새 퍼즐 직접 추가
`MiniGame/Resources/puzzles.json` 에 `{id, name, rows, cols, difficulty, solution}` 항목 추가.
`solution`은 0/1 2차원 배열(칠할 칸 = 1). 행/열 단서는 앱에서 자동 계산된다.

## 향후 확장 아이디어
- 랜덤 퍼즐 생성, 이미지 → 퍼즐 변환
- 실수 제한 모드, 색 네모(컬러 노노그램)
- App Store 배포용 아이콘/스크린샷
