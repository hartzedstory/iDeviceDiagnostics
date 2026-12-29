import SwiftUI
import AVFoundation

/// Đọc mô tả đường ra âm thanh hiện tại.
enum AudioRouteInfo {
    static var currentOutputDescription: String {
        let outputs = AVAudioSession.sharedInstance().currentRoute.outputs
        guard !outputs.isEmpty else { return T("Unknown", "Không rõ") }
        return outputs.map { "\(friendlyName($0.portType)) — \($0.portName)" }.joined(separator: ", ")
    }

    static var currentInputDescription: String {
        let inputs = AVAudioSession.sharedInstance().currentRoute.inputs
        guard !inputs.isEmpty else { return T("No input", "Không có đầu vào") }
        return inputs.map { "\(friendlyName($0.portType)) — \($0.portName)" }.joined(separator: ", ")
    }

    static func friendlyName(_ port: AVAudioSession.Port) -> String {
        switch port {
        case .builtInSpeaker:   return T("Speaker", "Loa ngoài")
        case .builtInReceiver:  return T("Earpiece", "Loa thoại")
        case .builtInMic:       return T("Internal microphone", "Micro máy")
        case .headphones:       return T("Wired headphones", "Tai nghe dây")
        case .headsetMic:       return T("Headset microphone", "Micro tai nghe")
        case .bluetoothA2DP:    return "Bluetooth A2DP"
        case .bluetoothHFP:     return T("Bluetooth headset", "Tai nghe Bluetooth")
        case .bluetoothLE:      return "Bluetooth LE"
        case .airPlay:          return "AirPlay"
        case .carAudio:         return T("Car audio", "Âm thanh xe")
        case .usbAudio:         return "USB Audio"
        case .HDMI:             return "HDMI"
        case .lineOut:          return "Line out"
        default:                return port.rawValue
        }
    }
}

struct AudioRouteTestView: View {
    @State private var output = AudioRouteInfo.currentOutputDescription
    @State private var input = AudioRouteInfo.currentInputDescription
    @State private var log: [String] = []

    var body: some View {
        TestPage(test: .audioRoute) {
            Section(T("Current", "Hiện tại")) {
                FactRow(T("Output", "Đầu ra"), output)
                FactRow(T("Input", "Đầu vào"), input)
                FactRow(T("Output channels", "Số kênh ra"), "\(AVAudioSession.sharedInstance().outputNumberOfChannels)")
            }
            Section(T("Change log", "Nhật ký")) {
                if log.isEmpty {
                    Text(T("Connect or disconnect the headphones. The changes show here.", "Cắm hoặc rút tai nghe. Thay đổi hiện ở đây."))
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(Array(log.enumerated()), id: \.offset) { _, entry in
                        Text(entry).font(.system(.footnote, design: .monospaced))
                    }
                }
            }
            Section {
                Text(T("If the list does not change, the connector or the audio chip is defective.", "Danh sách không đổi: cổng hoặc chip âm thanh lỗi."))
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
        .onAppear { refresh() }
        .onReceive(NotificationCenter.default.publisher(
            for: AVAudioSession.routeChangeNotification)) { note in
            refresh()
            let reason = (note.userInfo?[AVAudioSessionRouteChangeReasonKey] as? UInt)
                .flatMap { AVAudioSession.RouteChangeReason(rawValue: $0) }
            log.insert("\(Date().formatted(date: .omitted, time: .standard)) · \(reasonText(reason)) → \(output)", at: 0)
        }
    }

    private func refresh() {
        try? AVAudioSession.sharedInstance().setActive(true)
        output = AudioRouteInfo.currentOutputDescription
        input = AudioRouteInfo.currentInputDescription
    }

    private func reasonText(_ reason: AVAudioSession.RouteChangeReason?) -> String {
        switch reason {
        case .newDeviceAvailable:       return T("New device connected", "Cắm thiết bị")
        case .oldDeviceUnavailable:     return T("Device removed", "Rút thiết bị")
        case .categoryChange:           return T("Category changed", "Đổi category")
        case .override:                 return T("Output override", "Ghi đè đầu ra")
        case .wakeFromSleep:            return T("Wake from sleep", "Thức sau khi ngủ")
        case .noSuitableRouteForCategory: return T("No applicable route", "Không có đường phù hợp")
        case .routeConfigurationChange: return T("Configuration changed", "Đổi cấu hình")
        default:                        return T("Change", "Thay đổi")
        }
    }
}
