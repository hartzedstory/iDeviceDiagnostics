import SwiftUI

struct ThermalTestView: View {
    @State private var state = ProcessInfo.processInfo.thermalState

    var body: some View {
        TestPage(test: .thermal) {
            Section(T("Thermal level", "Mức nhiệt")) {
                HStack {
                    Image(systemName: icon)
                        .font(.largeTitle)
                        .foregroundStyle(tint)
                    VStack(alignment: .leading) {
                        Text(title).font(.headline)
                        Text(advice).font(.footnote).foregroundStyle(.secondary)
                    }
                }
                .padding(.vertical, 4)
            }
            Section(T("iOS scale", "Thang đo iOS")) {
                FactRow(T("Nominal", "Bình thường"), state == .nominal ? T("Current level", "Mức hiện tại") : "—")
                FactRow(T("Fair", "Hơi ấm"), state == .fair ? T("Current level", "Mức hiện tại") : "—")
                FactRow(T("Serious", "Nóng"), state == .serious ? T("Current level", "Mức hiện tại") : "—")
                FactRow(T("Critical", "Rất nóng"), state == .critical ? T("Current level", "Mức hiện tại") : "—")
            }
            Section {
                Text(T("iOS gives four thermal levels only, not degrees. A hot device at rest shows a fault.", "iOS chỉ báo 4 mức, không có độ C. Máy nghỉ mà nóng là có lỗi."))
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
        .onReceive(NotificationCenter.default.publisher(
            for: ProcessInfo.thermalStateDidChangeNotification)) { _ in
            state = ProcessInfo.processInfo.thermalState
        }
    }

    private var title: String {
        switch state {
        case .nominal:  return T("Nominal", "Bình thường")
        case .fair:     return T("Fair", "Hơi ấm")
        case .serious:  return T("Serious", "Nóng")
        case .critical: return T("Critical", "Rất nóng")
        @unknown default: return T("Unknown", "Không rõ")
        }
    }

    private var advice: String {
        switch state {
        case .nominal:  return T("The device is cool. Full performance.", "Máy mát, hiệu năng đầy đủ.")
        case .fair:     return T("The temperature increases. It is safe.", "Nhiệt tăng nhẹ, vẫn an toàn.")
        case .serious:  return T("iOS decreases the performance.", "iOS đang giảm hiệu năng.")
        case .critical: return T("Stop the work. An overheat warning comes soon.", "Để máy nghỉ. Sắp có cảnh báo quá nhiệt.")
        @unknown default: return "—"
        }
    }

    private var icon: String {
        switch state {
        case .nominal:  return "thermometer.low"
        case .fair:     return "thermometer.medium"
        case .serious:  return "thermometer.high"
        case .critical: return "thermometer.sun.fill"
        @unknown default: return "thermometer"
        }
    }

    private var tint: Color {
        switch state {
        case .nominal:  return .green
        case .fair:     return .yellow
        case .serious:  return .orange
        case .critical: return .red
        @unknown default: return .secondary
        }
    }
}
