import SwiftUI

struct MagnetometerTestView: View {
    @StateObject private var motion = MotionCenter()

    var body: some View {
        TestPage(test: .magnetometer) {
            Section(T("Magnetic field (µT)", "Từ trường (µT)")) {
                AxisBar(axis: "X", value: motion.magneticField.x, range: 200)
                AxisBar(axis: "Y", value: motion.magneticField.y, range: 200)
                AxisBar(axis: "Z", value: motion.magneticField.z, range: 200)
                FactRow(T("Total field", "Tổng cường độ"), String(format: "%.1f µT", motion.magneticField.magnitude))
                FactRow(T("Sensor ready", "Cảm biến sẵn sàng"), motion.magnetometerAvailable ? T("Yes", "Có") : T("No", "Không"))
            }
            Section {
                Text(T("The earth field is 25 to 65 µT. A magnet must increase the value.", "Từ trường Trái Đất 25–65 µT. Nam châm phải làm giá trị tăng."))
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
        .onAppear { motion.startMagnetometer() }
        .onDisappear { motion.stopAll() }
    }
}
