import Foundation
import AVFoundation

@MainActor
public final class AmbientAudioSynthesizer {
    private var engine: AVAudioEngine?
    private var sourceNode: AVAudioSourceNode?
    public private(set) var isRunning: Bool = false
    public var volume: Float = 0.25 {
        didSet {
            engine?.mainMixerNode.outputVolume = isRunning ? volume : 0.0
        }
    }

    private var currentPreset: AmbientSoundscapePreset = .midnightRain

    public init() {}

    public func start(preset: AmbientSoundscapePreset) {
        stop()
        currentPreset = preset

        let audioEngine = AVAudioEngine()
        let mainMixer = audioEngine.mainMixerNode
        let outputFormat = mainMixer.outputFormat(forBus: 0)
        let sampleRate = Float(outputFormat.sampleRate > 0 ? outputFormat.sampleRate : 44100)

        guard let format = AVAudioFormat(standardFormatWithSampleRate: Double(sampleRate), channels: 2) else {
            return
        }

        var phase1: Float = 0
        var phase2: Float = 0
        var lfoPhase: Float = 0
        var pinkB0: Float = 0
        var pinkB1: Float = 0
        var pinkB2: Float = 0
        let selectedPreset = preset

        let node = AVAudioSourceNode { _, _, frameCount, audioBufferList -> OSStatus in
            let ablPointer = UnsafeMutableAudioBufferListPointer(audioBufferList)
            let twoPi: Float = 2.0 * .pi

            for frame in 0..<Int(frameCount) {
                let white = Float.random(in: -1.0...1.0)
                pinkB0 = 0.99765 * pinkB0 + white * 0.0990460
                pinkB1 = 0.96300 * pinkB1 + white * 0.2965164
                pinkB2 = 0.57000 * pinkB2 + white * 0.5526913
                let pink = (pinkB0 + pinkB1 + pinkB2 + white * 0.1848) * 0.04

                lfoPhase += twoPi * 0.18 / sampleRate
                if lfoPhase > twoPi { lfoPhase -= twoPi }
                let lfo = (sin(lfoPhase) + 1.0) * 0.5

                var sampleL: Float = 0
                var sampleR: Float = 0

                switch selectedPreset {
                case .midnightRain:
                    let rain = pink * (0.65 + 0.35 * lfo)
                    phase1 += twoPi * 220.0 / sampleRate
                    if phase1 > twoPi { phase1 -= twoPi }
                    let pad = sin(phase1) * 0.015 * lfo
                    sampleL = rain + pad
                    sampleR = rain * 0.95 + pad
                case .cyberLoFi:
                    phase1 += twoPi * 216.0 / sampleRate
                    phase2 += twoPi * 220.0 / sampleRate
                    if phase1 > twoPi { phase1 -= twoPi }
                    if phase2 > twoPi { phase2 -= twoPi }
                    let droneL = sin(phase1) * 0.06 * (0.7 + 0.3 * lfo)
                    let droneR = sin(phase2) * 0.06 * (0.7 + 0.3 * lfo)
                    sampleL = droneL + pink * 0.18
                    sampleR = droneR + pink * 0.18
                case .deepOcean:
                    let waveEnvelope = pow(lfo, 1.8)
                    let surf = pink * (0.15 + 1.15 * waveEnvelope)
                    sampleL = surf
                    sampleR = surf * (0.8 + 0.2 * lfo)
                case .libraryCafe:
                    phase1 += twoPi * 174.61 / sampleRate
                    if phase1 > twoPi { phase1 -= twoPi }
                    let crackle: Float = Float.random(in: 0...1) > 0.9985 ? Float.random(in: -0.08...0.08) : 0
                    let warmHum = sin(phase1) * 0.03
                    sampleL = pink * 0.35 + warmHum + crackle
                    sampleR = pink * 0.33 + warmHum - crackle
                }

                for buffer in ablPointer {
                    let buf: UnsafeMutableBufferPointer<Float> = UnsafeMutableBufferPointer(buffer)
                    if frame < buf.count {
                        buf[frame] = sampleL
                    }
                }
                if ablPointer.count > 1 {
                    let bufR = UnsafeMutableBufferPointer<Float>(ablPointer[1])
                    if frame < bufR.count {
                        bufR[frame] = sampleR
                    }
                }
            }
            return noErr
        }

        audioEngine.attach(node)
        audioEngine.connect(node, to: mainMixer, format: format)
        mainMixer.outputVolume = volume

        do {
            try audioEngine.start()
            self.engine = audioEngine
            self.sourceNode = node
            self.isRunning = true
        } catch {
            self.isRunning = false
        }
    }

    public func stop() {
        engine?.stop()
        if let node = sourceNode {
            engine?.detach(node)
        }
        sourceNode = nil
        engine = nil
        isRunning = false
    }
}
