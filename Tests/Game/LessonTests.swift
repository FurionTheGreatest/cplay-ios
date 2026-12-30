@testable import Cplay
import Testing

@MainActor
@Suite("Lessons")
struct LessonTests {
    @Test func everyKindHasALesson() {
        #expect(Lesson.all.map(\.kind) == LessonKind.allCases)
    }

    @Test(arguments: LessonKind.allCases)
    func scriptPlaysOutOnItsBoard(kind: LessonKind) throws {
        let lesson = try #require(Lesson.all.first { $0.kind == kind })
        let board = try Board(code: lesson.code)
        var pose = board.start
        for step in lesson.steps {
            let move = board.step(from: pose, heading: step.heading)
            #expect((move == nil) == step.isRefused)
            if let move { pose = move.to }
        }
        #expect(board.isSolved(pose))
    }

    @Test func guidedModelIgnoresOtherDirections() {
        let model = LessonViewModel(lesson: .gate, sound: SilentSound())
        model.roll(.down)
        #expect(model.index == 0)
        model.roll(.right)
        #expect(model.index == 1)
        #expect(model.flash.isRefusal)
        for heading in [Heading.down, .right, .up, .right] { model.roll(heading) }
        #expect(model.isDone)
    }

    @Test func lessonsFollowWhatTheBoardHolds() throws {
        let plain = try Board(code: Shelves.codes[0])
        #expect(Lesson.next(on: plain, learned: [])?.kind == .kiln)
        #expect(Lesson.next(on: plain, learned: ["kiln"]) == nil)
        let gated = try Board(code: Shelves.codes[3])
        #expect(Lesson.next(on: gated, learned: ["kiln", "wet"])?.kind == .gate)
    }
}
