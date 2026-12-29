import CoreMotion
import Foundation

/// Bọc CoreMotion cho các bài kiểm tra cảm biến chuyển động.
final class MotionCenter: ObservableObject {
    static let manager = CMMotionManager()

    struct Vector {
        var x: Double = 0
        var y: Double = 0
        var z: Double = 0
        var magnitude: Double { (x * x + y * y + z * z).squareRoot() }
    }

    @Published var acceleration = Vector()
    @Published var rotationRate = Vector()
    @Published var magneticField = Vector()
    @Published var gravity = Vector()
    @Published var userAcceleration = Vector()
    @Published var roll: Double = 0
    @Published var pitch: Double = 0
    @Published var yaw: Double = 0
    @Published var magneticAccuracy: String = "—"

    private var manager: CMMotionManager { Self.manager }

    var accelerometerAvailable: Bool { manager.isAccelerometerAvailable }
    var gyroAvailable: Bool { manager.isGyroAvailable }
    var magnetometerAvailable: Bool { manager.isMagnetometerAvailable }
    var deviceMotionAvailable: Bool { manager.isDeviceMotionAvailable }

    func startAccelerometer() {
        guard manager.isAccelerometerAvailable else { return }
        manager.accelerometerUpdateInterval = 1.0 / 30.0
        manager.startAccelerometerUpdates(to: .main) { [weak self] data, _ in
            guard let data else { return }
            self?.acceleration = Vector(x: data.acceleration.x,
                                        y: data.acceleration.y,
                                        z: data.acceleration.z)
        }
    }

    func startGyro() {
        guard manager.isGyroAvailable else { return }
        manager.gyroUpdateInterval = 1.0 / 30.0
        manager.startGyroUpdates(to: .main) { [weak self] data, _ in
            guard let data else { return }
            self?.rotationRate = Vector(x: data.rotationRate.x,
                                        y: data.rotationRate.y,
                                        z: data.rotationRate.z)
        }
    }

    func startMagnetometer() {
        guard manager.isMagnetometerAvailable else { return }
        manager.magnetometerUpdateInterval = 1.0 / 20.0
        manager.startMagnetometerUpdates(to: .main) { [weak self] data, _ in
            guard let data else { return }
            self?.magneticField = Vector(x: data.magneticField.x,
                                         y: data.magneticField.y,
                                         z: data.magneticField.z)
        }
    }

    func startDeviceMotion() {
        guard manager.isDeviceMotionAvailable else { return }
        manager.deviceMotionUpdateInterval = 1.0 / 30.0
        manager.startDeviceMotionUpdates(using: .xMagneticNorthZVertical, to: .main) { [weak self] data, _ in
            guard let self, let data else { return }
            self.roll = data.attitude.roll
            self.pitch = data.attitude.pitch
            self.yaw = data.attitude.yaw
            self.gravity = Vector(x: data.gravity.x, y: data.gravity.y, z: data.gravity.z)
            self.userAcceleration = Vector(x: data.userAcceleration.x,
                                           y: data.userAcceleration.y,
                                           z: data.userAcceleration.z)
            self.magneticField = Vector(x: data.magneticField.field.x,
                                        y: data.magneticField.field.y,
                                        z: data.magneticField.field.z)
            switch data.magneticField.accuracy {
            case .uncalibrated: self.magneticAccuracy = T("Not calibrated", "Chưa hiệu chuẩn")
            case .low:          self.magneticAccuracy = T("Low", "Thấp")
            case .medium:       self.magneticAccuracy = T("Medium", "Trung bình")
            case .high:         self.magneticAccuracy = T("High", "Cao")
            @unknown default:   self.magneticAccuracy = T("Unknown", "Không rõ")
            }
        }
    }

    func stopAll() {
        manager.stopAccelerometerUpdates()
        manager.stopGyroUpdates()
        manager.stopMagnetometerUpdates()
        manager.stopDeviceMotionUpdates()
    }

    deinit { stopAll() }
}
