@testable import Cplay
import Testing

@Suite("Daily board")
struct DailyTests {
    private static let days = [20000, 20001, 20002, 20003, 20450]

    @Test(arguments: days)
    func dailyBoardIsSolvableAtItsPar(day: Int) throws {
        let solver = Solver()
        let board = try Board(code: LevelForge(solver: solver).dailyCode(day: day))
        #expect(solver.solve(board)?.count == board.par)
        #expect(board.par >= 7)
    }

    @Test func sameDayGivesTheSameBoard() {
        let first = LevelForge(solver: Solver()).dailyCode(day: 20123)
        let second = LevelForge(solver: Solver()).dailyCode(day: 20123)
        #expect(first == second)
    }

    @Test func neighbouringDaysDiffer() {
        let forge = LevelForge(solver: Solver())
        #expect(Set((20100 ..< 20106).map(forge.dailyCode)).count == 6)
    }

    @Test func serviceBuildsTheDailyBoard() async throws {
        let board = try await SolverService().dailyBoard(day: 20001)
        let expected = try Board(code: LevelForge(solver: Solver()).dailyCode(day: 20001))
        #expect(board == expected)
    }
}
