import Foundation
import AVFoundation

/// 纯代码电子音效引擎：所有波形在初始化时合成为 PCM buffer，运行时没有任何音频文件依赖。
/// 8 个 player node 轮转，保证风车连击 / 多球撞击时可以重叠播放而不互相截断。
final class SynthSoundManager {
    enum Effect: String, CaseIterable {
        case flipper
        case bumperLow
        case bumperMid
        case bumperHigh
        case spinner
        case portalIn
        case portalOut
        case kickback
        case bossHit
        case bossExplosion
        case overdrive
        case emp
        case tiltWarning
        case tilt
        case launch
        case drain
        case target
        case orbit
        case achievement
        case uiClick
    }

    static let shared = SynthSoundManager()

    private let engine = AVAudioEngine()
    private let outputFormat: AVAudioFormat
    private var players: [AVAudioPlayerNode] = []
    private var buffers: [Effect: AVAudioPCMBuffer] = [:]
    private var cursor = 0
    private var enabled = true

    private init() {
        // 侧载/自签设备上，音频会话被打断时 outputFormat 可能返回 sampleRate = 0。
        // 直接拿它建 frameCapacity = 0 的 buffer 会让部分机型在播放时崩溃，这里做兜底。
        let busFormat = engine.outputNode.outputFormat(forBus: 0)
        let fallback = AVAudioFormat(standardFormatWithSampleRate: 48000, channels: 2)
        outputFormat = (busFormat.sampleRate > 0 && busFormat.channelCount > 0) ? busFormat : (fallback ?? busFormat)

        let session = AVAudioSession.sharedInstance()
        try? session.setCategory(.ambient, options: [.mixWithOthers])
        try? session.setActive(true)

        for _ in 0..<8 {
            let node = AVAudioPlayerNode()
            engine.attach(node)
            engine.connect(node, to: engine.mainMixerNode, format: outputFormat)
            players.append(node)
        }
        engine.prepare()
        do {
            try engine.start()
        } catch {
            print("[SynthSound] engine start failed: \(error.localizedDescription)")
        }
        buildBuffers()
    }

    func setEnabled(_ value: Bool) {
        enabled = value
        if !value {
            players.forEach { $0.stop() }
        }
    }

    func play(_ effect: Effect, pitch: Float = 1.0, volume: Float = 0.65) {
        guard enabled, !players.isEmpty, let buffer = buffers[effect], buffer.frameLength > 0 else { return }
        let node = players[cursor % players.count]
        cursor += 1
        node.rate = max(0.5, min(2.0, pitch))
        node.volume = max(0, min(1, volume))
        node.scheduleBuffer(buffer, at: nil, options: [.interrupts], completionHandler: nil)
        if !node.isPlaying { node.play() }
    }

    // MARK: - 波形工具

    private func envelope(_ t: Double, _ duration: Double, attack: Double = 0.004, curve: Double = 2.6) -> Float {
        let a = Swift.min(1, t / max(0.0001, attack))
        let d = Swift.max(0, 1 - t / duration)
        return Float(a * pow(d, curve))
    }

    private func sweepPhase(_ t: Double, from f0: Double, to f1: Double, duration: Double) -> Double {
        // 线性调频的积分相位：2π * (f0*t + (f1-f0)*t²/(2T))
        return 2 * Double.pi * (f0 * t + (f1 - f0) * t * t / (2 * max(0.001, duration)))
    }

    private func makeBuffer(duration: Double, _ builder: (Double, Double) -> Float) -> AVAudioPCMBuffer? {
        let frames = Int(outputFormat.sampleRate * duration)
        guard frames > 0, let buffer = AVAudioPCMBuffer(pcmFormat: outputFormat,
                                            frameCapacity: AVAudioFrameCount(frames)) else { return nil }
        buffer.frameLength = AVAudioFrameCount(frames)
        guard let channelData = buffer.floatChannelData else { return buffer }
        for i in 0..<frames {
            let t = Double(i) / outputFormat.sampleRate
            let sample = Swift.max(-1, Swift.min(1, builder(t, duration)))
            for channel in 0..<Int(outputFormat.channelCount) {
                channelData[channel][i] = sample
            }
        }
        return buffer
    }

    // MARK: - 音效配方

