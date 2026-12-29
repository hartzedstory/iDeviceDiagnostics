import SwiftUI
import CoreHaptics
import UIKit

struct HapticsTestView: View {
    @State private var engine: CHHapticEngine?
    @State private var message: String?

    private let capabilities = CHHapticEngine.capabilitiesForHardware()

    var body: some View {
        TestPage(test: .haptics) {
            Section(T("Impact feedback", "Phản hồi va chạm")) {
                hapticRow(T("Light", "Nhẹ"), .light)
                hapticRow(T("Medium", "Vừa"), .medium)
                hapticRow(T("Heavy", "Mạnh"), .heavy)
                hapticRow(T("Soft", "Mềm"), .soft)
                hapticRow(T("Rigid", "Cứng"), .rigid)
            }
            Section(T("Notification feedback", "Phản hồi thông báo")) {
                notificationRow(T("Success", "Thành công"), .success)
                notificationRow(T("Warning", "Cảnh báo"), .warning)
                notificationRow(T("Error", "Lỗi"), .error)
            }
            Section(T("Selection", "Chọn lựa")) {
                Button {
                    UISelectionFeedbackGenerator().selectionChanged()
                } label: {
                    Label(T("Selection feedback", "Rung đổi lựa chọn"), systemImage: "dial.medium")
                }
            }
            Section("Core Haptics") {
                Button {
                    playCustomPattern()
                } label: {
                    Label(T("Custom pattern", "Chuỗi rung tuỳ biến"), systemImage: "waveform.path.ecg")
                }
                Button {
                    playContinuous()
                } label: {
                    Label(T("Continuous 1.5 s", "Rung liên tục 1,5 s"), systemImage: "waveform")
                }
                FactRow(T("Core Haptics", "Core Haptics"), capabilities.supportsHaptics ? T("Yes", "Có") : T("No", "Không"))
                if let message {
                    Text(message).font(.footnote).foregroundStyle(.red)
                }
            }
            Section {
                Text(T("Each level must feel different. Equal levels or a long noise show a weak motor.", "Các mức phải khác nhau rõ. Giống nhau hoặc ù dài là mô-tơ yếu."))
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
        .onAppear(perform: prepareEngine)
        .onDisappear { engine?.stop() }
    }

    private func hapticRow(_ title: String, _ style: UIImpactFeedbackGenerator.FeedbackStyle) -> some View {
        Button {
            let generator = UIImpactFeedbackGenerator(style: style)
            generator.prepare()
            generator.impactOccurred()
        } label: {
            Label(title, systemImage: "hand.tap.fill")
        }
    }

    private func notificationRow(_ title: String, _ type: UINotificationFeedbackGenerator.FeedbackType) -> some View {
        Button {
            UINotificationFeedbackGenerator().notificationOccurred(type)
        } label: {
            Label(title, systemImage: "bell.badge.fill")
        }
    }

    private func prepareEngine() {
        guard capabilities.supportsHaptics else { return }
        do {
            engine = try CHHapticEngine()
            try engine?.start()
        } catch {
            message = T("Core Haptics did not start: \(error.localizedDescription)", "Core Haptics không chạy: \(error.localizedDescription)")
        }
    }

    private func playCustomPattern() {
        guard capabilities.supportsHaptics, let engine else {
            message = T("This device has no Core Haptics", "Máy không hỗ trợ Core Haptics")
            return
        }
        var events: [CHHapticEvent] = []
        for step in 0..<6 {
            let intensity = CHHapticEventParameter(parameterID: .hapticIntensity,
                                                   value: 0.2 + Float(step) * 0.16)
            let sharpness = CHHapticEventParameter(parameterID: .hapticSharpness,
                                                   value: 0.3 + Float(step) * 0.12)
            events.append(CHHapticEvent(eventType: .hapticTransient,
                                        parameters: [intensity, sharpness],
                                        relativeTime: Double(step) * 0.18))
        }
        play(events: events, engine: engine)
    }

    private func playContinuous() {
        guard capabilities.supportsHaptics, let engine else {
            message = T("This device has no Core Haptics", "Máy không hỗ trợ Core Haptics")
            return
        }
        let event = CHHapticEvent(
            eventType: .hapticContinuous,
            parameters: [
                CHHapticEventParameter(parameterID: .hapticIntensity, value: 0.8),
                CHHapticEventParameter(parameterID: .hapticSharpness, value: 0.5)
            ],
            relativeTime: 0,
            duration: 1.5)
        play(events: [event], engine: engine)
    }

    private func play(events: [CHHapticEvent], engine: CHHapticEngine) {
        do {
            let pattern = try CHHapticPattern(events: events, parameters: [])
            let player = try engine.makePlayer(with: pattern)
            try engine.start()
            try player.start(atTime: CHHapticTimeImmediate)
            message = nil
        } catch {
            message = error.localizedDescription
        }
    }
}
