import SwiftUI
import AVFoundation

struct ReceiverTestView: View {
    @StateObject private var tone = ToneGenerator()

    var body: some View {
        TestPage(test: .receiver) {
            Section(T("Earpiece output", "Phát ở loa thoại")) {
                Button {
                    tone.useReceiver = true
                    tone.toggle()
                } label: {
                    Label(tone.isPlaying ? T("Stop", "Dừng") : T("Play a test tone", "Phát âm thử"),
                          systemImage: tone.isPlaying ? "stop.fill" : "play.fill")
                }
                .tint(tone.isPlaying ? .red : .accentColor)
                FactRow(T("Frequency", "Tần số"), "\(Int(tone.frequency)) Hz")
                Slider(value: $tone.frequency, in: 200...4000)
            }
            Section(T("Status", "Trạng thái")) {
                FactRow(T("Current output", "Đầu ra"), AudioRouteInfo.currentOutputDescription)
            }
            Section {
                Text(T("Put your ear on the top of the screen. The sound must be clear.", "Đưa tai lên cạnh trên màn hình. Tiếng phải rõ."))
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
        .onDisappear { tone.stop() }
    }
}
