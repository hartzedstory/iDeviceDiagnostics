import SwiftUI
import CoreLocation

struct LocationTestView: View {
    @StateObject private var center = LocationCenter()

    var body: some View {
        TestPage(test: .location) {
            Section(T("Position", "Vị trí")) {
                FactRow(T("Latitude", "Vĩ độ"), center.location.map { String(format: "%.6f", $0.coordinate.latitude) } ?? "—")
                FactRow(T("Longitude", "Kinh độ"), center.location.map { String(format: "%.6f", $0.coordinate.longitude) } ?? "—")
                FactRow(T("Horizontal accuracy", "Sai số ngang"), center.location.map { String(format: "±%.1f m", $0.horizontalAccuracy) } ?? "—")
                FactRow(T("Altitude", "Độ cao"), center.location.map { String(format: "%.1f m", $0.altitude) } ?? "—")
                FactRow(T("Vertical accuracy", "Sai số dọc"), center.location.map { String(format: "±%.1f m", $0.verticalAccuracy) } ?? "—")
                FactRow(T("Speed", "Tốc độ"), center.location.map { String(format: "%.1f m/s", max(0, $0.speed)) } ?? "—")
                FactRow(T("Course", "Hướng đi"), center.location.map { String(format: "%.0f°", max(0, $0.course)) } ?? "—")
                FactRow(T("Updates", "Số lần cập nhật"), "\(center.updateCount)")
            }
            Section(T("Permission", "Quyền")) {
                FactRow(T("Location permission", "Quyền định vị"), center.authorizationText)
                FactRow(T("Location services", "Dịch vụ vị trí"), CLLocationManager.locationServicesEnabled() ? T("On", "Bật") : T("Off", "Tắt"))
                FactRow(T("Compass", "La bàn"), center.headingAvailable ? T("Yes", "Có") : T("No", "Không"))
                if let error = center.errorText {
                    Text(error).font(.footnote).foregroundStyle(.red)
                }
            }
            Section {
                Button {
                    center.startLocation()
                } label: {
                    Label(T("Find the position", "Bắt đầu định vị"), systemImage: "location.fill")
                }
                Button(T("Open the privacy settings", "Mở Cài đặt riêng tư")) {
                    if let url = URL(string: UIApplication.openSettingsURLString) {
                        UIApplication.shared.open(url)
                    }
                }
            }
            Section {
                Text(T("Go outside. The accuracy must become better than 10 m. More than 100 m shows a weak antenna.", "Ra ngoài trời. Sai số phải xuống dưới 10 m."))
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
        .onAppear { center.startLocation() }
        .onDisappear { center.stop() }
    }
}
