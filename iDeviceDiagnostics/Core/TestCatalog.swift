import SwiftUI

// MARK: - Category

enum TestCategory: String, CaseIterable, Identifiable {
    case display
    case audio
    case haptics
    case camera
    case sensors
    case connectivity
    case system

    var id: String { rawValue }

    var title: String {
        switch self {
        case .display:      return T("Screen and Touch", "Màn hình & Cảm ứng")
        case .audio:        return T("Audio", "Âm thanh")
        case .haptics:      return T("Vibration", "Rung")
        case .camera:       return T("Camera and Light", "Camera & Đèn")
        case .sensors:      return T("Sensors", "Cảm biến")
        case .connectivity: return T("Connections", "Kết nối")
        case .system:       return T("System", "Hệ thống")
        }
    }

    var systemImage: String {
        switch self {
        case .display:      return "hand.tap"
        case .audio:        return "speaker.wave.3"
        case .haptics:      return "iphone.radiowaves.left.and.right"
        case .camera:       return "camera"
        case .sensors:      return "gyroscope"
        case .connectivity: return "antenna.radiowaves.left.and.right"
        case .system:       return "cpu"
        }
    }

    var tests: [TestID] { TestID.allCases.filter { $0.category == self } }
}

// MARK: - Test

enum TestID: String, CaseIterable, Identifiable, Codable {
    // Screen and touch
    case deadPixel
    case touchGrid
    case multiTouch
    case touchPressure
    case brightness
    case displayInfo

    // Audio
    case speaker
    case receiver
    case microphone
    case audioRoute
    case volumeButtons
    case silentSwitch

    // Vibration
    case vibration
    case haptics

    // Camera
    case rearCamera
    case frontCamera
    case lenses
    case torch

    // Sensors
    case accelerometer
    case gyroscope
    case magnetometer
    case compass
    case deviceMotion
    case barometer
    case proximity
    case pedometer
    case orientation
    case shake

    // Connections
    case network
    case cellular
    case bluetooth
    case location
    case nfc
    case speedtest

    // System
    case battery
    case thermal
    case storage
    case memory
    case cpu
    case deviceInfo
    case biometrics
    case notifications
    case clipboard
    case keyboard

    var id: String { rawValue }

    var category: TestCategory {
        switch self {
        case .deadPixel, .touchGrid, .multiTouch, .touchPressure, .brightness, .displayInfo:
            return .display
        case .speaker, .receiver, .microphone, .audioRoute, .volumeButtons, .silentSwitch:
            return .audio
        case .vibration, .haptics:
            return .haptics
        case .rearCamera, .frontCamera, .lenses, .torch:
            return .camera
        case .accelerometer, .gyroscope, .magnetometer, .compass, .deviceMotion,
             .barometer, .proximity, .pedometer, .orientation, .shake:
            return .sensors
        case .network, .cellular, .bluetooth, .location, .nfc, .speedtest:
            return .connectivity
        case .battery, .thermal, .storage, .memory, .cpu, .deviceInfo,
             .biometrics, .notifications, .clipboard, .keyboard:
            return .system
        }
    }

    var title: String {
        switch self {
        case .deadPixel:     return T("Dead Pixels", "Điểm chết")
        case .touchGrid:     return T("Touch Grid", "Lưới cảm ứng")
        case .multiTouch:    return T("Multi-Touch", "Đa điểm chạm")
        case .touchPressure: return T("Touch Force", "Lực nhấn")
        case .brightness:    return T("Brightness", "Độ sáng")
        case .displayInfo:   return T("Screen Data", "Thông số màn hình")

        case .speaker:       return T("Speaker", "Loa ngoài")
        case .receiver:      return T("Earpiece", "Loa thoại")
        case .microphone:    return T("Microphone", "Micro")
        case .audioRoute:    return T("Audio Output", "Đường ra âm thanh")
        case .volumeButtons: return T("Volume Buttons", "Nút âm lượng")
        case .silentSwitch:  return T("Silent Switch", "Gạt im lặng")

        case .vibration:     return T("Vibration", "Rung")
        case .haptics:       return T("Taptic Engine", "Taptic Engine")

        case .rearCamera:    return T("Rear Camera", "Camera sau")
        case .frontCamera:   return T("Front Camera", "Camera trước")
        case .lenses:        return T("Lens List", "Danh sách ống kính")
        case .torch:         return T("Flashlight", "Đèn pin")

        case .accelerometer: return T("Accelerometer", "Gia tốc kế")
        case .gyroscope:     return T("Gyroscope", "Con quay")
        case .magnetometer:  return T("Magnetometer", "Từ kế")
        case .compass:       return T("Compass", "La bàn")
        case .deviceMotion:  return T("Device Attitude", "Tư thế máy")
        case .barometer:     return T("Barometer", "Áp kế")
        case .proximity:     return T("Proximity Sensor", "Cảm biến tiệm cận")
        case .pedometer:     return T("Step Counter", "Đếm bước")
        case .orientation:   return T("Rotation", "Xoay màn hình")
        case .shake:         return T("Shake", "Lắc máy")

        case .network:       return T("Wi-Fi and Mobile Data", "Wi-Fi & di động")
        case .cellular:      return T("Mobile Network", "Sóng di động")
        case .bluetooth:     return T("Bluetooth", "Bluetooth")
        case .location:      return T("GPS", "GPS")
        case .nfc:           return T("NFC", "NFC")
        case .speedtest:     return T("Network Speed", "Tốc độ mạng")

        case .battery:       return T("Battery", "Pin")
        case .thermal:       return T("Temperature", "Nhiệt độ")
        case .storage:       return T("Storage", "Bộ nhớ")
        case .memory:        return T("Memory", "RAM")
        case .cpu:           return T("Processor", "CPU")
        case .deviceInfo:    return T("Device Data", "Thông tin máy")
        case .biometrics:    return T("Face ID / Touch ID", "Face ID / Touch ID")
        case .notifications: return T("Notifications", "Thông báo")
        case .clipboard:     return T("Clipboard", "Bảng tạm")
        case .keyboard:      return T("Keyboard", "Bàn phím")
        }
    }

