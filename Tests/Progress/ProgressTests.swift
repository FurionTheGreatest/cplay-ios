@testable import Cplay
import Foundation
import Testing

@MainActor
@Suite("Progress")
struct ProgressTests {
    @Test func freshProgressOpensOnlyTheFirstBoard() {
        let progress = Progress.fresh
        #expect(progress.isBoardOpen(0))
        #expect(!progress.isBoardOpen(1))
        #expect(!progress.isShelfOpen(1))
        #expect(progress.nextBoard() == 0)
        #expect(progress.hints == 3)
    }

    @Test func firingABoardOpensTheNextOne() {
        let keeper = ProgressKeeper(store: MemoryProgressStore())
        #expect(keeper.fireBoard(index: 0, stars: 2, moves: 5) == false)
        #expect(keeper.progress.isBoardOpen(1))
        #expect(keeper.progress.nextBoard() == 1)
        #expect(keeper.progress.bestMoves[0] == 5)
    }

    @Test func firstThreeStarsEarnAHintOnlyOnce() {
        let keeper = ProgressKeeper(store: MemoryProgressStore())
        #expect(keeper.fireBoard(index: 0, stars: 3, moves: 3))
        #expect(keeper.progress.hints == 4)
        #expect(keeper.fireBoard(index: 0, stars: 3, moves: 3) == false)
        #expect(keeper.progress.hints == 4)
    }

    @Test func worseResultNeverLowersStarsOrBest() {
        let keeper = ProgressKeeper(store: MemoryProgressStore())
        _ = keeper.fireBoard(index: 0, stars: 3, moves: 3)
        _ = keeper.fireBoard(index: 0, stars: 1, moves: 9)
        #expect(keeper.progress.stars[0] == 3)
        #expect(keeper.progress.bestMoves[0] == 3)
    }

    @Test func shelvesOpenAtTheirStarCounts() {
        var progress = Progress.fresh
        progress.stars = [Int](repeating: 0, count: 40)
        for index in 0 ..< 5 { progress.stars[index] = 3 }
        #expect(progress.total == 15)
        #expect(progress.isShelfOpen(1))
        #expect(progress.isBoardOpen(10))
        #expect(!progress.isBoardOpen(11))
        #expect(!progress.isShelfOpen(2))
    }

    @Test func dailyStreakGrowsOnConsecutiveDaysAndResetsAfterAGap() {
        let keeper = ProgressKeeper(store: MemoryProgressStore())
        keeper.fireDaily(day: 100)
        #expect(keeper.progress.streak == 1)
        keeper.fireDaily(day: 100)
        #expect(keeper.progress.streak == 1)
        keeper.fireDaily(day: 101)
        #expect(keeper.progress.streak == 2)
        keeper.fireDaily(day: 104)
        #expect(keeper.progress.streak == 1)
    }

    @Test func goingBackADayKeepsTheStreak() {
        let keeper = ProgressKeeper(store: MemoryProgressStore())
        keeper.fireDaily(day: 100)
        keeper.fireDaily(day: 101)
        keeper.fireDaily(day: 100)
        #expect(keeper.progress.streak == 2)
        #expect(keeper.progress.dailyDay == 101)
    }

    @Test func lockedGlazeCannotBePicked() {
        let keeper = ProgressKeeper(store: MemoryProgressStore())
        keeper.pickGlaze(3)
        #expect(keeper.progress.glaze == 0)
        var rich = Progress.fresh
        rich.stars = [Int](repeating: 3, count: 40)
        let other = ProgressKeeper(store: MemoryProgressStore(saved: rich))
        other.pickGlaze(5)
        #expect(other.progress.glaze == 5)
    }

    @Test func hintsNeverGoBelowZero() {
        var empty = Progress.fresh
        empty.hints = 0
        let keeper = ProgressKeeper(store: MemoryProgressStore(saved: empty))
        keeper.spendHint()
        #expect(keeper.progress.hints == 0)
    }

    @Test func progressSurvivesARelaunch() throws {
        let suite = "cplay.tests.\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        let first = ProgressKeeper(store: DefaultsProgressStore(defaults: defaults))
        _ = first.fireBoard(index: 0, stars: 3, moves: 3)
        first.setSound(false)
        first.setHaptics(false)
        first.setCalm(true)
        first.fireDaily(day: 77)
        let second = ProgressKeeper(store: DefaultsProgressStore(defaults: defaults))
        #expect(second.progress == first.progress)
        #expect(second.progress.stars[0] == 3)
        #expect(second.progress.sound == false)
        #expect(second.progress.calm)
        #expect(second.progress.dailyDay == 77)
    }

    @Test func unreadableSavedDataStartsFresh() throws {
        let suite = "cplay.tests.\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        defaults.set(Data("not progress".utf8), forKey: DefaultsProgressStore.key)
        let keeper = ProgressKeeper(store: DefaultsProgressStore(defaults: defaults))
        #expect(keeper.progress == Progress.fresh)
    }

    @Test func outOfRangeSavedValuesAreRepaired() {
        var broken = Progress.fresh
        broken.stars = [9, -2]
        broken.bestMoves = []
        broken.hints = -4
        broken.glaze = 99
        let keeper = ProgressKeeper(store: MemoryProgressStore(saved: broken))
        #expect(keeper.progress.stars.count == 40)
        #expect(keeper.progress.stars[0] == 3)
        #expect(keeper.progress.stars[1] == 0)
        #expect(keeper.progress.bestMoves.count == 40)
        #expect(keeper.progress.hints == 0)
        #expect(keeper.progress.glaze == 0)
    }

    @Test func progressSavedBeforeLessonsStillLoads() throws {
        let json = """
        {"stars":[3,2],"bestMoves":[3,5],"hints":4,"glaze":0,"sound":false,
        "haptics":true,"calm":false,"dailyDay":7,"streak":2}
        """
        let old = Data(json.utf8)
        let progress = try JSONDecoder().decode(Progress.self, from: old).normalised
        #expect(progress.stars[1] == 2)
        #expect(progress.hints == 4)
        #expect(!progress.sound)
        #expect(progress.streak == 2)
        #expect(progress.learned.isEmpty)
    }
}
