import Observation

@MainActor
@Observable
final class Feel {
    @ObservationIgnored let sound: any SoundPlaying

    init(sound: any SoundPlaying) {
        self.sound = sound
    }

    func tap() {
        sound.play(.tap)
    }
}
