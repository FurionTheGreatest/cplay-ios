import Foundation
import Observation

enum Phase: Equatable, Sendable {
    case forging, playing, stuck, won, failed
}

struct Turn: Equatable, Sendable {
    var id = 0
    var heading: Heading?
    var moved = false
}

struct Flash: Equatable, Sendable {
    var id = 0
    var cell = -1
    var isRefusal = false
}

@MainActor
@Observable
final class BoardViewModel {
    private static let starPause = Duration.milliseconds(280)
    private static let replayPause = Duration.milliseconds(420)
    private static let starPitch = 0.14
    private static let gatePitch = 0.8

    private struct Snapshot {
        let pose: Pose
        let spin: Int
    }

    let level: Level
    private(set) var board: Board?
    private(set) var pose = Pose(cell: 0, facing: 0)
    private(set) var spin = 0
    private(set) var moves = 0
    private(set) var phase = Phase.forging
    private(set) var stars = 0
    private(set) var shownStars = 0
    private(set) var gotHint = false
    private(set) var isRecord = false
    private(set) var hint: Heading?
    private(set) var turn = Turn()
    private(set) var flash = Flash()
    private(set) var refusal: Refusal?
    private(set) var lesson: Lesson?
    private(set) var isPaused = false
    private(set) var isReplaying = false

    @ObservationIgnored private var history: [Snapshot] = []
    @ObservationIgnored private var taken: [Heading] = []
    @ObservationIgnored private var look: Task<Void, Never>?
    @ObservationIgnored private var show: Task<Void, Never>?
    @ObservationIgnored private var day = 0
    @ObservationIgnored private let keeper: any ProgressKeeping
    @ObservationIgnored private let solver: any Solving
    @ObservationIgnored private let sound: any SoundPlaying
    @ObservationIgnored private let clock: any DayProviding

    init(
        level: Level,
        keeper: any ProgressKeeping,
        solver: any Solving,
        sound: any SoundPlaying,
        clock: any DayProviding
    ) {
        self.level = level
        self.keeper = keeper
        self.solver = solver
        self.sound = sound
        self.clock = clock
    }

    var canUndo: Bool { !history.isEmpty && phase != .won && !isReplaying }

    var canHint: Bool { phase == .playing && hint == nil && keeper.progress.hints > 0 && !isReplaying }

    var bestMoves: Int {
        guard case let .shelf(index) = level, keeper.progress.bestMoves.indices.contains(index) else { return 0 }
        return keeper.progress.bestMoves[index]
    }

    var nextLevel: Level? {
        guard case let .shelf(index) = level, keeper.progress.isBoardOpen(index + 1) else { return nil }
        return .shelf(index + 1)
    }

    func start() async {
        guard board == nil else { return }
        do {
            switch level {
            case let .shelf(index):
                guard Shelves.codes.indices.contains(index) else { throw BoardError.malformed }
                try lay(Board(code: Shelves.codes[index]))
            case .daily:
                day = clock.today()
                try await lay(solver.dailyBoard(day: day))
            }
            lesson = board.flatMap { Lesson.next(on: $0, learned: keeper.progress.learned) }
        } catch {
            Log.board.error("Board could not be opened: \(error.localizedDescription, privacy: .public)")
            phase = .failed
        }
    }

    func finishLesson() {
        guard let lesson else { return }
        keeper.learn(lesson.kind)
        self.lesson = nil
    }

    func restart() {
        if let board { lay(board) }
    }

    func pause(_ isOn: Bool) {
        if phase != .won { isPaused = isOn }
    }

    func roll(_ heading: Heading) {
        guard let board, phase == .playing, lesson == nil, !isPaused, !isReplaying else { return }
        guard let step = board.step(from: pose, heading: heading) else {
            turn = Turn(id: turn.id + 1, heading: heading, moved: false)
            let why = board.refusal(from: pose, heading: heading)
            refusal = why == .edge ? nil : why
            if let cell = why?.cell { flash = Flash(id: flash.id + 1, cell: cell, isRefusal: true) }
            sound.play(.bump)
            return
        }
        history.append(Snapshot(pose: pose, spin: spin))
        taken.append(heading)
        moves += 1
        apply(step, heading: heading)
        if board.isSolved(step.to) {
            win(on: board)
        } else {
            think { [weak self] route in
                guard let self, route == nil else { return }
                phase = .stuck
                sound.play(.stuck)
            }
        }
    }

