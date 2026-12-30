import AVFoundation

@MainActor
final class SoundBox: SoundPlaying {
    private static let voices = 4
    private static let sampleRate = 44100.0
    private static let pitchSteps = 100.0

    private let engine = AVAudioEngine()
    private let format = AVAudioFormat(standardFormatWithSampleRate: SoundBox.sampleRate, channels: 1)
    private let isEnabled: @MainActor () -> Bool
    private var players: [AVAudioPlayerNode] = []
    private var cache: [String: AVAudioPCMBuffer] = [:]
    private var next = 0
    private var isBroken = false

    init(isEnabled: @escaping @MainActor () -> Bool) {
        self.isEnabled = isEnabled
    }

    func play(_ cue: Cue, pitch: Double) {
        guard isEnabled(), !isBroken, let format, prepare(format) else { return }
        let key = "\(cue)-\(Int(pitch * SoundBox.pitchSteps))"
        guard let buffer = cache[key] ?? Synth.buffer(for: cue, pitch: pitch, format: format) else { return }
        cache[key] = buffer
        let player = players[next]
        next = (next + 1) % players.count
        player.stop()
        player.scheduleBuffer(buffer, at: nil, options: .interrupts)
        player.play()
    }

    private func prepare(_ format: AVAudioFormat) -> Bool {
        if players.isEmpty {
            players = (0 ..< SoundBox.voices).map { _ in AVAudioPlayerNode() }
            for player in players {
                engine.attach(player)
                engine.connect(player, to: engine.mainMixerNode, format: format)
            }
        }
        if engine.isRunning { return true }
        do {
            try AVAudioSession.sharedInstance().setCategory(.ambient, options: .mixWithOthers)
            try engine.start()
            return true
        } catch {
            Log.sound.error("Sound is unavailable: \(error.localizedDescription, privacy: .public)")
            isBroken = true
            return false
        }
    }
}
