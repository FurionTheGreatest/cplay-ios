enum Refusal: Equatable, Sendable {
    case edge
    case wet(cell: Int)
    case gate(cell: Int, wants: Int)
    case kilnShape(cell: Int, wants: Int)
    case kilnBeads(cell: Int, left: Int)

    var cell: Int? {
        switch self {
        case .edge: nil
        case let .wet(cell), let .gate(cell, _), let .kilnShape(cell, _), let .kilnBeads(cell, _): cell
        }
    }
}

extension Board {
    func nextFacing(after pose: Pose) -> Int {
        (pose.facing + 1) & Board.quarterMask
    }

    func beadsLeft(in pose: Pose) -> Int {
        (allBeads & ~pose.beads).nonzeroBitCount
    }

    func refusal(from pose: Pose, heading: Heading) -> Refusal? {
        guard !isSolved(pose), step(from: pose, heading: heading) == nil else { return nil }
        guard let cell = neighbour(of: pose.cell, heading: heading) else { return .edge }
        if cell == pose.wet { return .wet(cell: cell) }
        switch ground[cell] {
        case .gate:
            return .gate(cell: cell, wants: shape[cell] ?? 0)
        case .kiln:
            let left = beadsLeft(in: pose)
            return left > 0 ? .kilnBeads(cell: cell, left: left) : .kilnShape(cell: cell, wants: shape[cell] ?? 0)
        case .void, .floor, .glaze, .wheel, .dry:
            return .edge
        }
    }
}
