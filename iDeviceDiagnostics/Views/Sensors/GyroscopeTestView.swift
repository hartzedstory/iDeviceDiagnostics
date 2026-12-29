import SwiftUI

struct GyroscopeTestView: View {
    @StateObject private var motion = MotionCenter()
    @State private var peak: Double = 0

    var body: some View {
        TestPage(test: .gyroscope) {
            Section(T("Rotation speed (rad/s)", "Tốc độ quay (rad/s)")) {
                AxisBar(axis: "X", value: motion.rotationRate.x, range: 6)
                AxisBar(axis: "Y", value: motion.rotationRate.y, range: 6)
                AxisBar(axis: "Z", value: motion.rotationRate.z, range: 6)
                FactRow(T("Magnitude", "Độ lớn"), String(format: "%.3f rad/s", motion.rotationRate.magnitude))
                FactRow(T("Peak", "Đỉnh"), String(format: "%.3f rad/s", peak))
                FactRow(T("Sensor ready", "Cảm biến sẵn sàng"), motion.gyroAvailable ? T("Yes", "Có") : T("No", "Không"))
            }
            Section {
                Button(T("Reset the peak", "Đặt lại đỉnh")) { peak = 0 }
                Text(T("Turn the device on each axis. At rest all the values must be near 0.", "Xoay máy quanh từng trục. Để yên thì mọi giá trị gần 0."))
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
        .onAppear { motion.startGyro() }
        .onDisappear { motion.stopAll() }
        .onChange(of: motion.rotationRate.magnitude) { _, value in
            peak = max(peak, value)
        }
    }
}
