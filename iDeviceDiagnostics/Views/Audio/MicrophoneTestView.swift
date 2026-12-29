import SwiftUI
import AVFoundation

struct MicrophoneTestView: View {
    @StateObject private var recorder = MicRecorder()

    var body: some View {
        TestPage(test: .microphone) {
            Section(T("Signal level", "Mức tín hiệu")) {
                VStack(alignment: .leading, spacing: 8) {
                    ProgressView(value: recorder.level)
                        .tint(recorder.level > 0.75 ? .red : .green)
                    HStack {
                        Text(String(format: T("Now %.0f%%", "Hiện tại %.0f%%"), recorder.level * 100))
                        Spacer()
                        Text(String(format: T("Peak %.0f%%", "Đỉnh %.0f%%"), recorder.peakLevel * 100))
                    }
                    .font(.caption.monospacedDigit())
                    .foregroundStyle(.secondary)
                }
                .padding(.vertical, 4)
                FactRow(T("Length", "Thời lượng"), String(format: T("%.1f s", "%.1f giây"), recorder.duration))
            }

            Section(T("Controls", "Điều khiển")) {
                switch recorder.phase {
                case .recording:
                    Button(role: .destructive) {
                        recorder.stopRecording()
                    } label: {
                        Label(T("Stop the record", "Dừng ghi"), systemImage: "stop.circle.fill")
                    }
                case .playing:
                    Button(role: .destructive) {
                        recorder.stopPlayback()
                    } label: {
                        Label(T("Stop the playback", "Dừng phát"), systemImage: "stop.circle.fill")
                    }
                case .denied:
                    Label(T("The microphone permission is not given. Open Settings.", "Chưa cấp quyền micro. Mở Cài đặt."), systemImage: "mic.slash")
                        .foregroundStyle(.red)
                    Button(T("Open Settings", "Mở Cài đặt")) {
                        if let url = URL(string: UIApplication.openSettingsURLString) {
                            UIApplication.shared.open(url)
                        }
                    }
                default:
                    Button {
                        recorder.startRecording()
                    } label: {
                        Label(T("Start the record", "Ghi âm"), systemImage: "record.circle")
                    }
                    if recorder.phase == .recorded {
                        Button {
                            recorder.playBack()
                        } label: {
                            Label(T("Play it again", "Nghe lại"), systemImage: "play.circle")
                        }
                    }
                }
                if case let .failed(message) = recorder.phase {
                    Text(message).font(.footnote).foregroundStyle(.red)
                }
            }

            Section {
                Text(T("Speak to the bottom microphone. Then play the sound again. The sound must be clear.", "Nói vào micro đáy máy rồi nghe lại. Tiếng phải rõ."))
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
        .onAppear { recorder.requestPermission() }
        .onDisappear {
            if recorder.phase == .recording { recorder.stopRecording() }
            if recorder.phase == .playing { recorder.stopPlayback() }
        }
    }
}
