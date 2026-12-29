import SwiftUI
import AudioToolbox
import CoreHaptics

struct VibrationTestView: View {
    @State private var pulses = 0

    var body: some View {
        TestPage(test: .vibration) {
            Section(T("System vibration", "Rung hệ thống")) {
                Button {
                    AudioServicesPlaySystemSound(kSystemSoundID_Vibrate)
                    pulses += 1
                } label: {
                    Label(T("One pulse", "Rung 1 nhịp"), systemImage: "iphone.radiowaves.left.and.right")
                }
                Button {
                    burst(count: 3)
                } label: {
                    Label(T("Three pulses", "Rung 3 nhịp"), systemImage: "waveform.path")
                }
                Button {
                    AudioServicesPlaySystemSound(SystemSoundID(kSystemSoundID_Vibrate))
                    AudioServicesPlaySystemSound(SystemSoundID(1519)) // peek
                    pulses += 1
                } label: {
                    Label(T("Peek pulse", "Rung nhẹ Peek"), systemImage: "hand.tap")
                }
                FactRow(T("Pulses sent", "Số lần rung"), "\(pulses)")
            }
            Section(T("Hardware", "Phần cứng")) {
                FactRow(T("Haptics", "Haptic"), CHHapticEngine.capabilitiesForHardware().supportsHaptics ? T("Yes", "Có") : T("No", "Không"))
                FactRow(T("Audio haptics", "Rung theo âm thanh"), CHHapticEngine.capabilitiesForHardware().supportsAudio ? T("Yes", "Có") : T("No", "Không"))
            }
            Section {
                Text(T("The vibration must be equal and quiet. Settings can stop the vibration in silent mode.", "Rung phải đều, không lạch cạch. Cài đặt có thể tắt rung khi im lặng."))
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
    }

    private func burst(count: Int) {
        for index in 0..<count {
            DispatchQueue.main.asyncAfter(deadline: .now() + Double(index) * 0.6) {
                AudioServicesPlaySystemSound(kSystemSoundID_Vibrate)
                pulses += 1
            }
        }
    }
}
