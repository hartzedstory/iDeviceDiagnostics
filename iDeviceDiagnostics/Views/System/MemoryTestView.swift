import SwiftUI

struct MemoryTestView: View {
    @State private var used = DeviceFacts.usedMemoryBytes
    @State private var timer: Timer?

    private var total: UInt64 { DeviceFacts.totalMemoryBytes }

    var body: some View {
        TestPage(test: .memory) {
            Section("RAM") {
                FactRow(T("Total memory", "Tổng RAM"), DeviceFacts.formatBytes(total))
                FactRow(T("App usage", "App đang dùng"), DeviceFacts.formatBytes(used))
                ProgressView(value: total > 0 ? Double(used) / Double(total) : 0)
            }
            Section(T("Process", "Tiến trình")) {
                FactRow(T("Active cores", "Nhân hoạt động"), "\(ProcessInfo.processInfo.activeProcessorCount)")
                FactRow(T("System uptime", "Thời gian chạy"), formatUptime(ProcessInfo.processInfo.systemUptime))
                FactRow(T("System version", "Phiên bản hệ thống"), ProcessInfo.processInfo.operatingSystemVersionString)
            }
            Section {
                Text(T("The total memory must agree with the device model. The app usage changes continuously.", "Tổng RAM phải khớp cấu hình máy. Mức dùng thay đổi là bình thường."))
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
        .onAppear {
            let timer = Timer(timeInterval: 1, repeats: true) { _ in
                used = DeviceFacts.usedMemoryBytes
            }
            RunLoop.main.add(timer, forMode: .common)
            self.timer = timer
        }
        .onDisappear { timer?.invalidate() }
    }

    private func formatUptime(_ seconds: TimeInterval) -> String {
        let total = Int(seconds)
        return T("\(total / 86400) d \((total % 86400) / 3600) h \((total % 3600) / 60) min", "\(total / 86400) ngày \((total % 86400) / 3600) giờ \((total % 3600) / 60) phút")
    }
}
