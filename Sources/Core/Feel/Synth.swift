import AVFoundation

enum Synth {
    struct Voice {
        let frequency: Double
        let glide: Double
        let duration: Double
        let noise: Double
        let volume: Double
    }

    private static let attack = 40.0
    private static let noiseSeed: UInt64 = 67

    static func voice(for cue: Cue) -> Voice {
        switch cue {
        case .roll: Voice(frequency: 180, glide: -0.35, duration: 0.11, noise: 0.25, volume: 0.6)
        case .bump: Voice(frequency: 95, glide: -0.5, duration: 0.14, noise: 0.35, volume: 0.7)
        case .slide: Voice(frequency: 420, glide: 0.6, duration: 0.2, noise: 0.5, volume: 0.4)
        case .wheel: Voice(frequency: 300, glide: 0.9, duration: 0.22, noise: 0.15, volume: 0.5)
        case .bead: Voice(frequency: 880, glide: 0.25, duration: 0.18, noise: 0, volume: 0.5)
        case .crumble: Voice(frequency: 140, glide: -0.6, duration: 0.24, noise: 0.85, volume: 0.5)
        case .star: Voice(frequency: 660, glide: 0.12, duration: 0.24, noise: 0, volume: 0.5)
        case .fired: Voice(frequency: 392, glide: 0.5, duration: 0.42, noise: 0.05, volume: 0.6)
        case .tap: Voice(frequency: 520, glide: -0.2, duration: 0.06, noise: 0.1, volume: 0.4)
        case .stuck: Voice(frequency: 150, glide: -0.3, duration: 0.3, noise: 0.2, volume: 0.5)
        }
    }

    static func buffer(for cue: Cue, pitch: Double, format: AVAudioFormat) -> AVAudioPCMBuffer? {
        let voice = Synth.voice(for: cue)
        let frames = AVAudioFrameCount(voice.duration * format.sampleRate)
        guard frames > 0,
              let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frames),
              let channel = buffer.floatChannelData?[0]
        else { return nil }
        buffer.frameLength = frames
        var random = SeededRandom(seed: noiseSeed)
        var phase = 0.0
        for frame in 0 ..< Int(frames) {
            let progress = Double(frame) / Double(frames)
            let frequency = voice.frequency * pitch * (1 + voice.glide * progress)
            phase += 2 * .pi * frequency / format.sampleRate
            let envelope = min(1, progress * attack) * (1 - progress) * (1 - progress)
            let tone = sin(phase) * (1 - voice.noise)
            let hiss = Double.random(in: -1 ... 1, using: &random) * voice.noise
            channel[frame] = Float((tone + hiss) * envelope * voice.volume)
        }
        return buffer
    }
}
