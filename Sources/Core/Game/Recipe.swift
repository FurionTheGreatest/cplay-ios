struct Recipe: Sendable {
    let cols: Int
    let rows: Int
    let holes: Int
    let gates: Int
    var glaze = 0
    var wheels = 0
    var dry = 0
    var beads = 0
    let par: ClosedRange<Int>

    static let daily: [Recipe] = [
        Recipe(cols: 5, rows: 6, holes: 6, gates: 3, glaze: 3, beads: 1, par: 9 ... 16),
        Recipe(cols: 5, rows: 6, holes: 6, gates: 3, wheels: 2, beads: 1, par: 9 ... 16),
        Recipe(cols: 5, rows: 6, holes: 5, gates: 3, dry: 3, beads: 1, par: 9 ... 16),
        Recipe(cols: 6, rows: 6, holes: 7, gates: 3, glaze: 2, wheels: 1, dry: 2, par: 9 ... 18)
    ]

    var placements: [(count: Int, marks: [Character])] {
        [
            (1, [Board.startMark]),
            (1, Board.kilnMarks),
            (gates, Board.gateMarks),
            (glaze, ["~"]),
            (wheels, ["@"]),
            (dry, [Board.dryMark]),
            (beads, [Board.beadMark])
        ]
    }
}
