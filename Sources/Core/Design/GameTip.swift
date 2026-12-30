import SwiftUI

struct GameTip: Identifiable, Sendable {
    enum Art: Sendable {
        case letter
        case bead
        case tile(TileKind)
    }

    let id: Int
    let text: LocalizedStringResource
    let art: Art

    static let turn = GameTip(
        id: 0, text: "Swipe or tap the arrows. Every step turns the letter a quarter turn", art: .letter
    )
    static let kiln = GameTip(
        id: 1, text: "Finish on the kiln. Its flame lights when your next step makes its shape", art: .tile(.kiln(
            3,
            isOpen: true
        ))
    )
    static let wet = GameTip(
        id: 2, text: "The tile you just left is wet: no stepping straight back", art: .tile(.wet)
    )
    static let gate = GameTip(
        id: 3,
        text: "A gate is a door, not a goal. It unlocks when your next step makes its shape",
        art: .tile(.gate(1, isOpen: true))
    )
    static let bead = GameTip(id: 4, text: "Collect every bead before the kiln opens", art: .bead)
    static let glaze = GameTip(id: 5, text: "Glaze slides you on without a turn", art: .tile(.glaze))
    static let wheel = GameTip(id: 6, text: "A wheel adds one more quarter turn", art: .tile(.wheel))
    static let dry = GameTip(id: 7, text: "Dry clay crumbles behind you", art: .tile(.dry))

    static let all = [turn, kiln, wet, gate, bead, glaze, wheel, dry]
}
