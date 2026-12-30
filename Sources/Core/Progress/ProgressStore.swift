import Foundation

@MainActor
protocol ProgressStore {
    func load() -> Progress?
    func save(_ progress: Progress)
}

struct DefaultsProgressStore: ProgressStore {
    static let key = "cplay.progress"

    let defaults: UserDefaults

    func load() -> Progress? {
        guard let data = defaults.data(forKey: DefaultsProgressStore.key) else { return nil }
        do {
            return try JSONDecoder().decode(Progress.self, from: data)
        } catch {
            Log.storage.error("Saved progress could not be read: \(error.localizedDescription, privacy: .public)")
            return nil
        }
    }

    func save(_ progress: Progress) {
        do {
            try defaults.set(JSONEncoder().encode(progress), forKey: DefaultsProgressStore.key)
        } catch {
            Log.storage.error("Progress could not be saved: \(error.localizedDescription, privacy: .public)")
        }
    }
}

final class MemoryProgressStore: ProgressStore {
    private var saved: Progress?

    init(saved: Progress? = nil) {
        self.saved = saved
    }

    func load() -> Progress? {
        saved
    }

    func save(_ progress: Progress) {
        saved = progress
    }
}
