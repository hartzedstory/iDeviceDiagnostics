import SwiftUI
import AVFoundation

struct VolumeButtonsTestView: View {
    @StateObject private var watcher = VolumeWatcher()

    var body: some View {
        TestPage(test: .volumeButtons) {
            Section(T("System volume", "Âm lượng")) {
                ProgressView(value: Double(watcher.volume))
                FactRow(T("Value", "Giá trị"), String(format: "%.0f%%", watcher.volume * 100))
                FactRow(T("Volume up count", "Số lần tăng"), "\(watcher.upCount)")
                FactRow(T("Volume down count", "Số lần giảm"), "\(watcher.downCount)")
            }
            Section(T("Log", "Nhật ký")) {
                if watcher.events.isEmpty {
                    Text(T("Push the volume up button and the volume down button.", "Bấm nút tăng và giảm âm lượng."))
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(Array(watcher.events.enumerated()), id: \.offset) { _, entry in
                        Text(entry).font(.system(.footnote, design: .monospaced))
                    }
                }
            }
            Section {
                Button(T("Reset the counter", "Đặt lại bộ đếm")) { watcher.reset() }
                Text(T("If the value does not change, the button is defective. At 0% or 100% the value stays.", "Giá trị không đổi là nút hỏng. Ở 0% hoặc 100% thì không đổi."))
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
        .onAppear { watcher.start() }
        .onDisappear { watcher.stop() }
    }
}

/// Theo dõi âm lượng đầu ra để suy ra việc bấm phím cứng.
final class VolumeWatcher: NSObject, ObservableObject {
    @Published var volume: Float = AVAudioSession.sharedInstance().outputVolume
    @Published var upCount = 0
    @Published var downCount = 0
    @Published var events: [String] = []

    private var observation: NSKeyValueObservation?

    func start() {
        try? AVAudioSession.sharedInstance().setCategory(.ambient, mode: .default)
        try? AVAudioSession.sharedInstance().setActive(true)
        volume = AVAudioSession.sharedInstance().outputVolume
        observation = AVAudioSession.sharedInstance().observe(\.outputVolume, options: [.new, .old]) { [weak self] _, change in
            guard let self, let new = change.newValue else { return }
            DispatchQueue.main.async {
                let old = change.oldValue ?? self.volume
                if new > old { self.upCount += 1 } else if new < old { self.downCount += 1 }
                let direction = new > old ? T("Up ▲", "Tăng ▲") : (new < old ? T("Down ▼", "Giảm ▼") : T("Hold", "Giữ"))
                self.events.insert(String(format: "%@ · %@ %.0f%%",
                                          Date().formatted(date: .omitted, time: .standard),
                                          direction, new * 100), at: 0)
                self.volume = new
            }
        }
    }

    func stop() {
        observation?.invalidate()
        observation = nil
    }

    func reset() {
        upCount = 0
        downCount = 0
        events.removeAll()
    }
}
