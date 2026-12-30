enum Cue: CaseIterable, Sendable {
    case roll, bump, slide, wheel, bead, crumble, star, fired, tap, stuck
}

@MainActor
protocol SoundPlaying: AnyObject {
    func play(_ cue: Cue, pitch: Double)
}

extension SoundPlaying {
    func play(_ cue: Cue) {
        play(cue, pitch: 1)
    }
}

final class SilentSound: SoundPlaying {
    private(set) var played: [Cue] = []

    func play(_ cue: Cue, pitch _: Double) {
        played.append(cue)
    }
}
