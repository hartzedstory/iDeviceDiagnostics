import SwiftUI
import CoreMotion

struct BarometerTestView: View {
    @StateObject private var model = BarometerModel()

    var body: some View {
        TestPage(test: .barometer) {
            Section(T("Pressure", "Áp suất")) {
                FactRow(T("Air pressure", "Áp suất khí quyển"), model.pressureText)
                FactRow(T("Relative altitude", "Độ cao tương đối"), model.relativeAltitudeText)
                FactRow(T("Samples", "Số mẫu"), "\(model.sampleCount)")
            }
            Section(T("Absolute altitude", "Độ cao tuyệt đối")) {
                FactRow(T("Altitude", "Độ cao"), model.absoluteAltitudeText)
                FactRow(T("Vertical accuracy", "Sai số dọc"), model.verticalAccuracyText)
                FactRow(T("Support", "Hỗ trợ"), CMAltimeter.isAbsoluteAltitudeAvailable() ? T("Yes", "Có") : T("No", "Không"))
            }
            Section(T("Available", "Khả dụng")) {
                FactRow(T("Relative barometer", "Áp kế tương đối"), CMAltimeter.isRelativeAltitudeAvailable() ? T("Yes", "Có") : T("No", "Không"))
                FactRow(T("Motion permission", "Quyền chuyển động"), model.authorizationText)
                if let error = model.errorText {
                    Text(error).font(.footnote).foregroundStyle(.red)
                }
            }
            Section {
                Text(T("Move the device up one floor. The relative altitude must change near 3 m.", "Mang máy lên một tầng. Độ cao phải đổi khoảng 3 m."))
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
        .onAppear { model.start() }
        .onDisappear { model.stop() }
    }
}

final class BarometerModel: ObservableObject {
    private let altimeter = CMAltimeter()

    @Published var pressureText = "—"
    @Published var relativeAltitudeText = "—"
    @Published var absoluteAltitudeText = "—"
    @Published var verticalAccuracyText = "—"
    @Published var sampleCount = 0
    @Published var errorText: String?

    var authorizationText: String {
        switch CMAltimeter.authorizationStatus() {
        case .notDetermined: return T("Not requested", "Chưa hỏi")
        case .restricted:    return T("Restricted", "Bị hạn chế")
        case .denied:        return T("Denied", "Bị từ chối")
        case .authorized:    return T("Given", "Đã cho phép")
        @unknown default:    return T("Unknown", "Không rõ")
        }
    }

    func start() {
        guard CMAltimeter.isRelativeAltitudeAvailable() else {
            errorText = T("This device has no barometer", "Máy không có áp kế")
            return
        }
        altimeter.startRelativeAltitudeUpdates(to: .main) { [weak self] data, error in
            guard let self else { return }
            if let error { self.errorText = error.localizedDescription }
            guard let data else { return }
            self.sampleCount += 1
            self.pressureText = String(format: "%.3f kPa (%.1f hPa)",
                                       data.pressure.doubleValue,
                                       data.pressure.doubleValue * 10)
            self.relativeAltitudeText = String(format: "%+.2f m", data.relativeAltitude.doubleValue)
        }

        if CMAltimeter.isAbsoluteAltitudeAvailable() {
            altimeter.startAbsoluteAltitudeUpdates(to: .main) { [weak self] data, _ in
                guard let self, let data else { return }
                self.absoluteAltitudeText = String(format: "%.1f m", data.altitude)
                self.verticalAccuracyText = String(format: "±%.1f m", data.accuracy)
            }
        }
    }

    func stop() {
        altimeter.stopRelativeAltitudeUpdates()
        if CMAltimeter.isAbsoluteAltitudeAvailable() {
            altimeter.stopAbsoluteAltitudeUpdates()
        }
    }
}
