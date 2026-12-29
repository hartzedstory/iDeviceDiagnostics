import SwiftUI
import AVFoundation
import AudioToolbox

struct SilentSwitchTestView: View {
    @State private var playing = false

    var body: some View {
        TestPage(test: .silentSwitch) {
            Section(T("Test procedure", "Cách thử")) {
                Text(T("1. Set the switch to the ring position. Then push the button below.", "1. Gạt sang có chuông, bấm nút dưới."))
                Text(T("2. Set the switch to the silent position. The device must only vibrate.", "2. Gạt sang im lặng. Máy chỉ rung."))
                Text(T("The iPhone 15 Pro and newer have an Action button. Set it to Silent mode.", "iPhone 15 Pro trở lên dùng nút Hành động. Đặt về Im lặng."))
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
            Section {
                Button {
                    playRingtone()
                } label: {
                    Label(T("Play an alert sound", "Phát âm báo"), systemImage: "bell.fill")
                }
                Button {
                    AudioServicesPlaySystemSound(kSystemSoundID_Vibrate)
                } label: {
                    Label(T("Test the vibration", "Rung thử"), systemImage: "iphone.radiowaves.left.and.right")
                }
            }
            Section {
                Text(T("The alert uses a system sound. The silent switch stops it.", "Âm báo dùng âm hệ thống nên theo công tắc im lặng."))
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
    }

    private func playRingtone() {
        try? AVAudioSession.sharedInstance().setCategory(.soloAmbient, mode: .default)
        try? AVAudioSession.sharedInstance().setActive(true)
        // 1304: âm báo hệ thống, bị tắt khi gạt im lặng.
        AudioServicesPlaySystemSound(SystemSoundID(1304))
    }
}
