@testable import Cplay
import Testing

@Suite("Board narrator")
struct BoardNarratorTests {
    @Test func summaryNamesTheLetter() throws {
        let board = try Board(code: "0|3|Soou")
        #expect(BoardNarrator(board: board, pose: board.start).summary.hasSuffix("C"))
        let turned = try #require(board.step(from: board.start, heading: .right)).to
        #expect(BoardNarrator(board: board, pose: turned).summary.hasSuffix("n"))
    }

    @Test func surroundingsDescribeEveryDirection() throws {
        let board = try Board(code: "0|9|*Sn")
        let text = BoardNarrator(board: board, pose: board.start).surroundings
        #expect(text.contains("Up: edge"))
        #expect(text.contains("Right: kiln for n"))
        #expect(text.contains("Left: clay tile with a bead"))
    }

    @Test func gatesSayWhetherTheNextStepFits() throws {
        let locked = try Board(code: "0|9|SD/.u")
        #expect(BoardNarrator(board: locked, pose: locked.start).surroundings.contains("Right: locked gate"))
        let open = try Board(code: "0|9|SN/.u")
        #expect(BoardNarrator(board: open, pose: open.start).surroundings.contains("Right: unlocked gate"))
        let narrator = BoardNarrator(board: locked, pose: locked.start)
        #expect(narrator.text(for: .gate(cell: 1, wants: 2))?.contains("reversed C") == true)
        #expect(narrator.text(for: .edge) == nil)
    }

    @Test func wetTileIsAnnounced() throws {
        let board = try Board(code: "0|9|oo/So/ou")
        let moved = try #require(board.step(from: board.start, heading: .right)).to
        #expect(BoardNarrator(board: board, pose: moved).surroundings.contains("Left: wet tile"))
    }

    @Test func crumbledClayReadsAsAnEdge() throws {
        let board = try Board(code: "0|3|Sxou")
        let onDry = try #require(board.step(from: board.start, heading: .right)).to
        let past = try #require(board.step(from: onDry, heading: .right)).to
        #expect(BoardNarrator(board: board, pose: past).surroundings.contains("Left: edge"))
    }
}
