import Foundation

@MainActor
final class AppEnvironment {
    let keeper: ProgressKeeper
    let solver: any Solving
    let sound: any SoundPlaying
    let clock: any DayProviding
    let feel: Feel
    let router = Router()

    init(keeper: ProgressKeeper, solver: any Solving, sound: any SoundPlaying, clock: any DayProviding) {
        self.keeper = keeper
        self.solver = solver
        self.sound = sound
        self.clock = clock
        feel = Feel(sound: sound)
    }

    static func live() -> AppEnvironment {
        let defaults = UserDefaults.standard
        if ProcessInfo.processInfo.arguments.contains(LaunchArgument.resetProgress) {
            defaults.removeObject(forKey: DefaultsProgressStore.key)
        }
        let keeper = ProgressKeeper(store: DefaultsProgressStore(defaults: defaults))
        if ProcessInfo.processInfo.arguments.contains(LaunchArgument.skipLessons) {
            LessonKind.allCases.forEach { keeper.learn($0) }
        }
        let sound = SoundBox { [weak keeper] in keeper?.progress.sound ?? false }
        return AppEnvironment(keeper: keeper, solver: SolverService(), sound: sound, clock: SystemDayClock())
    }

    static func preview(progress: Progress = .fresh) -> AppEnvironment {
        AppEnvironment(
            keeper: ProgressKeeper(store: MemoryProgressStore(saved: progress)),
            solver: SolverService(),
            sound: SilentSound(),
            clock: FixedDayClock(day: 0)
        )
    }
}
