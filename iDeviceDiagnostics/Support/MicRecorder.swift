import AVFoundation
import Foundation

/// Ghi âm thử, đo mức tín hiệu và phát lại để kiểm tra micro.
final class MicRecorder: NSObject, ObservableObject {

    enum Phase: Equatable {
        case idle
        case denied
        case recording
        case recorded
        case playing
        case failed(String)
    }

    @Published private(set) var phase: Phase = .idle
    @Published private(set) var level: Double = 0        // 0...1
    @Published private(set) var peakLevel: Double = 0
    @Published private(set) var duration: TimeInterval = 0

    private var recorder: AVAudioRecorder?
    private var player: AVAudioPlayer?
    private var timer: Timer?
    private lazy var fileURL = FileManager.default.temporaryDirectory
        .appendingPathComponent("mic-test.m4a")

    var isBusy: Bool { phase == .recording || phase == .playing }

    func requestPermission() {
        AVAudioApplication.requestRecordPermission { [weak self] granted in
            DispatchQueue.main.async {
                self?.phase = granted ? .idle : .denied
            }
        }
    }

    func startRecording() {
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playAndRecord, mode: .measurement, options: [.defaultToSpeaker])
            try session.setActive(true)

            let settings: [String: Any] = [
                AVFormatIDKey: Int(kAudioFormatMPEG4AAC),
                AVSampleRateKey: 44100,
                AVNumberOfChannelsKey: 1,
                AVEncoderAudioQualityKey: AVAudioQuality.high.rawValue
            ]
            let recorder = try AVAudioRecorder(url: fileURL, settings: settings)
            recorder.isMeteringEnabled = true
            recorder.delegate = self
            recorder.record()
            self.recorder = recorder
            peakLevel = 0
            phase = .recording
            startTimer()
        } catch {
            phase = .failed(error.localizedDescription)
        }
    }

    func stopRecording() {
        recorder?.stop()
        duration = recorder?.currentTime ?? duration
        recorder = nil
        stopTimer()
        level = 0
        phase = .recorded
    }

    func playBack() {
        guard FileManager.default.fileExists(atPath: fileURL.path) else { return }
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playback, mode: .default, options: [])
            try session.setActive(true)
            let player = try AVAudioPlayer(contentsOf: fileURL)
            player.delegate = self
            player.isMeteringEnabled = true
            player.play()
            self.player = player
            phase = .playing
            startTimer()
        } catch {
            phase = .failed(error.localizedDescription)
        }
    }

    func stopPlayback() {
        player?.stop()
        player = nil
        stopTimer()
        level = 0
        phase = .recorded
    }

    // MARK: - Đo mức

    private func startTimer() {
        stopTimer()
        let timer = Timer(timeInterval: 0.05, repeats: true) { [weak self] _ in
            self?.tick()
        }
        RunLoop.main.add(timer, forMode: .common)
        self.timer = timer
    }

    private func stopTimer() {
        timer?.invalidate()
        timer = nil
    }

    private func tick() {
        if let recorder {
            recorder.updateMeters()
            level = Self.normalize(recorder.averagePower(forChannel: 0))
            peakLevel = max(peakLevel, Self.normalize(recorder.peakPower(forChannel: 0)))
            duration = recorder.currentTime
        } else if let player {
            player.updateMeters()
            level = Self.normalize(player.averagePower(forChannel: 0))
        }
    }

    /// Đổi dB (-160...0) sang thang 0...1.
    private static func normalize(_ decibels: Float) -> Double {
        let floorDb: Float = -60
        guard decibels.isFinite else { return 0 }
        let clamped = max(floorDb, min(0, decibels))
        return Double((clamped - floorDb) / -floorDb)
    }
}

extension MicRecorder: AVAudioRecorderDelegate, AVAudioPlayerDelegate {
    func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        stopPlayback()
    }

    func audioRecorderEncodeErrorDidOccur(_ recorder: AVAudioRecorder, error: Error?) {
        phase = .failed(error?.localizedDescription ?? T("Record error", "Lỗi ghi âm"))
    }
}
