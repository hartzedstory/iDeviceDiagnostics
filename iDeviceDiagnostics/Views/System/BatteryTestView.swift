import SwiftUI
import UIKit

struct BatteryTestView: View {
    @State private var level: Float = 0
    @State private var state: UIDevice.BatteryState = .unknown
    @State private var lowPower = ProcessInfo.processInfo.isLowPowerModeEnabled

    var body: some View {
        TestPage(test: .battery) {
            Section("Pin") {
                HStack {
                    Image(systemName: icon)
                        .font(.largeTitle)
                        .foregroundStyle(level < 0.2 ? Color.red : Color.green)
                    VStack(alignment: .leading) {
                        Text(level >= 0 ? String(format: "%.0f%%", level * 100) : T("No data", "Không đọc được"))
                            .font(.title2.bold())
                            .monospacedDigit()
                        Text(stateText).font(.footnote).foregroundStyle(.secondary)
                    }
                }
                .padding(.vertical, 4)
                ProgressView(value: Double(max(0, level)))
            }
            Section(T("Details", "Chi tiết")) {
                FactRow(T("Charge state", "Trạng thái sạc"), stateText)
                FactRow(T("Low power mode", "Nguồn thấp"), lowPower ? T("On", "Bật") : T("Off", "Tắt"))
                FactRow(T("Battery monitor", "Theo dõi pin"), UIDevice.current.isBatteryMonitoringEnabled ? T("On", "Bật") : T("Off", "Tắt"))
            }
            Section {
                Button(T("Open Settings > Battery > Battery Health", "Mở Cài đặt > Pin > Tình trạng pin")) {
                    if let url = URL(string: UIApplication.openSettingsURLString) {
                        UIApplication.shared.open(url)
                    }
                }
                Text(T("Connect and disconnect the charger. The state must change. iOS keeps the battery health in Settings.", "Cắm và rút sạc. Trạng thái phải đổi. Tình trạng pin xem trong Cài đặt."))
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
        .onAppear {
            UIDevice.current.isBatteryMonitoringEnabled = true
            refresh()
        }
        .onReceive(NotificationCenter.default.publisher(
            for: UIDevice.batteryLevelDidChangeNotification)) { _ in refresh() }
        .onReceive(NotificationCenter.default.publisher(
            for: UIDevice.batteryStateDidChangeNotification)) { _ in refresh() }
        .onReceive(NotificationCenter.default.publisher(
            for: .NSProcessInfoPowerStateDidChange)) { _ in
            lowPower = ProcessInfo.processInfo.isLowPowerModeEnabled
        }
    }

    private func refresh() {
        level = UIDevice.current.batteryLevel
        state = UIDevice.current.batteryState
    }

    private var stateText: String {
        switch state {
        case .charging: return T("Charge in progress", "Đang sạc")
        case .full:     return T("Full", "Đầy")
        case .unplugged: return T("On battery", "Dùng pin")
        default:        return T("Unknown", "Không rõ")
        }
    }

    private var icon: String {
        switch state {
        case .charging, .full: return "battery.100percent.bolt"
        default:
            if level > 0.75 { return "battery.100percent" }
            if level > 0.4 { return "battery.50percent" }
            return "battery.25percent"
        }
    }
}
