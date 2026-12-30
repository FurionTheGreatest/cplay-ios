struct Board: Equatable, Sendable {
    static let quarterMask = 3

    let cols: Int
    let rows: Int
    let ground: [Ground]
    let shape: [Int?]
    let beadAt: [Int?]
    let dryAt: [Int?]
    let start: Pose
    let kiln: Int
    let par: Int
    let allBeads: Int

    func isSolved(_ pose: Pose) -> Bool {
        pose.cell == kiln
    }

    func neighbour(of cell: Int, heading: Heading) -> Int? {
        let column = cell % cols + heading.deltaX
        let row = cell / cols + heading.deltaY
        guard (0 ..< cols).contains(column), (0 ..< rows).contains(row) else { return nil }
        return row * cols + column
    }

    func admits(cell: Int, facing: Int, beads: Int, gone: Int) -> Bool {
        switch ground[cell] {
        case .void:
            false
        case .dry:
            dryAt[cell].map { gone & (1 << $0) == 0 } ?? true
        case .gate:
            shape[cell] == facing
        case .kiln:
            shape[cell] == facing && beads == allBeads
        case .floor, .glaze, .wheel:
            true
        }
    }

    func step(from pose: Pose, heading: Heading) -> Step? {
        guard !isSolved(pose), var cell = neighbour(of: pose.cell, heading: heading) else { return nil }
        var facing = (pose.facing + 1) & Board.quarterMask
        guard cell != pose.wet, admits(cell: cell, facing: facing, beads: pose.beads, gone: pose.gone) else {
            return nil
        }
        var path = [cell]
        while ground[cell] == .glaze,
              let next = neighbour(of: cell, heading: heading),
              admits(cell: next, facing: facing, beads: pose.beads, gone: pose.gone) {
            cell = next
            path.append(cell)
        }
        let spun = ground[cell] == .wheel
        if spun { facing = (facing + 1) & Board.quarterMask }
        var beads = pose.beads
        if let bead = beadAt[cell] { beads |= 1 << bead }
        var gone = pose.gone
        var crumbled: Int?
        if ground[pose.cell] == .dry, let dry = dryAt[pose.cell] {
            crumbled = pose.cell
            gone |= 1 << dry
        }
        let wet = path.count > 1 ? path[path.count - 2] : pose.cell
        return Step(
            from: pose,
            to: Pose(cell: cell, facing: facing, beads: beads, gone: gone, wet: wet),
            path: path,
            spun: spun,
            tookBead: beads != pose.beads,
            crumbled: crumbled
        )
    }

    func stars(for moves: Int) -> Int {
        if moves <= par { return 3 }
        return moves <= par + max(2, par / 3) ? 2 : 1
    }
}
