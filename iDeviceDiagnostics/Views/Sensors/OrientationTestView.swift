import SwiftUI
import UIKit

struct OrientationTestView: View {
    @State private var current: UIDeviceOrientation = UIDevice.current.orientation
    @State private var seen: Set<String> = []

    private let targets: [(String, UIDeviceOrientation, String)] = [
        (T("Portrait", "Dọc"), .portrait, "iphone"),
        (T("Portrait upside down", "Dọc lộn ngược"), .portraitUpsideDown, "iphone.gen3.badge.exclamationmark"),
        (T("Landscape left", "Ngang trái"), .landscapeLeft, "iphone.landscape"),
        (T("Landscape right", "Ngang phải"), .landscapeRight, "iphone.landscape")
    ]

    var body: some View {
        TestPage(test: .orientation) {
            Section(T("Position now", "Hướng hiện tại")) {
                FactRow(T("Heading", "Hướng"), name(current))
                FactRow(T("Face up / face down", "Ngửa / úp"), current == .faceUp ? T("Face up", "Ngửa") : (current == .faceDown ? T("Face down", "Úp") : T("No", "Không")))
                FactRow(T("Found", "Đã nhận"), T("\(seen.count)/4 positions", "\(seen.count)/4 hướng"))
            }
            Section(T("Positions to test", "Cần thử")) {
                ForEach(targets, id: \.0) { title, orientation, icon in
                    HStack {
                        Image(systemName: icon)
                        Text(title)
                        Spacer()
                        Image(systemName: seen.contains(key(orientation))
                              ? "checkmark.circle.fill" : "circle")
                            .foregroundStyle(seen.contains(key(orientation)) ? .green : .secondary)
                    }
                }
            }
            Section {
                Text(T("Turn the device to all four positions. First set the rotation lock to OFF.", "Xoay máy đủ 4 hướng. Nhớ tắt khoá xoay."))
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                Button(T("Reset the list", "Đặt lại danh sách")) { seen.removeAll() }
            }
        }
        .onAppear {
            UIDevice.current.beginGeneratingDeviceOrientationNotifications()
            current = UIDevice.current.orientation
            record(current)
        }
        .onDisappear {
            UIDevice.current.endGeneratingDeviceOrientationNotifications()
        }
        .onReceive(NotificationCenter.default.publisher(
            for: UIDevice.orientationDidChangeNotification)) { _ in
            current = UIDevice.current.orientation
            record(current)
        }
    }

    private func record(_ orientation: UIDeviceOrientation) {
        if targets.contains(where: { $0.1 == orientation }) {
            seen.insert(key(orientation))
        }
    }

    private func key(_ orientation: UIDeviceOrientation) -> String { "\(orientation.rawValue)" }

    private func name(_ orientation: UIDeviceOrientation) -> String {
        switch orientation {
        case .portrait:           return T("Portrait", "Dọc")
        case .portraitUpsideDown: return T("Portrait upside down", "Dọc lộn ngược")
        case .landscapeLeft:      return T("Landscape left", "Ngang trái")
        case .landscapeRight:     return T("Landscape right", "Ngang phải")
        case .faceUp:             return T("Face up", "Ngửa")
        case .faceDown:           return T("Face down", "Úp")
        default:                  return T("Unknown", "Không rõ")
        }
    }
}