    var subtitle: String {
        switch self {
        case .deadPixel:     return T("Fill the screen with each color. Look for bad pixels.",
                                      "Tô kín từng màu. Tìm điểm chết.")
        case .touchGrid:     return T("Move your finger on all the cells.",
                                      "Quét ngón tay qua mọi ô.")
        case .multiTouch:    return T("Put five fingers on the screen.",
                                      "Đặt 5 ngón lên màn hình.")
        case .touchPressure: return T("Push the screen. Read the force and the contact area.",
                                      "Nhấn màn hình. Xem lực và vùng chạm.")
        case .brightness:    return T("Move the slider. Look at the backlight.",
                                      "Kéo thanh trượt. Nhìn đèn nền.")
        case .displayInfo:   return T("Resolution, refresh rate and HDR data.",
                                      "Độ phân giải, tần số quét, HDR.")

        case .speaker:       return T("Play a test tone. Listen to each channel.",
                                      "Phát âm thử. Nghe từng kênh.")
        case .receiver:      return T("Play a test tone from the earpiece.",
                                      "Phát âm thử ở loa thoại.")
        case .microphone:    return T("Record a sound. Then play it again.",
                                      "Ghi âm rồi nghe lại.")
        case .audioRoute:    return T("Connect headphones. Read the audio path.",
                                      "Cắm tai nghe. Xem đường ra.")
        case .volumeButtons: return T("Push the volume buttons.",
                                      "Bấm nút âm lượng.")
        case .silentSwitch:  return T("Move the switch. Listen to the alert sound.",
                                      "Gạt công tắc. Nghe âm báo.")

        case .vibration:     return T("Start the vibration motor.",
                                      "Kích hoạt mô-tơ rung.")
        case .haptics:       return T("Feel all the haptic patterns.",
                                      "Cảm nhận các kiểu rung.")

        case .rearCamera:    return T("Look at the preview. Make a test photo.",
                                      "Xem trước. Chụp thử.")
        case .frontCamera:   return T("Look at the preview. Make a test photo.",
                                      "Xem trước. Chụp thử.")
        case .lenses:        return T("All the lenses and depth sensors of the device.",
                                      "Mọi ống kính và cảm biến chiều sâu.")
        case .torch:         return T("Set the flashlight to ON. Change the level.",
                                      "Bật đèn. Đổi cường độ.")

        case .accelerometer: return T("Three axis values and a bubble level.",
                                      "Giá trị 3 trục và nivô.")
        case .gyroscope:     return T("Turn the device. Read the rotation speed.",
                                      "Xoay máy. Xem tốc độ quay.")
        case .magnetometer:  return T("Magnetic field on three axes.",
                                      "Từ trường 3 trục.")
        case .compass:       return T("Magnetic heading and true heading.",
                                      "Hướng từ và hướng thực.")
        case .deviceMotion:  return T("Roll, pitch, yaw and gravity.",
                                      "Roll, pitch, yaw, trọng lực.")
        case .barometer:     return T("Air pressure and relative altitude.",
                                      "Áp suất và độ cao.")
        case .proximity:     return T("Put your hand on the earpiece.",
                                      "Che loa thoại.")
        case .pedometer:     return T("Steps, distance and movement type.",
                                      "Số bước, quãng đường, hoạt động.")
        case .orientation:   return T("Turn the device to all four positions.",
                                      "Xoay máy đủ 4 hướng.")
        case .shake:         return T("Shake the device.",
                                      "Lắc máy.")

        case .network:       return T("Connection type, state and IP addresses.",
                                      "Loại kết nối, trạng thái, địa chỉ IP.")
        case .cellular:      return T("Radio technology of the modem.",
                                      "Công nghệ sóng của modem.")
        case .bluetooth:     return T("Find the Bluetooth devices near you.",
                                      "Quét thiết bị gần máy.")
        case .location:      return T("Position, accuracy, altitude and speed.",
                                      "Toạ độ, sai số, độ cao, tốc độ.")
        case .nfc:           return T("Read an NFC tag.",
                                      "Đọc thẻ NFC.")
        case .speedtest:     return T("Measure the delay and the download speed.",
                                      "Đo độ trễ và tốc độ tải.")

        case .battery:       return T("Charge level, charge state and power mode.",
                                      "Mức pin, trạng thái sạc, nguồn thấp.")
        case .thermal:       return T("The thermal level from the system.",
                                      "Mức nhiệt hệ thống báo.")
        case .storage:       return T("Free space and a write test.",
                                      "Dung lượng trống và test ghi.")
        case .memory:        return T("Total memory and app usage.",
                                      "Tổng RAM và mức dùng.")
        case .cpu:           return T("Cores, architecture and a speed test.",
                                      "Số nhân, kiến trúc, benchmark.")
        case .deviceInfo:    return T("Model, system version and identifiers.",
                                      "Model, phiên bản iOS, định danh.")
        case .biometrics:    return T("Do a biometric authentication test.",
                                      "Thử xác thực sinh trắc.")
        case .notifications: return T("Send a test notification.",
                                      "Gửi thông báo thử.")
        case .clipboard:     return T("Copy a text. Then read it again.",
                                      "Sao chép rồi đọc lại.")
        case .keyboard:      return T("Write text. Examine the keys.",
                                      "Gõ thử. Kiểm tra phím.")
        }
    }

