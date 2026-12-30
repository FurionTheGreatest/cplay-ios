final class Solver {
    private static let stateBits = 18

    private var seen = [Int](repeating: 0, count: 1 << Solver.stateBits)
    private var stamp = 0

    func solve(_ board: Board, from origin: Pose? = nil) -> [Heading]? {
        let first = origin ?? board.start
        if board.isSolved(first) { return [] }
        stamp += 1
        var poses = [first]
        var parent = [-1]
        var via = [Heading.up]
        seen[first.packed] = stamp
        var head = 0
        while head < poses.count {
            let pose = poses[head]
            for heading in Heading.allCases {
                guard let next = board.step(from: pose, heading: heading)?.to else { continue }
                let key = next.packed
                if seen[key] == stamp { continue }
                seen[key] = stamp
                poses.append(next)
                parent.append(head)
                via.append(heading)
                if board.isSolved(next) { return trace(parent: parent, via: via) }
            }
            head += 1
        }
        return nil
    }

    private func trace(parent: [Int], via: [Heading]) -> [Heading] {
        var route: [Heading] = []
        var index = via.count - 1
        while index > 0 {
            route.append(via[index])
            index = parent[index]
        }
        return route.reversed()
    }
}
