@testable import Cplay
import Testing

@MainActor
@Suite("Board view model")
struct BoardViewModelTests {
    private struct BrokenSolver: Solving {
        func route(on _: Board, from _: Pose) async -> [Heading]? {
            nil
        }

        func dailyBoard(day _: Int) async throws -> Board {
            throw BoardError.malformed
        }
    }

    private let keeper = {
        let keeper = ProgressKeeper(store: MemoryProgressStore())
        LessonKind.allCases.forEach { keeper.learn($0) }
        return keeper
    }()

    private let sound = SilentSound()

    private func model(_ level: Level, solver: any Solving = SolverService(), day: Int = 500) -> BoardViewModel {
        BoardViewModel(level: level, keeper: keeper, solver: solver, sound: sound, clock: FixedDayClock(day: day))
    }

    @Test func newTileTypeOpensALessonThatHoldsTheBoard() async {
        let fresh = ProgressKeeper(store: MemoryProgressStore())
        let model = BoardViewModel(
            level: .shelf(3), keeper: fresh, solver: SolverService(), sound: sound, clock: FixedDayClock(day: 1)
        )
        await model.start()
        #expect(model.lesson?.kind == .kiln)
        model.roll(.right)
        #expect(model.moves == 0)
        model.finishLesson()
        #expect(model.lesson == nil)
        #expect(fresh.progress.learned == ["kiln"])
        model.roll(.right)
        #expect(model.moves == 1)
        let again = BoardViewModel(
            level: .shelf(3), keeper: fresh, solver: SolverService(), sound: sound, clock: FixedDayClock(day: 1)
        )
        await again.start()
        #expect(again.lesson?.kind == .wet)
    }

    @Test func openingAShelfBoardStartsPlay() async {
        let model = model(.shelf(0))
        #expect(model.phase == .forging)
        await model.start()
        #expect(model.phase == .playing)
        #expect(model.board?.par == 3)
        #expect(model.moves == 0)
        #expect(!model.canUndo)
    }

    @Test func solvingAtParWinsThreeStarsAndSavesThem() async {
        let model = model(.shelf(0))
        await model.start()
        for _ in 0 ..< 3 { model.roll(.right) }
        await model.settle()
        #expect(model.phase == .won)
        #expect(model.stars == 3)
        #expect(model.shownStars == 3)
        #expect(model.gotHint)
        #expect(keeper.progress.stars[0] == 3)
        #expect(keeper.progress.bestMoves[0] == 3)
        #expect(model.nextLevel == .shelf(1))
        #expect(sound.played.contains(.fired))
    }

    @Test func refusedMoveKeepsTheLetterAndCountsNothing() async {
        let model = model(.shelf(0))
        await model.start()
        let before = model.turn.id
        model.roll(.up)
        #expect(model.moves == 0)
        #expect(model.pose == model.board?.start)
        #expect(model.turn.id == before + 1)
        #expect(model.turn.moved == false)
        #expect(sound.played.last == .bump)
    }

    @Test func undoRestoresThePreviousPose() async {
        let model = model(.shelf(0))
        await model.start()
        model.roll(.right)
        #expect(model.moves == 1)
        #expect(model.canUndo)
        model.undo()
        #expect(model.moves == 0)
        #expect(model.pose == model.board?.start)
        #expect(model.spin == 0)
        #expect(!model.canUndo)
    }

    @Test func deadEndIsReportedAndUndoRecovers() async {
        let stuck = model(.shelf(0), solver: BrokenSolver())
        await stuck.start()
        stuck.roll(.right)
        await stuck.settle()
        #expect(stuck.phase == .stuck)
        stuck.undo()
        #expect(stuck.phase == .playing)
    }

    @Test func hintPointsAlongTheSolutionAndCostsOne() async {
        let model = model(.shelf(0))
        await model.start()
        #expect(model.canHint)
        model.askHint()
        await model.settle()
        #expect(model.hint == .right)
        #expect(keeper.progress.hints == 2)
        #expect(!model.canHint)
        model.roll(.right)
        #expect(model.hint == nil)
    }

    @Test func pausedBoardIgnoresMoves() async {
        let model = model(.shelf(0))
        await model.start()
        model.pause(true)
        model.roll(.right)
        #expect(model.moves == 0)
        model.pause(false)
        model.roll(.right)
        #expect(model.moves == 1)
    }

    @Test func restartClearsMovesAndHistory() async {
        let model = model(.shelf(0))
        await model.start()
        model.roll(.right)
        model.restart()
        #expect(model.moves == 0)
        #expect(model.phase == .playing)
        #expect(!model.canUndo)
    }

    @Test func replayEndsBackOnTheKiln() async {
        let model = model(.shelf(0))
        await model.start()
        for _ in 0 ..< 3 { model.roll(.right) }
        await model.settle()
        model.replay()
        #expect(model.isReplaying)
        #expect(model.pose == model.board?.start)
        await model.settle()
        #expect(!model.isReplaying)
        #expect(model.pose.cell == model.board?.kiln)
        #expect(model.phase == .won)
    }

    @Test func dailyWinStartsAStreak() async throws {
        let model = model(.daily, day: 20001)
        await model.start()
        let board = try #require(model.board)
        let route = try #require(Solver().solve(board))
        for heading in route { model.roll(heading) }
        await model.settle()
        #expect(model.phase == .won)
        #expect(keeper.progress.dailyDay == 20001)
        #expect(keeper.progress.streak == 1)
        #expect(model.nextLevel == nil)
    }

    @Test func unknownBoardShowsAnError() async {
        let model = model(.shelf(999))
        await model.start()
        #expect(model.phase == .failed)
        #expect(model.board == nil)
    }

    @Test func failingDailyBoardShowsAnError() async {
        let model = model(.daily, solver: BrokenSolver())
        await model.start()
        #expect(model.phase == .failed)
    }
}
