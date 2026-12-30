@testable import Cplay
import Testing

@Suite("Board rules")
struct BoardTests {
    @Test func everyStepTurnsClockwiseInAnyDirection() throws {
        let board = try Board(code: "0|9|ooo/oSo/oou")
        for heading in Heading.allCases {
            #expect(board.step(from: board.start, heading: heading)?.to.facing == 1)
        }
        var pose = board.start
        for heading in [Heading.left, .up, .right, .down] {
            pose = try #require(board.step(from: pose, heading: heading)).to
        }
        #expect(pose.cell == board.start.cell)
        #expect(pose.facing == 0)
    }

    @Test func wetTileBlocksOnlyTheNextStep() throws {
        let board = try Board(code: "0|9|oo/So/ou")
        let right = try #require(board.step(from: board.start, heading: .right)).to
        #expect(board.step(from: right, heading: .left) == nil)
        let upward = try #require(board.step(from: right, heading: .up)).to
        let left = try #require(board.step(from: upward, heading: .left)).to
        #expect(board.step(from: left, heading: .down)?.to.cell == board.start.cell)
    }

    @Test func slidingLeavesTheLastGlazeTileWet() throws {
        let board = try Board(code: "0|9|S~oc")
        let slid = try #require(board.step(from: board.start, heading: .right)).to
        #expect(board.step(from: slid, heading: .left) == nil)
    }

    @Test func gateAdmitsOnlyItsShape() throws {
        let open = try Board(code: "0|2|SNd")
        #expect(open.step(from: open.start, heading: .right) != nil)
        let wrong = try Board(code: "0|2|SCd")
        #expect(wrong.step(from: wrong.start, heading: .right) == nil)
        let hole = try Board(code: "0|2|S.d")
        #expect(hole.step(from: hole.start, heading: .right) == nil)
        let edge = try Board(code: "0|2|Sod")
        #expect(edge.step(from: edge.start, heading: .up) == nil)
    }

    @Test func glazeSlidesWithOneTurnAndStopsAtEdges() throws {
        let open = try Board(code: "0|9|S~~oc")
        let slide = try #require(open.step(from: open.start, heading: .right))
        #expect(slide.to.cell == 3)
        #expect(slide.to.facing == 1)
        #expect(slide.path == [1, 2, 3])
        let edge = try Board(code: "0|9|S~~/ooc")
        #expect(edge.step(from: edge.start, heading: .right)?.to.cell == 2)
    }

    @Test func refusalsNameTheirReason() throws {
        let gated = try Board(code: "0|9|SD/.u")
        #expect(gated.refusal(from: gated.start, heading: .right) == .gate(cell: 1, wants: 2))
        #expect(gated.refusal(from: gated.start, heading: .left) == .edge)
        let beaded = try Board(code: "0|9|*Sn")
        #expect(beaded.refusal(from: beaded.start, heading: .right) == .kilnBeads(cell: 2, left: 1))
        #expect(beaded.refusal(from: beaded.start, heading: .left) == nil)
        let plain = try Board(code: "0|9|oo/So/ou")
        let moved = try #require(plain.step(from: plain.start, heading: .right)).to
        #expect(plain.refusal(from: moved, heading: .left) == .wet(cell: 2))
    }

    @Test func wheelAddsATurn() throws {
        let board = try Board(code: "0|9|S@oc")
        let step = try #require(board.step(from: board.start, heading: .right))
        #expect(step.to.facing == 2)
        #expect(step.spun)
    }

    @Test func dryClayHoldsOnce() throws {
        let board = try Board(code: "0|9|Sxoc")
        let onDry = try #require(board.step(from: board.start, heading: .right)).to
        let off = try #require(board.step(from: onDry, heading: .right))
        #expect(off.crumbled == 1)
        #expect(board.step(from: off.to, heading: .left) == nil)
    }

    @Test func kilnWaitsForBeads() throws {
        let board = try Board(code: "0|9|*Sn")
        #expect(board.step(from: board.start, heading: .right) == nil)
        let bead = try #require(board.step(from: board.start, heading: .left))
        #expect(bead.tookBead)
        #expect(bead.to.beads == 1)
    }

    @Test func solvedBoardAcceptsNoMoreSteps() throws {
        let board = try Board(code: "0|1|Sn")
        let done = try #require(board.step(from: board.start, heading: .right)).to
        #expect(board.isSolved(done))
        #expect(board.step(from: done, heading: .left) == nil)
    }

    @Test func starsFollowPar() throws {
        let board = try Board(code: "0|9|Soou")
        #expect(board.stars(for: 9) == 3)
        #expect(board.stars(for: 12) == 2)
        #expect(board.stars(for: 13) == 1)
    }

    @Test(arguments: ["", "0|3", "9|3|Soou", "0|x|Soou", "0|3|So/o", "0|3|S", "0|3|***S/ooou"])
    func malformedCodeIsRejected(code: String) {
        #expect(throws: BoardError.malformed) { try Board(code: code) }
    }

    @Test func boardWithoutStartOrKilnIsRejected() {
        #expect(throws: BoardError.missingStart) { try Board(code: "0|3|ooou") }
        #expect(throws: BoardError.missingKiln) { try Board(code: "0|3|Sooo") }
    }
}