    private func buildBuffers() {
        buffers[.flipper] = makeBuffer(duration: 0.13) { t, d in
            let p = sweepPhase(t, from: 460, to: 150, duration: d)
            return (Float(sin(p)) * 0.75 + Float(sin(p * 2)) * 0.25) * envelope(t, d, curve: 2.0)
        }

        for (effect, freq) in [(Effect.bumperLow, 330.0), (.bumperMid, 440.0), (.bumperHigh, 660.0)] {
            buffers[effect] = makeBuffer(duration: 0.20) { t, d in
                let p = 2 * Double.pi * freq * t
                let shimmer = sin(p * 3.01) * 0.18
                return (Float(sin(p)) + Float(shimmer)) * 0.7 * envelope(t, d, curve: 3.2)
            }
        }

        buffers[.spinner] = makeBuffer(duration: 0.055) { t, d in
            let tone = Float(sin(2 * Double.pi * 1750 * t)) * 0.65
            let tick = Float.random(in: -1...1) * 0.2
            return (tone + tick) * envelope(t, d, attack: 0.001, curve: 4.0)
        }

        buffers[.portalIn] = makeBuffer(duration: 0.55) { t, d in
            let p = sweepPhase(t, from: 170, to: 780, duration: d)
            let shimmer = sin(2 * Double.pi * 1180 * t) * 0.22
            return (Float(sin(p)) * 0.8 + Float(shimmer)) * envelope(t, d, attack: 0.03, curve: 1.5)
        }

        buffers[.portalOut] = makeBuffer(duration: 0.42) { t, d in
            let p = sweepPhase(t, from: 1020, to: 230, duration: d)
            return Float(sin(p)) * envelope(t, d, curve: 2.2)
        }

        buffers[.kickback] = makeBuffer(duration: 0.24) { t, d in
            let p = sweepPhase(t, from: 1500, to: 190, duration: d)
            let noise = Float.random(in: -1...1) * 0.28 * Float(pow(1 - t / d, 2))
            return (Float(sin(p)) * 0.8 + noise) * envelope(t, d, curve: 2.0)
        }

        buffers[.bossHit] = makeBuffer(duration: 0.34) { t, d in
            let low = sin(2 * Double.pi * 92 * t) * 0.85
            let crack = Float.random(in: -1...1) * 0.35 * Float(pow(1 - t / d, 6))
            return (Float(low) + crack) * envelope(t, d, curve: 2.4)
        }

        buffers[.bossExplosion] = makeBuffer(duration: 1.05) { t, d in
            let p = sweepPhase(t, from: 128, to: 32, duration: d)
            let noise = Float.random(in: -1...1) * 0.45 * Float(pow(1 - t / d, 1.4))
            return (Float(sin(p)) * 0.9 + noise) * envelope(t, d, attack: 0.01, curve: 1.6)
        }

        buffers[.overdrive] = makeBuffer(duration: 1.0) { t, d in
            let f = t.truncatingRemainder(dividingBy: 0.25) < 0.125 ? 540.0 : 810.0
            let p = 2 * Double.pi * f * t
            return Float(sin(p)) * 0.55 * envelope(t, d, attack: 0.02, curve: 0.7)
        }

        buffers[.emp] = makeBuffer(duration: 0.85) { t, d in
            let glitch = Float.random(in: -1...1) * 0.4
            let low = Float(sin(2 * Double.pi * 64 * t)) * 0.6
            return (low + glitch) * envelope(t, d, attack: 0.01, curve: 1.7)
        }

        buffers[.tiltWarning] = makeBuffer(duration: 0.18) { t, d in
            let p = 2 * Double.pi * 880 * t
            return Float(sin(p) >= 0 ? 0.65 : -0.65) * envelope(t, d, attack: 0.002, curve: 1.2)
        }

        buffers[.tilt] = makeBuffer(duration: 0.72) { t, d in
            let p = sweepPhase(t, from: 320, to: 92, duration: d)
            return Float(sin(p) >= 0 ? 0.6 : -0.6) * envelope(t, d, curve: 1.9)
        }

        buffers[.launch] = makeBuffer(duration: 0.32) { t, d in
            let p = sweepPhase(t, from: 210, to: 920, duration: d)
            return Float(sin(p)) * envelope(t, d, curve: 1.8)
        }

        buffers[.drain] = makeBuffer(duration: 0.50) { t, d in
            let p = sweepPhase(t, from: 420, to: 68, duration: d)
            return Float(sin(p)) * 0.8 * envelope(t, d, curve: 2.8)
        }

        buffers[.target] = makeBuffer(duration: 0.11) { t, d in
            let p = 2 * Double.pi * 1240 * t
            return (Float(sin(p)) * 0.7 + Float.random(in: -1...1) * 0.2) * envelope(t, d, curve: 3.8)
        }

        buffers[.orbit] = makeBuffer(duration: 0.36) { t, d in
            let p = sweepPhase(t, from: 620, to: 1480, duration: d)
            return Float(sin(p)) * envelope(t, d, attack: 0.02, curve: 1.4)
        }

        buffers[.achievement] = makeBuffer(duration: 0.62) { t, d in
            let notes = [523.25, 659.25, 783.99, 1046.5]
            let index = Swift.min(3, Int(t / 0.155))
            let p = 2 * Double.pi * notes[index] * t
            return Float(sin(p)) * 0.6 * envelope(t, d, attack: 0.01, curve: 1.3)
        }

        buffers[.uiClick] = makeBuffer(duration: 0.05) { t, d in
            Float(sin(2 * Double.pi * 1050 * t)) * envelope(t, d, attack: 0.001, curve: 4.0)
        }
    }
}
