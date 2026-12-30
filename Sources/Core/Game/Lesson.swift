import Foundation

enum LessonKind: String, CaseIterable, Sendable {
    case kiln, wet, gate, bead, glaze, wheel, dry
}

struct LessonStep: Sendable {
    let heading: Heading
    let isRefused: Bool
    let text: LocalizedStringResource

    static func go(_ heading: Heading, _ text: LocalizedStringResource) -> LessonStep {
        LessonStep(heading: heading, isRefused: false, text: text)
    }

    static func bump(_ heading: Heading, _ text: LocalizedStringResource) -> LessonStep {
        LessonStep(heading: heading, isRefused: true, text: text)
    }
}

struct Lesson: Sendable {
    let kind: LessonKind
    let title: LocalizedStringResource
    let code: String
    let steps: [LessonStep]
    let done: LocalizedStringResource

    static func next(on board: Board, learned: [String]) -> Lesson? {
        all.first { !learned.contains($0.kind.rawValue) && isPresent($0.kind, on: board) }
    }

    private static func isPresent(_ kind: LessonKind, on board: Board) -> Bool {
        switch kind {
        case .kiln: true
        case .wet: board.rows > 1
        case .gate: board.ground.contains(.gate)
        case .bead: board.allBeads != 0
        case .glaze: board.ground.contains(.glaze)
        case .wheel: board.ground.contains(.wheel)
        case .dry: board.ground.contains(.dry)
        }
    }
}

extension Lesson {
    static let all = [kiln, wet, gate, bead, glaze, wheel, dry]

    static let kiln = Lesson(
        kind: .kiln,
        title: "The letter and the kiln",
        code: "0|2|Sod",
        steps: [
            .go(.right, "Every step turns the letter a quarter turn. Roll right and watch it"),
            .go(.right, "The kiln shows the shape it wants. One more step makes that shape: roll in")
        ],
        done: "Fired! Reach the kiln in its shape to finish a board"
    )

    static let wet = Lesson(
        kind: .wet,
        title: "Wet tiles",
        code: "0|3|So/.o/.u",
        steps: [
            .go(.right, "Roll right and look at the tile you leave behind"),
            .bump(.left, "It is wet now. Try to roll straight back"),
            .go(.down, "No way back for one step. Carry on down, and the tile dries"),
            .go(.down, "Roll into the kiln")
        ],
        done: "You can never step straight back, so think one move ahead"
    )

    static let gate = Lesson(
        kind: .gate,
        title: "Letter gates",
        code: "0|4|SUc/oo.",
        steps: [
            .bump(.right, "A gate lets in only its own shape. Try to roll into this one"),
            .go(.down, "Locked: the step would make n and the gate wants U. Go around it: roll down"),
            .go(.right, "Roll right and keep an eye on the lock"),
            .go(.up, "The lock is open: your next step makes U. Roll into the gate"),
            .go(.right, "A gate is a door, not a goal. The goal is still the kiln")
        ],
        done: "Gates are optional doors. Count your turns to arrive in their shape"
    )

    static let bead = Lesson(
        kind: .bead,
        title: "Beads",
        code: "0|3|Su/*o",
        steps: [
            .bump(.right, "The kiln stays shut until every bead is collected. Try it"),
            .go(.down, "Shut. Roll down to pick up the bead"),
            .go(.right, "Got it: that was the only bead. Head round to the kiln"),
            .go(.up, "Now the kiln lets you in")
        ],
        done: "Beads are the one thing you must collect on a board"
    )

    static let glaze = Lesson(
        kind: .glaze,
        title: "Wet glaze",
        code: "0|2|S~~od",
        steps: [
            .go(.right, "Glaze is slippery. Roll onto it and see where you stop"),
            .go(.right, "You slid all the way, yet the letter turned only once. Finish")
        ],
        done: "A slide of any length counts as one step and one turn"
    )

    static let wheel = Lesson(
        kind: .wheel,
        title: "Potter's wheels",
        code: "0|2|S@u",
        steps: [
            .go(.right, "A wheel spins the letter one extra quarter. Roll onto it"),
            .go(.right, "Two turns in a single step. Roll into the kiln")
        ],
        done: "Use a wheel when you are one turn short of a shape"
    )

    static let dry = Lesson(
        kind: .dry,
        title: "Dry clay",
        code: "0|3|Sxou",
        steps: [
            .go(.right, "Dry clay holds the letter only once. Roll onto it"),
            .go(.right, "Now roll off and watch the tile behind you"),
            .go(.right, "It crumbled and is gone for good. Finish")
        ],
        done: "Every dry tile is a one-way bridge, so cross it last"
    )
}
