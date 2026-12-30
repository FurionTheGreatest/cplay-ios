struct Pose: Hashable, Sendable {
    var cell: Int
    var facing: Int
    var beads = 0
    var gone = 0
    var wet: Int?

    var packed: Int {
        cell | (facing << 6) | (beads << 8) | (gone << 10) | (wetSide << 15)
    }

    private var wetSide: Int {
        guard let wet else { return 0 }
        if wet == cell - 1 { return 1 }
        if wet == cell + 1 { return 2 }
        return wet < cell ? 3 : 4
    }
}
