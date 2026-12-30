import Foundation

enum BoardError: LocalizedError, Equatable {
    case malformed
    case missingStart
    case missingKiln

    var errorDescription: String? {
        switch self {
        case .malformed: String(localized: "This board could not be read.")
        case .missingStart: String(localized: "This board has no starting tile.")
        case .missingKiln: String(localized: "This board has no kiln.")
        }
    }
}

extension Board {
    static let floorMark: Character = "o"
    static let beadMark: Character = "*"
    static let dryMark: Character = "x"
    static let startMark: Character = "S"
    static let gateMarks: [Character] = Array("CNDU")
    static let kilnMarks: [Character] = Array("cndu")
    static let maxCells = 64
    static let maxBeads = 2
    static let maxDry = 5

    init(code: String) throws {
        let parts = code.split(separator: "|", omittingEmptySubsequences: false)
        guard parts.count == 3, let facing = Int(parts[0]), let par = Int(parts[1]),
              (0 ... Board.quarterMask).contains(facing)
        else { throw BoardError.malformed }
        let lines = parts[2].split(separator: "/")
        let marks = Array(lines.joined())
        guard let cols = lines.first?.count, cols > 1, lines.allSatisfy({ $0.count == cols }),
              marks.count <= Board.maxCells
        else { throw BoardError.malformed }
        let beadAt = Board.numbered(marks, mark: Board.beadMark)
        let dryAt = Board.numbered(marks, mark: Board.dryMark)
        let beadCount = beadAt.count { $0 != nil }
        guard beadCount <= Board.maxBeads, dryAt.count(where: { $0 != nil }) <= Board.maxDry else {
            throw BoardError.malformed
        }
        let ground = marks.map(Board.ground)
        guard let startCell = marks.firstIndex(of: Board.startMark) else { throw BoardError.missingStart }
        guard let kiln = ground.firstIndex(of: .kiln) else { throw BoardError.missingKiln }
        self.init(
            cols: cols,
            rows: lines.count,
            ground: ground,
            shape: marks.map { Board.gateMarks.firstIndex(of: $0) ?? Board.kilnMarks.firstIndex(of: $0) },
            beadAt: beadAt,
            dryAt: dryAt,
            start: Pose(cell: startCell, facing: facing),
            kiln: kiln,
            par: par,
            allBeads: (1 << beadCount) - 1
        )
    }

    private static func numbered(_ marks: [Character], mark: Character) -> [Int?] {
        var count = 0
        return marks.map { candidate in
            guard candidate == mark else { return nil }
            count += 1
            return count - 1
        }
    }

    private static func ground(for mark: Character) -> Ground {
        switch mark {
        case ".": .void
        case "~": .glaze
        case "@": .wheel
        case Board.dryMark: .dry
        case _ where Board.gateMarks.contains(mark): .gate
        case _ where Board.kilnMarks.contains(mark): .kiln
        default: .floor
        }
    }
}
