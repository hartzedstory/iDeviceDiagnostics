import CoreLocation
import Foundation

/// Bọc CoreLocation cho bài kiểm tra GPS và la bàn.
final class LocationCenter: NSObject, ObservableObject, CLLocationManagerDelegate {
    private let manager = CLLocationManager()

    @Published var authorization: CLAuthorizationStatus = .notDetermined
    @Published var location: CLLocation?
    @Published var heading: CLHeading?
    @Published var errorText: String?
    @Published var updateCount = 0

    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyBest
        authorization = manager.authorizationStatus
    }

    var headingAvailable: Bool { CLLocationManager.headingAvailable() }

    func requestPermission() {
        manager.requestWhenInUseAuthorization()
    }

    func startLocation() {
        requestPermission()
        manager.startUpdatingLocation()
    }

    func startHeading() {
        guard CLLocationManager.headingAvailable() else { return }
        requestPermission()
        manager.headingFilter = 1
        manager.startUpdatingHeading()
    }

    func stop() {
        manager.stopUpdatingLocation()
        manager.stopUpdatingHeading()
    }

    var authorizationText: String {
        switch authorization {
        case .notDetermined:       return T("Not requested", "Chưa hỏi")
        case .restricted:          return T("Restricted", "Bị hạn chế")
        case .denied:              return T("Denied", "Bị từ chối")
        case .authorizedAlways:    return T("Always", "Luôn cho phép")
        case .authorizedWhenInUse: return T("When in use", "Khi dùng app")
        @unknown default:          return T("Unknown", "Không rõ")
        }
    }

    // MARK: - Delegate

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        authorization = manager.authorizationStatus
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        location = locations.last
        updateCount += 1
        errorText = nil
    }

    func locationManager(_ manager: CLLocationManager, didUpdateHeading newHeading: CLHeading) {
        heading = newHeading
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        errorText = error.localizedDescription
    }

    func locationManagerShouldDisplayHeadingCalibration(_ manager: CLLocationManager) -> Bool {
        true
    }

    deinit { stop() }
}
