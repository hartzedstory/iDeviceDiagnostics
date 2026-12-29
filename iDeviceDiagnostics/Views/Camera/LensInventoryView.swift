import SwiftUI
import AVFoundation

struct LensInventoryView: View {

    private var devices: [AVCaptureDevice] {
        let types: [AVCaptureDevice.DeviceType] = [
            .builtInWideAngleCamera,
            .builtInUltraWideCamera,
            .builtInTelephotoCamera,
            .builtInDualCamera,
            .builtInDualWideCamera,
            .builtInTripleCamera,
            .builtInTrueDepthCamera,
            .builtInLiDARDepthCamera
        ]
        return AVCaptureDevice.DiscoverySession(deviceTypes: types,
                                                mediaType: .video,
                                                position: .unspecified).devices
    }

    var body: some View {
        TestPage(test: .lenses) {
            if devices.isEmpty {
                Section {
                    Label(T("No lens found", "Không thấy ống kính"), systemImage: "camera.badge.ellipsis")
                        .foregroundStyle(.secondary)
                }
            }
            ForEach(devices, id: \.uniqueID) { device in
                Section(device.localizedName) {
                    FactRow(T("Position", "Vị trí"), device.position == .front ? T("Front", "Trước") : T("Rear", "Sau"))
                    FactRow(T("Type", "Loại"), shortType(device.deviceType))
                    FactRow(T("Equivalent focal length", "Tiêu cự tương đương"), String(format: "%.1f mm", 35.0 / tan(Double(device.activeFormat.videoFieldOfView) / 2 * .pi / 180) / 2))
                    FactRow(T("Field of view", "Góc nhìn"), String(format: "%.1f°", device.activeFormat.videoFieldOfView))
                    FactRow(T("Maximum zoom", "Zoom tối đa"), String(format: "%.1fx", device.activeFormat.videoMaxZoomFactor))
                    FactRow(T("Flash", "Đèn flash"), device.hasFlash ? T("Yes", "Có") : T("No", "Không"))
                    FactRow(T("Flashlight", "Đèn pin"), device.hasTorch ? T("Yes", "Có") : T("No", "Không"))
                    FactRow(T("Autofocus", "Lấy nét tự động"), device.isFocusModeSupported(.continuousAutoFocus) ? T("Yes", "Có") : T("No", "Không"))
                    FactRow(T("Stabilization", "Chống rung"), device.activeFormat.isVideoStabilizationModeSupported(.cinematicExtended) ? "Cinematic Extended" : (device.activeFormat.isVideoStabilizationModeSupported(.standard) ? T("Standard", "Tiêu chuẩn") : T("None", "Không")))
                    FactRow("ISO", String(format: "%.0f – %.0f",
                                          device.activeFormat.minISO, device.activeFormat.maxISO))
                }
            }
            Section {
                Text(T("iOS reads this list from the hardware. A missing lens shows a defective camera module.", "Danh sách do iOS đọc từ phần cứng. Thiếu ống kính là cụm camera lỗi."))
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
    }

    private func shortType(_ type: AVCaptureDevice.DeviceType) -> String {
        switch type {
        case .builtInWideAngleCamera:  return T("Wide", "Góc rộng")
        case .builtInUltraWideCamera:  return T("Ultra wide", "Siêu rộng")
        case .builtInTelephotoCamera:  return "Tele"
        case .builtInDualCamera:       return T("Dual", "Cụm kép")
        case .builtInDualWideCamera:   return T("Dual wide", "Cụm kép rộng")
        case .builtInTripleCamera:     return T("Triple", "Cụm ba")
        case .builtInTrueDepthCamera:  return "TrueDepth"
        case .builtInLiDARDepthCamera: return "LiDAR"
        default:                       return type.rawValue
        }
    }
}
