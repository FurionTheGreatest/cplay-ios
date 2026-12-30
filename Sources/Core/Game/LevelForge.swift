struct LevelForge {
    private static let dailyTries = 260
    private static let dailySeedFactor: Int64 = 7919
    private static let dailySeedOffset: Int64 = 67
    private static let fallbackFirst = 10
    private static let fallbackSpan = 30

    let solver: Solver

    func dailyCode(day: Int) -> String {
        let recipe = Recipe.daily[LevelForge.wrap(day, Recipe.daily.count)]
        let seed = UInt64(bitPattern: Int64(day) &* LevelForge.dailySeedFactor &+ LevelForge.dailySeedOffset)
        return forge(seed: seed, recipe: recipe, tries: LevelForge.dailyTries)
            ?? Shelves.codes[LevelForge.fallbackFirst + LevelForge.wrap(day, LevelForge.fallbackSpan)]
    }

    func forge(seed: UInt64, recipe: Recipe, tries: Int) -> String? {
        var random = SeededRandom(seed: seed)
        var best: String?
        var bestScore = Int.min
        for _ in 0 ..< tries {
            guard let body = shape(using: &random, recipe: recipe) else { continue }
            let facing = Int.random(in: 0 ... Board.quarterMask, using: &random)
            guard let board = try? Board(code: "\(facing)|0|\(body)"),
                  let route = solver.solve(board),
                  recipe.par.contains(route.count)
            else { continue }
            let score = grade(board, route: route)
            if score > bestScore {
                bestScore = score
                best = "\(facing)|\(route.count)|\(body)"
            }
        }
        return best
    }

    private static func wrap(_ value: Int, _ modulus: Int) -> Int {
        ((value % modulus) + modulus) % modulus
    }

    private func grade(_ board: Board, route: [Heading]) -> Int {
        var used = Set<Int>()
        var pose = board.start
        for heading in route {
            guard let step = board.step(from: pose, heading: heading) else { break }
            used.formUnion(step.path)
            pose = step.to
        }
        var score = route.count
        for cell in board.ground.indices {
            switch board.ground[cell] {
            case .gate: score += used.contains(cell) ? 5 : -4
            case .glaze, .wheel, .dry: score += used.contains(cell) ? 4 : -2
            case .void, .floor, .kiln: break
            }
        }
        let apart = abs(board.start.cell % board.cols - board.kiln % board.cols)
            + abs(board.start.cell / board.cols - board.kiln / board.cols)
        return score + route.count - apart
    }

    private func shape(using random: inout SeededRandom, recipe: Recipe) -> String? {
        let total = recipe.cols * recipe.rows
        var cells = [Character](repeating: Board.floorMark, count: total)
        var holes = recipe.holes
        for cell in (0 ..< total).shuffled(using: &random) {
            if holes == 0 { break }
            cells[cell] = "."
            if isConnected(cells, cols: recipe.cols) { holes -= 1 } else { cells[cell] = Board.floorMark }
        }
        var free = cells.indices.filter { cells[$0] == Board.floorMark }.shuffled(using: &random)
        let needed = recipe.placements.reduce(0) { $0 + $1.count }
        guard free.count >= needed + 2 else { return nil }
        for placement in recipe.placements {
            for _ in 0 ..< placement.count {
                guard let cell = free.popLast() else { return nil }
                cells[cell] = placement.marks[Int.random(in: 0 ..< placement.marks.count, using: &random)]
            }
        }
        return stride(from: 0, to: total, by: recipe.cols)
            .map { String(cells[$0 ..< $0 + recipe.cols]) }
            .joined(separator: "/")
    }

    private func isConnected(_ cells: [Character], cols: Int) -> Bool {
        guard let first = cells.firstIndex(where: { $0 != "." }) else { return false }
        var reached = [Bool](repeating: false, count: cells.count)
        var stack = [first]
        reached[first] = true
        var count = 0
        while let cell = stack.popLast() {
            count += 1
            let column = cell % cols
            let around = [cell - cols, cell + cols, column > 0 ? cell - 1 : -1, column < cols - 1 ? cell + 1 : -1]
            for next in around where cells.indices.contains(next) && !reached[next] && cells[next] != "." {
                reached[next] = true
                stack.append(next)
            }
        }
        return count == cells.count { $0 != "." }
    }
}
