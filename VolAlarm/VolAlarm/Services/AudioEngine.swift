@preconcurrency import AVFoundation
import UIKit
import Combine

@MainActor
final class AudioEngine: ObservableObject {
    static let shared = AudioEngine()

    private var audioPlayer: AVAudioPlayer?
    private var synthesizer: AVAudioEngine?
    private var targetVolume: Float = 0.65
    private var gradualTimer: Timer?
    private var fadeOutTimer: Timer?
    private var previewPlayer: AVAudioPlayer?

    @Published var isPlaying: Bool = false
    @Published var currentVolume: Float = 0

    private init() {}

    func playAlarm(
        soundName: String,
        volume: Float,
        fadeInSeconds: Int
    ) {
        stopAlarm()
        targetVolume = volume
        currentVolume = fadeInSeconds > 0 ? 0 : volume

        configureAudioSession()

        if let url = soundURL(for: soundName) {
            preparePlayer(url: url)
        } else {
            startSynthesizedTone()
        }

        if fadeInSeconds > 0 {
            startGradualPlayback(duration: fadeInSeconds)
        } else {
            audioPlayer?.volume = volume
            audioPlayer?.numberOfLoops = -1
            audioPlayer?.play()
        }

        isPlaying = true
    }

    func stopAlarm() {
        gradualTimer?.invalidate()
        gradualTimer = nil
        fadeOutTimer?.invalidate()
        fadeOutTimer = nil
        audioPlayer?.stop()
        audioPlayer = nil
        stopSynthesizedTone()
        isPlaying = false
        currentVolume = 0
        deactivateAudioSession()
    }

    func snooze() {
        stopAlarm()
    }

    func fadeOutAndStop(duration: TimeInterval = 2.0) {
        guard let player = audioPlayer else {
            stopAlarm()
            return
        }
        let steps: Float = 20
        let volumeStep = player.volume / steps
        let initialVolume = player.volume
        var currentStep: Float = 0

        fadeOutTimer = Timer.scheduledTimer(
            withTimeInterval: duration / TimeInterval(steps),
            repeats: true
        ) { [weak self] timer in
            Task { @MainActor in
                guard let self else {
                    timer.invalidate()
                    return
                }
                currentStep += 1
                let newVolume = max(initialVolume - volumeStep * currentStep, 0)
                self.audioPlayer?.volume = newVolume
                self.currentVolume = newVolume

                if currentStep >= steps || newVolume <= 0 {
                    timer.invalidate()
                    self.fadeOutTimer = nil
                    self.stopAlarm()
                }
            }
        }
    }

    func previewVolume(soundName: String, volume: Float) {
        previewPlayer?.stop()
        previewPlayer = nil

        if let url = soundURL(for: soundName) {
            do {
                previewPlayer = try AVAudioPlayer(contentsOf: url)
                previewPlayer?.volume = volume
                previewPlayer?.numberOfLoops = 0
                previewPlayer?.play()
            } catch {
                playPreviewBeep(volume: volume)
            }
        } else {
            playPreviewBeep(volume: volume)
        }
    }

    func activateBackgroundAudio() {
        configureAudioSession()
    }

    private func soundURL(for name: String) -> URL? {
        Bundle.main.url(forResource: name, withExtension: "caf")
            ?? Bundle.main.url(forResource: name, withExtension: "mp3")
            ?? Bundle.main.url(forResource: name, withExtension: "wav")
    }

    private func configureAudioSession() {
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playback, mode: .default, options: [.mixWithOthers])
            try session.setActive(true)
        } catch {
            print("Audio session error: \(error)")
        }
    }

    private func deactivateAudioSession() {
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setActive(false, options: .notifyOthersOnDeactivation)
        } catch {
            print("Deactivation error: \(error)")
        }
    }

    private func preparePlayer(url: URL) {
        do {
            audioPlayer = try AVAudioPlayer(contentsOf: url)
            audioPlayer?.prepareToPlay()
        } catch {
            print("Player init error: \(error)")
        }
    }

    private func startSynthesizedTone() {
        let engine = AVAudioEngine()
        let playerNode = AVAudioPlayerNode()
        engine.attach(playerNode)

        let sampleRate = 44100.0
        let duration = 2.0
        let totalSamples = UInt32(sampleRate * duration)
        let frequency: Double = 880.0

        var audioSamples = [Float](repeating: 0, count: Int(totalSamples))
        for i in 0..<Int(totalSamples) {
            let t = Double(i) / sampleRate
            let envelope = min(1.0, t * 4.0) * min(1.0, (duration - t) * 4.0)
            audioSamples[i] = Float(sin(2.0 * .pi * frequency * t) * 0.3 * envelope)
        }

        let format = AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: 1)!
        let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: totalSamples)!
        buffer.frameLength = totalSamples
        for i in 0..<Int(totalSamples) {
            buffer.floatChannelData?[0][i] = audioSamples[i]
        }

        engine.connect(playerNode, to: engine.mainMixerNode, format: format)
        try? engine.start()
        playerNode.scheduleBuffer(buffer, at: nil, options: .loops)
        playerNode.play()

        synthesizer = engine
    }

    private func stopSynthesizedTone() {
        synthesizer?.stop()
        synthesizer = nil
    }

    private func playPreviewBeep(volume: Float) {
        let engine = AVAudioEngine()
        let playerNode = AVAudioPlayerNode()
        engine.attach(playerNode)

        let sampleRate = 44100.0
        let duration = 0.3
        let totalSamples = UInt32(sampleRate * duration)
        let frequency: Double = 880.0

        var audioSamples = [Float](repeating: 0, count: Int(totalSamples))
        for i in 0..<Int(totalSamples) {
            let t = Double(i) / sampleRate
            let envelope = min(1.0, t * 20.0) * min(1.0, (duration - t) * 20.0)
            audioSamples[i] = Float(sin(2.0 * .pi * frequency * t) * 0.3 * envelope)
        }

        let format = AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: 1)!
        let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: totalSamples)!
        buffer.frameLength = totalSamples
        for i in 0..<Int(totalSamples) {
            buffer.floatChannelData?[0][i] = audioSamples[i]
        }

        engine.connect(playerNode, to: engine.mainMixerNode, format: format)
        playerNode.volume = volume
        try? engine.start()
        playerNode.scheduleBuffer(buffer, at: nil, options: [])
        playerNode.play()

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            engine.stop()
        }
    }

    private func startGradualPlayback(duration: Int) {
        audioPlayer?.volume = 0.0
        audioPlayer?.numberOfLoops = -1
        audioPlayer?.play()

        let steps = Float(duration) * 2
        let volumeStep = targetVolume / steps
        let finalVolume = targetVolume
        var currentStep: Float = 0

        gradualTimer = Timer.scheduledTimer(
            withTimeInterval: 0.5,
            repeats: true
        ) { [weak self] timer in
            Task { @MainActor in
                guard let self else {
                    timer.invalidate()
                    return
                }
                currentStep += 1
                let newVolume = min(volumeStep * currentStep, finalVolume)
                self.audioPlayer?.volume = newVolume
                self.currentVolume = newVolume

                if currentStep >= steps {
                    timer.invalidate()
                    self.gradualTimer = nil
                }
            }
        }
    }
}
