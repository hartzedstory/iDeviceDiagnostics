import SwiftUI
import AVFoundation

struct CameraTestView: View {
    let position: AVCaptureDevice.Position
    let test: TestID

    @StateObject private var camera = CameraModel()

    var body: some View {
        TestPage(test: test) {
            Section(T("Preview", "Xem trước")) {
                ZStack {
                    RoundedRectangle(cornerRadius: 12).fill(Color.black.opacity(0.9))
                    if camera.isRunning {
                        CameraPreview(session: camera.session)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    } else {
                        VStack(spacing: 6) {
                            Image(systemName: "camera.metering.unknown")
                                .font(.largeTitle)
                            Text(camera.statusText)
                                .font(.footnote)
                        }
                        .foregroundStyle(.white)
                    }
                }
                .frame(height: 320)
                .listRowInsets(EdgeInsets())
            }

            Section(T("Controls", "Điều khiển")) {
                Button {
                    camera.capture()
                } label: {
                    Label(T("Make a test photo", "Chụp thử"), systemImage: "camera.shutter.button")
                }
                .disabled(!camera.isRunning)

                if camera.permissionDenied {
                    Button(T("Open Settings to give the camera permission", "Mở Cài đặt để cấp quyền")) {
                        if let url = URL(string: UIApplication.openSettingsURLString) {
                            UIApplication.shared.open(url)
                        }
                    }
                }
                FactRow(T("Lens", "Ống kính"), camera.deviceName)
                FactRow(T("Status", "Trạng thái"), camera.statusText)
            }

            if let image = camera.capturedImage {
                Section(T("Test photo", "Ảnh đã chụp")) {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFit()
                        .frame(maxHeight: 280)
                        .listRowInsets(EdgeInsets())
                    FactRow(T("Size", "Kích thước"), "\(Int(image.size.width)) × \(Int(image.size.height))")
                }
            }

            Section {
                Text(T("Examine the photo for dust, blur or color errors. Move the device to hear the stabilizer.", "Soi ảnh tìm bụi, mờ, ám màu. Lắc nhẹ để nghe chống rung."))
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
        .onAppear { camera.start(position: position) }
        .onDisappear { camera.stop() }
    }
}
