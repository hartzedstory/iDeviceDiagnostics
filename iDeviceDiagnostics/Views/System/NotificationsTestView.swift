import SwiftUI
import UserNotifications

struct NotificationsTestView: View {
    @State private var statusText = T("Unknown", "Chưa rõ")
    @State private var message: String?

    var body: some View {
        TestPage(test: .notifications) {
            Section(T("Notification permission", "Quyền thông báo")) {
                FactRow(T("Status", "Trạng thái"), statusText)
                Button {
                    requestPermission()
                } label: {
                    Label(T("Request the permission", "Xin quyền"), systemImage: "bell.badge")
                }
            }
            Section(T("Test", "Gửi thử")) {
                Button {
                    schedule(after: 5)
                } label: {
                    Label(T("Send a notification in 5 s", "Gửi thông báo sau 5 giây"), systemImage: "paperplane")
                }
                Text(T("Go to the home screen. The notification shows with a sound and a vibration.", "Ra màn hình chính. Thông báo sẽ hiện kèm âm và rung."))
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                if let message {
                    Text(message).font(.footnote)
                }
            }
            Section {
                Text(T("A notification tests the speaker, the screen and the vibration motor together.", "Thông báo thử loa, màn hình và rung cùng lúc."))
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
        .onAppear(perform: refreshStatus)
    }

    private func refreshStatus() {
        UNUserNotificationCenter.current().getNotificationSettings { settings in
            DispatchQueue.main.async {
                switch settings.authorizationStatus {
                case .notDetermined: statusText = T("Not requested", "Chưa hỏi")
                case .denied:        statusText = T("Denied", "Bị từ chối")
                case .authorized:    statusText = T("Given", "Đã cho phép")
                case .provisional:   statusText = T("Provisional", "Tạm thời")
                case .ephemeral:     statusText = T("Ephemeral", "Tạm thời (App Clip)")
                @unknown default:    statusText = T("Unknown", "Không rõ")
                }
            }
        }
    }

    private func requestPermission() {
        UNUserNotificationCenter.current()
            .requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
                DispatchQueue.main.async {
                    message = granted ? T("Permission given", "Đã cấp quyền") : (error?.localizedDescription ?? T("Denied", "Bị từ chối"))
                    refreshStatus()
                }
            }
    }

    private func schedule(after seconds: TimeInterval) {
        let content = UNMutableNotificationContent()
        content.title = "iDevice Diagnostics"
        content.body = T("Test notification. The notification system operates correctly.", "Thông báo thử. Hệ thống thông báo tốt.")
        content.sound = .default

        let request = UNNotificationRequest(
            identifier: UUID().uuidString,
            content: content,
            trigger: UNTimeIntervalNotificationTrigger(timeInterval: seconds, repeats: false))

        UNUserNotificationCenter.current().add(request) { error in
            DispatchQueue.main.async {
                message = error.map { T("Error: \($0.localizedDescription)", "Lỗi: \($0.localizedDescription)") }
                    ?? T("Notification set in \(Int(seconds)) s", "Đã hẹn sau \(Int(seconds)) giây")
            }
        }
    }
}
