import SwiftUI
import CoreMotion

struct PedometerTestView: View {
    @StateObject private var model = PedometerModel()

    var body: some View {
        TestPage(test: .pedometer) {
            Section(T("Today", "Hôm nay")) {
                FactRow(T("Steps", "Số bước"), model.steps)
                FactRow(T("Distance", "Quãng đường"), model.distance)
                FactRow(T("Floors up", "Tầng lên"), model.floorsAscended)
                FactRow(T("Floors down", "Tầng xuống"), model.floorsDescended)
                FactRow(T("Cadence", "Nhịp bước"), model.cadence)
            }
            Section(T("Movement", "Di chuyển")) {
                FactRow(T("Activity", "Hoạt động"), model.activity)
                FactRow(T("Confidence", "Độ tin cậy"), model.confidence)
            }
            Section(T("Available", "Khả dụng")) {
                FactRow(T("Step count", "Đếm bước"), CMPedometer.isStepCountingAvailable() ? T("Yes", "Có") : T("No", "Không"))
                FactRow(T("Distance measure", "Đo quãng đường"), CMPedometer.isDistanceAvailable() ? T("Yes", "Có") : T("No", "Không"))
                FactRow(T("Floor count", "Đếm tầng"), CMPedometer.isFloorCountingAvailable() ? T("Yes", "Có") : T("No", "Không"))
                FactRow(T("Activity detection", "Nhận diện hoạt động"), CMMotionActivityManager.isActivityAvailable() ? T("Yes", "Có") : T("No", "Không"))
                FactRow(T("Motion permission", "Quyền chuyển động"), model.authorizationText)
                if let error = model.errorText {
                    Text(error).font(.footnote).foregroundStyle(.red)
                }
            }
            Section {
                Text(T("Hold the device and walk 10 steps. The step count must increase.", "Cầm máy, bước 10 bước. Số bước phải tăng."))
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
        .onAppear { model.start() }
        .onDisappear { model.stop() }
    }
}

final class PedometerModel: ObservableObject {
    private let pedometer = CMPedometer()
    private let activityManager = CMMotionActivityManager()

    @Published var steps = "—"
    @Published var distance = "—"
    @Published var floorsAscended = "—"
    @Published var floorsDescended = "—"
    @Published var cadence = "—"
    @Published var activity = "—"
    @Published var confidence = "—"
    @Published var errorText: String?

    var authorizationText: String {
        switch CMPedometer.authorizationStatus() {
        case .notDetermined: return T("Not requested", "Chưa hỏi")
        case .restricted:    return T("Restricted", "Bị hạn chế")
        case .denied:        return T("Denied", "Bị từ chối")
        case .authorized:    return T("Given", "Đã cho phép")
        @unknown default:    return T("Unknown", "Không rõ")
        }
    }

    func start() {
        guard CMPedometer.isStepCountingAvailable() else {
            errorText = T("This device has no step counter", "Máy không đếm được bước")
            return
        }
        let startOfDay = Calendar.current.startOfDay(for: Date())
        pedometer.queryPedometerData(from: startOfDay, to: Date()) { [weak self] data, error in
            DispatchQueue.main.async { self?.apply(data, error) }
        }
        pedometer.startUpdates(from: startOfDay) { [weak self] data, error in
            DispatchQueue.main.async { self?.apply(data, error) }
        }

        if CMMotionActivityManager.isActivityAvailable() {
            activityManager.startActivityUpdates(to: .main) { [weak self] activity in
                guard let self, let activity else { return }
                var labels: [String] = []
                if activity.stationary { labels.append(T("Stationary", "Đứng yên")) }
                if activity.walking { labels.append(T("Walking", "Đi bộ")) }
                if activity.running { labels.append(T("Running", "Chạy")) }
                if activity.cycling { labels.append(T("Cycling", "Đạp xe")) }
                if activity.automotive { labels.append(T("In a vehicle", "Trên xe")) }
                if activity.unknown || labels.isEmpty { labels.append(T("Unknown", "Không rõ")) }
                self.activity = labels.joined(separator: ", ")
                switch activity.confidence {
                case .low:    self.confidence = T("Low", "Thấp")
                case .medium: self.confidence = T("Medium", "Trung bình")
                case .high:   self.confidence = T("High", "Cao")
                @unknown default: self.confidence = T("Unknown", "Không rõ")
                }
            }
        }
    }

    private func apply(_ data: CMPedometerData?, _ error: Error?) {
        if let error { errorText = error.localizedDescription }
        guard let data else { return }
        steps = data.numberOfSteps.stringValue + T(" steps", " bước")
        if let value = data.distance {
            distance = String(format: "%.0f m", value.doubleValue)
        }
        if let value = data.floorsAscended { floorsAscended = value.stringValue }
        if let value = data.floorsDescended { floorsDescended = value.stringValue }
        if let value = data.currentCadence {
            cadence = String(format: T("%.2f steps/s", "%.2f bước/s"), value.doubleValue)
        }
    }

    func stop() {
        pedometer.stopUpdates()
        activityManager.stopActivityUpdates()
    }
}
