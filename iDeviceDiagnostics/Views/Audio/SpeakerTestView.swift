import SwiftUI
import AVFoundation

struct SpeakerTestView: View {
    @StateObject private var tone = ToneGenerator()

    var body: some View {
        TestPage(test: .speaker) {
            Section(T("Test tone", "Âm thử")) {
                Picker(T("Channel", "Kênh"), selection: $tone.channel) {
                    ForEach(ToneGenerator.Channel.allCases) { channel in
                        Text(channel.title).tag(channel)
                    }
                }
                .pickerStyle(.segmented)

                Button {
                    tone.toggle()
                } label: {
                    Label(tone.isPlaying ? T("Stop", "Dừng") : T("Play \(Int(tone.frequency)) Hz", "Phát \(Int(tone.frequency)) Hz"),
                          systemImage: tone.isPlaying ? "stop.fill" : "play.fill")
                }
                .tint(tone.isPlaying ? .red : .accentColor)
            }

            Section(T("Frequency", "Tần số")) {
                Slider(value: $tone.frequency, in: 50...15000) {
                    Text(T("Frequency", "Tần số"))
                } minimumValueLabel: {
                    Text("50")
                } maximumValueLabel: {
                    Text("15k")
                }
                FactRow(T("Frequency", "Tần số"), "\(Int(tone.frequency)) Hz")
                HStack {
                    ForEach([100, 440, 1000, 4000, 10000], id: \.self) { value in
                        Button("\(value < 1000 ? "\(value)" : "\(value / 1000)k")") {
                            tone.frequency = Double(value)
                        }
                        .buttonStyle(.bordered)
                        .controlSize(.small)
                    }
                }
            }

            Section(T("Status", "Trạng thái")) {
                FactRow(T("Current output", "Đầu ra"), AudioRouteInfo.currentOutputDescription)
                FactRow(T("System volume", "Âm lượng"),
                        String(format: "%.0f%%", AVAudioSession.sharedInstance().outputVolume * 100))
                if let error = tone.lastError {
                    Text(error).foregroundStyle(.red).font(.footnote)
                }
            }

            Section {
                Text(T("Listen to each channel. A noisy or a silent channel shows a defective speaker.", "Nghe từng kênh. Rè hoặc mất tiếng là loa lỗi."))
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
        .onDisappear { tone.stop() }
    }
}
