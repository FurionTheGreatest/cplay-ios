protocol Solving: Sendable {
    func route(on board: Board, from pose: Pose) async -> [Heading]?
    func dailyBoard(day: Int) async throws -> Board
}

actor SolverService: Solving {
    private let solver = Solver()

    func route(on board: Board, from pose: Pose) -> [Heading]? {
        solver.solve(board, from: pose)
    }

    func dailyBoard(day: Int) throws -> Board {
        try Board(code: LevelForge(solver: solver).dailyCode(day: day))
    }
}
