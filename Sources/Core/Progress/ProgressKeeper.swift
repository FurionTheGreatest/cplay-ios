import Observation

@MainActor
protocol ProgressKeeping: AnyObject {
    var progress: Progress { get }
    func fireBoard(index: Int, stars: Int, moves: Int) -> Bool
    func fireDaily(day: Int)
    func spendHint()
    func learn(_ kind: LessonKind)
}

@MainActor
@Observable
final class ProgressKeeper: ProgressKeeping {
    private(set) var progress: Progress
    @ObservationIgnored private let store: any ProgressStore

    init(store: any ProgressStore) {
        self.store = store
        progress = (store.load() ?? .fresh).normalised
    }

    func fireBoard(index: Int, stars: Int, moves: Int) -> Bool {
        guard progress.stars.indices.contains(index) else { return false }
        var next = progress
        let earned = stars == Shelves.maxStars && next.stars[index] < Shelves.maxStars
        next.stars[index] = max(next.stars[index], stars)
        let best = next.bestMoves[index]
        next.bestMoves[index] = best == 0 ? moves : min(best, moves)
        if earned { next.hints += 1 }
        commit(next)
        return earned
    }

    func fireDaily(day: Int) {
        guard day > progress.dailyDay else { return }
        var next = progress
        next.streak = progress.dailyDay == day - 1 ? progress.streak + 1 : 1
        next.dailyDay = day
        commit(next)
    }

    func spendHint() {
        var next = progress
        next.hints = max(next.hints - 1, 0)
        commit(next)
    }

    func learn(_ kind: LessonKind) {
        guard !progress.learned.contains(kind.rawValue) else { return }
        var next = progress
        next.learned.append(kind.rawValue)
        commit(next)
    }

    func pickGlaze(_ index: Int) {
        guard progress.isGlazeOpen(index) else { return }
        var next = progress
        next.glaze = index
        commit(next)
    }

    func setSound(_ isOn: Bool) {
        var next = progress
        next.sound = isOn
        commit(next)
    }

    func setHaptics(_ isOn: Bool) {
        var next = progress
        next.haptics = isOn
        commit(next)
    }

    func setCalm(_ isOn: Bool) {
        var next = progress
        next.calm = isOn
        commit(next)
    }

    private func commit(_ next: Progress) {
        progress = next
        store.save(next)
    }
}
