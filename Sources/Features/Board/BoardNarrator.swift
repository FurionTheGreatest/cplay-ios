import Foundation

struct BoardNarrator {
    let board: Board
    let pose: Pose

    static func letterName(_ facing: Int) -> String {
        switch facing & Board.quarterMask {
        case 0: String(localized: "C")
        case 1: String(localized: "n")
        case 2: String(localized: "reversed C")
        default: String(localized: "U")
        }
    }

    var summary: String {
        String(localized: "Clay board. The letter reads \(BoardNarrator.letterName(pose.facing))")
    }

    var surroundings: String {
        Heading.allCases.map { heading in
            "\(BoardNarrator.name(of: heading)): \(describe(board.neighbour(of: pose.cell, heading: heading)))"
        }
        .joined(separator: ". ")
    }

    static func name(of heading: Heading) -> String {
        switch heading {
        case .up: String(localized: "Up")
        case .right: String(localized: "Right")
        case .down: String(localized: "Down")
        case .left: String(localized: "Left")
        }
    }

    private func describe(_ cell: Int?) -> String {
        guard let cell else { return String(localized: "edge") }
        if isGone(cell) { return String(localized: "edge") }
        if cell == pose.wet { return String(localized: "wet tile") }
        let base = ground(cell)
        guard let bead = board.beadAt[cell], pose.beads & (1 << bead) == 0 else { return base }
        return String(localized: "\(base) with a bead")
    }

    private func ground(_ cell: Int) -> String {
        let shape = BoardNarrator.letterName(board.shape[cell] ?? 0)
        return switch board.ground[cell] {
        case .void: String(localized: "edge")
        case .floor: String(localized: "clay tile")
        case .glaze: String(localized: "wet glaze")
        case .wheel: String(localized: "potter's wheel")
        case .dry: String(localized: "dry clay")
        case .gate: gateName(cell, shape: shape)
        case .kiln: String(localized: "kiln for \(shape)")
        }
    }

    func text(for refusal: Refusal) -> String? {
        let next = BoardNarrator.letterName(board.nextFacing(after: pose))
        switch refusal {
        case .edge:
            return nil
        case .wet:
            return String(localized: "That tile is still wet. Step somewhere else first")
        case let .gate(_, wants):
            return String(localized: "This gate wants \(BoardNarrator.letterName(wants)). Your next step makes \(next)")
        case let .kilnShape(_, wants):
            return String(localized: "The kiln wants \(BoardNarrator.letterName(wants)). Your next step makes \(next)")
        case let .kilnBeads(_, left):
            return String(localized: "The kiln is shut until every bead is collected. Beads left: \(left)")
        }
    }

    private func gateName(_ cell: Int, shape: String) -> String {
        if board.shape[cell] == board.nextFacing(after: pose) {
            return String(localized: "unlocked gate for \(shape)")
        }
        return String(localized: "locked gate for \(shape)")
    }

    private func isGone(_ cell: Int) -> Bool {
        board.dryAt[cell].map { pose.gone & (1 << $0) != 0 } ?? false
    }
}
