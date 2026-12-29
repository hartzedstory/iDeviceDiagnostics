import SwiftUI
import UIKit

struct ProximityTestView: View {
    @State private var isNear = false
    @State private var triggerCount = 0
    @State private var supported = false

    var body: some View {
        TestPage(test: .proximity) {
            Section(T("Status", "Trạng thái")) {
                HStack {
                    Image(systemName: isNear ? "hand.raised.fill" : "hand.raised.slash")
                        .font(.largeTitle)
                        .foregroundStyle(isNear ? Color.green : Color.secondary)
                    VStack(alignment: .leading) {
                        Text(isNear ? T("Covered", "Có vật che") : T("Not covered", "Không che"))
                            .font(.headline)
                        Text(T("Triggers: \(triggerCount)", "Số lần: \(triggerCount)"))
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                }
                .padding(.vertical, 4)
                FactRow(T("Sensor enabled", "Cảm biến bật được"), supported ? T("Yes", "Có") : T("No", "Không"))
            }
            Section {
                Text(T("Put your hand on the earpiece. The screen must go off.", "Che vùng loa thoại. Màn hình phải tắt."))
                Text(T("This sensor stops the screen during a call.", "Cảm biến này tắt màn hình khi nghe gọi."))
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
            Section {
                Button(T("Reset the counter", "Đặt lại bộ đếm")) { triggerCount = 0 }
            }
        }
        .onAppear {
            UIDevice.current.isProximityMonitoringEnabled = true
            supported = UIDevice.current.isProximityMonitoringEnabled
            isNear = UIDevice.current.proximityState
        }
        .onDisappear {
            UIDevice.current.isProximityMonitoringEnabled = false
        }
        .onReceive(NotificationCenter.default.publisher(
            for: UIDevice.proximityStateDidChangeNotification)) { _ in
            isNear = UIDevice.current.proximityState
            if isNear { triggerCount += 1 }
        }
    }
}