    func undo() {
        guard canUndo, let last = history.popLast() else { return }
        look?.cancel()
        taken.removeLast()
        pose = last.pose
        spin = last.spin
        moves -= 1
        phase = .playing
        hint = nil
        refusal = nil
        turn = Turn(id: turn.id + 1, heading: nil, moved: true)
        sound.play(.tap)
    }

    func askHint() {
        guard canHint else { return }
        think { [weak self] route in
            guard let self else { return }
            guard let first = route?.first else {
                phase = .stuck
                return
            }
            keeper.spendHint()
            hint = first
        }
    }

    func replay() {
        guard let board, phase == .won, !isReplaying else { return }
        show?.cancel()
        let route = taken
        isReplaying = true
        pose = board.start
        spin = board.start.facing
        turn = Turn(id: turn.id + 1, heading: nil, moved: true)
        show = Task { [weak self] in
            for heading in route {
                try? await Task.sleep(for: BoardViewModel.replayPause)
                guard let self, !Task.isCancelled else { return }
                if let step = board.step(from: pose, heading: heading) { apply(step, heading: heading) }
            }
            try? await Task.sleep(for: BoardViewModel.replayPause)
            self?.isReplaying = false
        }
    }

    func settle() async {
        await look?.value
        await show?.value
    }

    func leave() {
        look?.cancel()
        show?.cancel()
    }

    private func lay(_ board: Board) {
        leave()
        history.removeAll()
        taken.removeAll()
        self.board = board
        pose = board.start
        spin = board.start.facing
        moves = 0
        stars = 0
        shownStars = 0
        gotHint = false
        isRecord = false
        hint = nil
        refusal = nil
        isPaused = false
        isReplaying = false
        turn = Turn(id: turn.id + 1, heading: nil, moved: true)
        phase = .playing
    }

    private func apply(_ step: Step, heading: Heading) {
        pose = step.to
        spin += step.spun ? 2 : 1
        hint = nil
        refusal = nil
        turn = Turn(id: turn.id + 1, heading: heading, moved: true)
        if let gate = step.path.first(where: { board?.ground[$0] == .gate }) {
            flash = Flash(id: flash.id + 1, cell: gate, isRefusal: false)
            sound.play(.star, pitch: BoardViewModel.gatePitch)
        } else {
            sound.play(cue(for: step))
        }
    }

    private func cue(for step: Step) -> Cue {
        if step.tookBead { return .bead }
        if step.crumbled != nil { return .crumble }
        if step.spun { return .wheel }
        return step.path.count > 1 ? .slide : .roll
    }

    private func win(on board: Board) {
        look?.cancel()
        stars = board.stars(for: moves)
        switch level {
        case .daily:
            keeper.fireDaily(day: day)
        case let .shelf(index):
            let before = bestMoves
            isRecord = before > 0 && moves < before
            gotHint = keeper.fireBoard(index: index, stars: stars, moves: moves)
        }
        phase = .won
        sound.play(.fired)
        let earned = stars
        show = Task { [weak self] in
            for star in 1 ... earned {
                try? await Task.sleep(for: BoardViewModel.starPause)
                guard let self, !Task.isCancelled else { return }
                shownStars = star
                sound.play(.star, pitch: 1 + BoardViewModel.starPitch * Double(star))
            }
        }
    }

    private func think(_ done: @escaping @MainActor ([Heading]?) -> Void) {
        look?.cancel()
        guard let board else { return }
        let origin = pose
        look = Task { [weak self, solver] in
            let route = await solver.route(on: board, from: origin)
            guard let self, !Task.isCancelled, pose == origin, phase == .playing else { return }
            done(route)
        }
    }
}
