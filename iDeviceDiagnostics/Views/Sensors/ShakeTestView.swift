import SwiftUI
import UIKit

struct ShakeTestView: View {
    @State private var count = 0
    @State private var lastTime: Date?

    var body: some View {
        TestPage(test: .shake) {
            Section(T("Result", "Kết quả")) {
                HStack {
                    Image(systemName: "iphone.gen3.radiowaves.left.and.right")
                        .font(.largeTitle)
                        .foregroundStyle(count > 0 ? Color.green : Color.secondary)
                    VStack(alignment: .leading) {
                        Text(T("\(count) shakes found", "Nhận \(count) lần lắc")).font(.headline)
                        Text(lastTime.map { T("Last: ", "Gần nhất: ") + $0.formatted(date: .omitted, time: .standard) }
                             ?? T("No shake found", "Chưa nhận được lần nào"))
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                }
                .padding(.vertical, 4)
            }
            Section {
                Text(T("Shake the device from side to side. iOS finds this movement with the accelerometer.", "Lắc máy ngang dứt khoát. iOS nhận qua gia tốc kế."))
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                Button(T("Reset", "Đặt lại")) { count = 0; lastTime = nil }
            }
        }
        .background(ShakeDetector {
            count += 1
            lastTime = Date()
            UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        })
    }
}

/// Bắt cử chỉ lắc bằng một view controller nhận sự kiện motion.
struct ShakeDetector: UIViewControllerRepresentable {
    let onShake: () -> Void

    func makeUIViewController(context: Context) -> ShakeViewController {
        let controller = ShakeViewController()
        controller.onShake = onShake
        return controller
    }

    func updateUIViewController(_ uiViewController: ShakeViewController, context: Context) {
        uiViewController.onShake = onShake
    }

    final class ShakeViewController: UIViewController {
        var onShake: (() -> Void)?

        override var canBecomeFirstResponder: Bool { true }

        override func viewDidAppear(_ animated: Bool) {
            super.viewDidAppear(animated)
            becomeFirstResponder()
        }

        override func motionEnded(_ motion: UIEvent.EventSubtype, with event: UIEvent?) {
            if motion == .motionShake { onShake?() }
        }
    }
}
