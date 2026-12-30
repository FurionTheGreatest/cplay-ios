import Foundation

protocol DayProviding: Sendable {
    func today() -> Int
}

struct SystemDayClock: DayProviding {
    private static let secondsPerDay = 86400.0

    func today() -> Int {
        let now = Date()
        let local = now.timeIntervalSince1970 + Double(TimeZone.current.secondsFromGMT(for: now))
        return Int((local / SystemDayClock.secondsPerDay).rounded(.down))
    }
}

struct FixedDayClock: DayProviding {
    let day: Int

    func today() -> Int {
        day
    }
}
