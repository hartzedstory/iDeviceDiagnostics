import SwiftUI
import AVFoundation

struct TorchTestView: View {
    @State private var isOn = false
    @State private var level: Double = 1.0
    @State private var message: String?

    private var device: AVCaptureDevice? {
        AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back)
    }

    var body: some View {
        TestPage(test: .torch) {
            Section(T("Controls", "Điều khiển")) {
                Toggle(T("Set the flashlight to ON", "Bật đèn"), isOn: $isOn)
                    .onChange(of: isOn) { _, value in apply(on: value, level: level) }
                    .disabled(device?.hasTorch != true)

                VStack(alignment: .leading) {
                    Text(T("Level: \(Int(level * 100))%", "Cường độ: \(Int(level * 100))%"))
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                    Slider(value: $level, in: 0.05...1.0)
                        .onChange(of: level) { _, value in
                            if isOn { apply(on: true, level: value) }
                        }
                }
                Button {
                    strobe()
                } label: {
                    Label(T("Flash 5 times", "Nháy 5 lần"), systemImage: "bolt.badge.a")
                }
                .disabled(device?.hasTorch != true)
            }
            Section(T("Hardware", "Phần cứng")) {
                FactRow(T("Flashlight", "Đèn pin"), device?.hasTorch == true ? T("Yes", "Có") : T("No", "Không"))
                FactRow(T("Photo flash", "Flash chụp ảnh"), device?.hasFlash == true ? T("Yes", "Có") : T("No", "Không"))
                FactRow(T("Active", "Đang bật"), device?.isTorchActive == true ? T("Yes", "Có") : T("No", "Không"))
                if let message {
                    Text(message).font(.footnote).foregroundStyle(.red)
                }
            }
            Section {
                Text(T("Look at the light. It must be stable. The light goes off if the device is too hot.", "Đèn phải sáng đều. Máy quá nóng thì đèn tự tắt."))
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
        .onDisappear { apply(on: false, level: level) }
    }

    private func apply(on: Bool, level: Double) {
        guard let device, device.hasTorch else {
            message = T("The device has no flashlight", "Máy không có đèn pin")
            return
        }
        do {
            try device.lockForConfiguration()
            if on {
                try device.setTorchModeOn(level: Float(min(max(level, 0.05), 1.0)))
            } else {
                device.torchMode = .off
            }
            device.unlockForConfiguration()
            message = nil
        } catch {
            message = error.localizedDescription
        }
    }

    private func strobe() {
        for index in 0..<10 {
            DispatchQueue.main.asyncAfter(deadline: .now() + Double(index) * 0.2) {
                apply(on: index % 2 == 0, level: level)
                if index == 9 { isOn = false }
            }
        }
    }
}
