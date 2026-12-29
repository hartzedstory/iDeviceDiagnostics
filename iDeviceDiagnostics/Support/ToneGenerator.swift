import AVFoundation
import Foundation

/// Sinh âm sin theo thời gian thực để thử loa, có chọn kênh trái / phải.
final class ToneGenerator: ObservableObject {

    enum Channel: String, CaseIterable, Identifiable {
        case left, right, both
        var id: String { rawValue }
        var title: String {
            switch self {
            case .left:  return T("Left", "Trái")
            case .right: return T("Right", "Phải")
            case .both:  return T("Both", "Cả hai")
            }
        }
    }

    @Published var isPlaying = false
    @Published var frequency: Double = 1000 {
        didSet { renderFrequency = frequency }
    }
    @Published var channel: Channel = .both {
        didSet { renderChannel = channel }
    }
    @Published var lastError: String?

    /// Đưa tiếng ra loa thoại thay vì loa ngoài.
    var useReceiver = false

    private let engine = AVAudioEngine()
    private var sourceNode: AVAudioSourceNode?
    private var phase: Double = 0
    private var renderFrequency: Double = 1000
    private var renderChannel: Channel = .both

    func toggle() {
        isPlaying ? stop() : start()
    }

    func start() {
        guard !isPlaying else { return }
        renderFrequency = frequency
        renderChannel = channel
        do {
            let session = AVAudioSession.sharedInstance()
            if useReceiver {
                try session.setCategory(.playAndRecord, mode: .voiceChat, options: [])
                try session.setActive(true)
                try session.overrideOutputAudioPort(.none)
            } else {
                try session.setCategory(.playback, mode: .default, options: [])
                try session.setActive(true)
            }

            let sampleRate = max(8000, engine.outputNode.outputFormat(forBus: 0).sampleRate)
            guard let format = AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: 2) else {
                lastError = T("The audio format is not available", "Không tạo được định dạng âm thanh")
                return
            }

            let node = AVAudioSourceNode { [weak self] _, _, frameCount, audioBufferList in
                guard let self else { return noErr }
                let buffers = UnsafeMutableAudioBufferListPointer(audioBufferList)
                let increment = 2.0 * Double.pi * self.renderFrequency / sampleRate
                let channel = self.renderChannel
                for frame in 0..<Int(frameCount) {
                    let sample = Float(sin(self.phase) * 0.45)
                    self.phase += increment
                    if self.phase > 2.0 * Double.pi { self.phase -= 2.0 * Double.pi }
                    for (index, buffer) in buffers.enumerated() {
                        guard let pointer = buffer.mData?.assumingMemoryBound(to: Float.self) else { continue }
                        let gain: Float
                        switch channel {
                        case .both:  gain = 1
                        case .left:  gain = index == 0 ? 1 : 0
                        case .right: gain = index == 1 ? 1 : 0
                        }
                        pointer[frame] = sample * gain
                    }
                }
                return noErr
            }

            engine.attach(node)
            engine.connect(node, to: engine.mainMixerNode, format: format)
            sourceNode = node
            try engine.start()
            isPlaying = true
            lastError = nil
        } catch {
            lastError = error.localizedDescription
            isPlaying = false
        }
    }

    func stop() {
        engine.stop()
        if let node = sourceNode {
            engine.detach(node)
            sourceNode = nil
        }
        isPlaying = false
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
    }

    deinit {
        engine.stop()
    }
}
