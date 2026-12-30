@testable import Cplay
import Testing

@Suite("Solver and shelves")
struct SolverTests {
    @Test func thereAreFortyDistinctBoards() {
        #expect(Shelves.count == 40)
        #expect(Set(Shelves.codes).count == 40)
        #expect(Shelves.opensAt.count == Shelves.count / Shelves.size)
    }

    @Test(arguments: Shelves.codes.indices)
    func shelfBoardIsSolvableAtItsPar(index: Int) throws {
        let board = try Board(code: Shelves.codes[index])
        #expect(!board.isSolved(board.start))
        #expect(Solver().solve(board)?.count == board.par)
    }

    @Test func solverRouteReallyReachesTheKiln() throws {
        let board = try Board(code: Shelves.codes[39])
        let route = try #require(Solver().solve(board))
        var pose = board.start
        for heading in route {
            pose = try #require(board.step(from: pose, heading: heading)).to
        }
        #expect(board.isSolved(pose))
    }

    @Test func solverReportsDeadEnds() throws {
        let solver = Solver()
        #expect(try solver.solve(Board(code: "0|9|So.c")) == nil)
        #expect(try solver.solve(Board(code: "0|9|Soc")) == nil)
    }

    @Test func solverContinuesFromAnyPose() throws {
        let board = try Board(code: "0|3|Soou")
        let after = try #require(board.step(from: board.start, heading: .right)).to
        #expect(Solver().solve(board, from: after)?.count == 2)
    }
}
