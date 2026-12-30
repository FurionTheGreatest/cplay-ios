import Observation

@MainActor
@Observable
final class LessonViewModel {
    let lesson: Lesson
    let board: Board?
    private(set) var pose = Pose(cell: 0, facing: 0)
    private(set) var spin = 0
    private(set) var turn = Turn()
    private(set) var flash = Flash()
    private(set) var index = 0

    @ObservationIgnored private let sound: any SoundPlaying

    init(lesson: Lesson, sound: any SoundPlaying) {
        self.lesson = lesson
        self.sound = sound
        board = try? Board(code: lesson.code)
        if let board {
            pose = board.start
            spin = board.start.facing
        }
    }

    var step: LessonStep? {
        lesson.steps.indices.contains(index) ? lesson.steps[index] : nil
    }

    var isDone: Bool { board == nil || step == nil }

    func roll(_ heading: Heading) {
        guard let board, let step, heading == step.heading else {
            refuse(heading)
            return
        }
        guard !step.isRefused, let move = board.step(from: pose, heading: heading) else {
            if let cell = board.neighbour(of: pose.cell, heading: heading) {
                flash = Flash(id: flash.id + 1, cell: cell, isRefusal: true)
            }
            refuse(heading)
            index += 1
            return
        }
        pose = move.to
        spin += move.spun ? 2 : 1
        turn = Turn(id: turn.id + 1, heading: heading, moved: true)
        if let gate = move.path.first(where: { board.ground[$0] == .gate }) {
            flash = Flash(id: flash.id + 1, cell: gate, isRefusal: false)
        }
        index += 1
        sound.play(isDone ? .fired : cue(for: move))
    }

    private func refuse(_ heading: Heading) {
        turn = Turn(id: turn.id + 1, heading: heading, moved: false)
        sound.play(.bump)
    }

    private func cue(for move: Step) -> Cue {
        if move.tookBead { return .bead }
        if move.crumbled != nil { return .crumble }
        if move.spun { return .wheel }
        return move.path.count > 1 ? .slide : .roll
    }
}
