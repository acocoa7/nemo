import SwiftUI

@main
struct MiniGameApp: App {
    @State private var nonogramLibrary = PuzzleLibrary()
    @State private var nonogramStore = ProgressStore()
    @State private var sudokuLibrary = SudokuLibrary()
    @State private var sudokuStore = SudokuProgressStore()

    var body: some Scene {
        WindowGroup {
            HomeView(nonogramLibrary: nonogramLibrary,
                     nonogramStore: nonogramStore,
                     sudokuLibrary: sudokuLibrary,
                     sudokuStore: sudokuStore)
        }
    }
}