    var systemImage: String {
        switch self {
        case .deadPixel:     return "square.grid.2x2.fill"
        case .touchGrid:     return "hand.draw"
        case .multiTouch:    return "hand.point.up.left.fill"
        case .touchPressure: return "hand.tap.fill"
        case .brightness:    return "sun.max"
        case .displayInfo:   return "rectangle.on.rectangle"

        case .speaker:       return "speaker.wave.3.fill"
        case .receiver:      return "iphone.gen3.radiowaves.left.and.right"
        case .microphone:    return "mic.fill"
        case .audioRoute:    return "headphones"
        case .volumeButtons: return "button.vertical.left.press"
        case .silentSwitch:  return "bell.slash"

        case .vibration:     return "waveform.path"
        case .haptics:       return "hand.wave"

        case .rearCamera:    return "camera.fill"
        case .frontCamera:   return "camera.rotate"
        case .lenses:        return "camera.aperture"
        case .torch:         return "flashlight.on.fill"

        case .accelerometer: return "move.3d"
        case .gyroscope:     return "gyroscope"
        case .magnetometer:  return "safari"
        case .compass:       return "location.north.line"
        case .deviceMotion:  return "rotate.3d"
        case .barometer:     return "barometer"
        case .proximity:     return "sensor.tag.radiowaves.forward"
        case .pedometer:     return "figure.walk"
        case .orientation:   return "rotate.right"
        case .shake:         return "iphone.gen3.shake"

        case .network:       return "wifi"
        case .cellular:      return "cellularbars"
        case .bluetooth:     return "dot.radiowaves.right"
        case .location:      return "location.fill"
        case .nfc:           return "wave.3.right.circle"
        case .speedtest:     return "speedometer"

        case .battery:       return "battery.100percent.bolt"
        case .thermal:       return "thermometer.medium"
        case .storage:       return "internaldrive"
        case .memory:        return "memorychip"
        case .cpu:           return "cpu"
        case .deviceInfo:    return "info.circle"
        case .biometrics:    return "faceid"
        case .notifications: return "bell.badge"
        case .clipboard:     return "doc.on.clipboard"
        case .keyboard:      return "keyboard"
        }
    }

    /// Bài kiểm tra chỉ cho kết quả thật khi chạy trên máy thật.
    var requiresRealDevice: Bool {
        switch self {
        case .displayInfo, .deviceInfo, .storage, .memory, .cpu, .thermal,
             .clipboard, .keyboard, .notifications, .network, .brightness,
             .touchGrid, .multiTouch, .deadPixel, .orientation:
            return false
        default:
            return true
        }
    }
}
