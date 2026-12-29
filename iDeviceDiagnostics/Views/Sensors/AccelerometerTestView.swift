import SwiftUI

struct AccelerometerTestView: View {
    @StateObject private var motion = MotionCenter()

    var body: some View {
        TestPage(test: .accelerometer) {
            Section(T("Axis values (g)", "Giá trị 3 trục (g)")) {
                AxisBar(axis: "X", value: motion.acceleration.x, range: 2)
                AxisBar(axis: "Y", value: motion.acceleration.y, range: 2)
                AxisBar(axis: "Z", value: motion.acceleration.z, range: 2)
                FactRow(T("Magnitude", "Độ lớn"), String(format: "%.3f g", motion.acceleration.magnitude))
                FactRow(T("Sensor ready", "Cảm biến sẵn sàng"), motion.accelerometerAvailable ? T("Yes", "Có") : T("No", "Không"))
            }
            Section(T("Bubble level", "Nivô bong bóng")) {
                BubbleLevel(x: motion.acceleration.x, y: motion.acceleration.y)
                    .frame(height: 220)
                    .listRowInsets(EdgeInsets())
            }
            Section {
                Text(T("Put the device on a flat surface. X and Y must be near 0. Z must be near -1.", "Đặt máy trên mặt phẳng. X, Y gần 0; Z gần -1."))
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
        .onAppear { motion.startAccelerometer() }
        .onDisappear { motion.stopAll() }
    }
}

private struct BubbleLevel: View {
    let x: Double
    let y: Double

    var body: some View {
        GeometryReader { geo in
            let size = min(geo.size.width, geo.size.height) - 20
            let radius = size / 2
            let offsetX = CGFloat(max(-1, min(1, x))) * radius * 0.85
            let offsetY = CGFloat(max(-1, min(1, y))) * radius * 0.85
            ZStack {
                Circle().stroke(.quaternary, lineWidth: 2)
                Circle().stroke(.quaternary, lineWidth: 1).frame(width: size * 0.3, height: size * 0.3)
                Path { path in
                    path.move(to: CGPoint(x: -radius, y: 0))
                    path.addLine(to: CGPoint(x: radius, y: 0))
                    path.move(to: CGPoint(x: 0, y: -radius))
                    path.addLine(to: CGPoint(x: 0, y: radius))
                }
                .offset(x: radius, y: radius)
                .stroke(.quaternary, lineWidth: 1)
                Circle()
                    .fill(abs(x) < 0.03 && abs(y) < 0.03 ? Color.green : Color.accentColor)
                    .frame(width: 28, height: 28)
                    .offset(x: offsetX, y: -offsetY)
                    .animation(.interactiveSpring, value: offsetX)
            }
            .frame(width: size, height: size)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
}
