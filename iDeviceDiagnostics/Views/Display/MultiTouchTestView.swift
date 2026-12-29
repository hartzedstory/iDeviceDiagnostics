import SwiftUI

struct MultiTouchTestView: View {
    @State private var touches: [TouchInfo] = []
    @State private var maxObserved = 0

    var body: some View {
        TestPage(test: .multiTouch) {
            Section(T("Result", "Kết quả")) {
                FactRow(T("Fingers now", "Số ngón chạm"), "\(touches.count)")
                FactRow(T("Maximum found", "Tối đa ghi nhận"), "\(maxObserved)")
                Text(T("An iPhone accepts five touch points. Put five fingers in the area below.", "iPhone nhận tối đa 5 điểm chạm. Đặt 5 ngón vào vùng dưới."))
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
            Section(T("Test area", "Vùng thử")) {
                ZStack {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color.gray.opacity(0.12))
                    ForEach(touches) { touch in
                        Circle()
                            .fill(Color.accentColor.opacity(0.35))
                            .overlay(Circle().stroke(Color.accentColor, lineWidth: 2))
                            .frame(width: 64, height: 64)
                            .position(touch.location)
                            .overlay(
                                Text("\(touch.id + 1)")
                                    .font(.caption.bold())
                                    .position(touch.location)
                            )
                    }
                    TouchTrackerView { samples in
                        touches = samples
                        maxObserved = max(maxObserved, samples.count)
                    }
                    if touches.isEmpty {
                        Text(T("Put your fingers here", "Đặt ngón tay vào đây"))
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                }
                .frame(height: 320)
                .listRowInsets(EdgeInsets())
            }
            Section {
                Button(T("Reset the counter", "Đặt lại bộ đếm")) { maxObserved = touches.count }
            }
        }
    }
}
