import SwiftUI

struct DeviceMotionTestView: View {
    @StateObject private var motion = MotionCenter()

    private func degrees(_ radians: Double) -> String {
        String(format: "%+.1f°", radians * 180 / .pi)
    }

    var body: some View {
        TestPage(test: .deviceMotion) {
            Section(T("Attitude", "Tư thế")) {
                FactRow(T("Roll", "Roll"), degrees(motion.roll))
                FactRow(T("Pitch", "Pitch"), degrees(motion.pitch))
                FactRow("Yaw (xoay ngang)", degrees(motion.yaw))
            }
            Section(T("Model", "Mô phỏng")) {
                RoundedRectangle(cornerRadius: 14)
                    .fill(Color.accentColor.gradient)
                    .frame(width: 110, height: 200)
                    .overlay(
                        Image(systemName: "iphone.gen3")
                            .font(.system(size: 60))
                            .foregroundStyle(.white)
                    )
                    .rotation3DEffect(.radians(motion.roll), axis: (x: 0, y: 1, z: 0))
                    .rotation3DEffect(.radians(motion.pitch), axis: (x: 1, y: 0, z: 0))
                    .rotation3DEffect(.radians(-motion.yaw), axis: (x: 0, y: 0, z: 1))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 24)
                    .listRowInsets(EdgeInsets())
            }
            Section(T("Gravity (g)", "Trọng lực (g)")) {
                AxisBar(axis: "X", value: motion.gravity.x, range: 1)
                AxisBar(axis: "Y", value: motion.gravity.y, range: 1)
                AxisBar(axis: "Z", value: motion.gravity.z, range: 1)
            }
            Section(T("User acceleration (g)", "Gia tốc người dùng (g)")) {
                AxisBar(axis: "X", value: motion.userAcceleration.x, range: 2)
                AxisBar(axis: "Y", value: motion.userAcceleration.y, range: 2)
                AxisBar(axis: "Z", value: motion.userAcceleration.z, range: 2)
                FactRow(T("Magnetometer accuracy", "Độ chính xác từ kế"), motion.magneticAccuracy)
            }
            Section {
                Text(T("The model must turn with the device. This data comes from three sensors.", "Khối hình phải xoay theo máy. Dữ liệu từ 3 cảm biến."))
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
        .onAppear { motion.startDeviceMotion() }
        .onDisappear { motion.stopAll() }
    }
}
