struct Progress: Codable, Equatable, Sendable {
    static let startingHints = 3
    static let noDay = -1

    var stars: [Int]
    var bestMoves: [Int]
    var hints = Progress.startingHints
    var glaze = 0
    var sound = true
    var haptics = true
    var calm = false
    var dailyDay = Progress.noDay
    var streak = 0
    var learned: [String] = []

    static var fresh: Progress {
        Progress(
            stars: [Int](repeating: 0, count: Shelves.count),
            bestMoves: [Int](repeating: 0, count: Shelves.count)
        )
    }

    var total: Int { stars.reduce(0, +) }

    var normalised: Progress {
        var copy = self
        copy.stars = Progress.fitted(stars).map { min(max($0, 0), Shelves.maxStars) }
        copy.bestMoves = Progress.fitted(bestMoves).map { max($0, 0) }
        copy.hints = max(hints, 0)
        copy.glaze = Glaze.all.indices.contains(glaze) ? glaze : 0
        copy.streak = max(streak, 0)
        return copy
    }

    func isShelfOpen(_ shelf: Int) -> Bool {
        Shelves.opensAt.indices.contains(shelf) && total >= Shelves.opensAt[shelf]
    }

    func isBoardOpen(_ index: Int) -> Bool {
        guard stars.indices.contains(index), isShelfOpen(index / Shelves.size) else { return false }
        return index % Shelves.size == 0 || stars[index - 1] > 0
    }

    func nextBoard() -> Int {
        stars.indices.first { stars[$0] == 0 && isBoardOpen($0) } ?? 0
    }

    func isGlazeOpen(_ index: Int) -> Bool {
        Glaze.all.indices.contains(index) && total >= Glaze.all[index].opensAt
    }

    private static func fitted(_ values: [Int]) -> [Int] {
        Array((values + [Int](repeating: 0, count: Shelves.count)).prefix(Shelves.count))
    }
}

extension Progress {
    init(from decoder: any Decoder) throws {
        let box = try decoder.container(keyedBy: CodingKeys.self)
        try self.init(
            stars: box.decode([Int].self, forKey: .stars),
            bestMoves: box.decode([Int].self, forKey: .bestMoves)
        )
        hints = try box.decodeIfPresent(Int.self, forKey: .hints) ?? Progress.startingHints
        glaze = try box.decodeIfPresent(Int.self, forKey: .glaze) ?? 0
        sound = try box.decodeIfPresent(Bool.self, forKey: .sound) ?? true
        haptics = try box.decodeIfPresent(Bool.self, forKey: .haptics) ?? true
        calm = try box.decodeIfPresent(Bool.self, forKey: .calm) ?? false
        dailyDay = try box.decodeIfPresent(Int.self, forKey: .dailyDay) ?? Progress.noDay
        streak = try box.decodeIfPresent(Int.self, forKey: .streak) ?? 0
        learned = try box.decodeIfPresent([String].self, forKey: .learned) ?? []
    }
}
