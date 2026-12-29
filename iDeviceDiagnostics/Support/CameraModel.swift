import AVFoundation
import SwiftUI
import UIKit

/// Quản lý phiên thu hình để xem trước và chụp thử.
final class CameraModel: NSObject, ObservableObject {

    @Published var capturedImage: UIImage?
    @Published var statusText = T("Not started", "Chưa khởi động")
    @Published var isRunning = false
    @Published var deviceName = "—"
    @Published var permissionDenied = false

    let session = AVCaptureSession()
    private let output = AVCapturePhotoOutput()
    private let queue = DispatchQueue(label: "idevicediagnostics.camera")
    private var configured = false

    func start(position: AVCaptureDevice.Position) {
        AVCaptureDevice.requestAccess(for: .video) { [weak self] granted in
            guard let self else { return }
            guard granted else {
                DispatchQueue.main.async {
                    self.permissionDenied = true
                    self.statusText = T("No camera permission", "Chưa cấp quyền camera")
                }
                return
            }
            self.queue.async { self.configure(position: position) }
        }
    }

    private func configure(position: AVCaptureDevice.Position) {
        if !configured {
            session.beginConfiguration()
            session.sessionPreset = .photo

            guard let device = AVCaptureDevice.default(.builtInWideAngleCamera,
                                                       for: .video,
                                                       position: position),
                  let input = try? AVCaptureDeviceInput(device: device),
                  session.canAddInput(input) else {
                session.commitConfiguration()
                DispatchQueue.main.async {
                    self.statusText = T("No camera at this position", "Không thấy camera ở vị trí này")
                }
                return
            }
            session.addInput(input)
            if session.canAddOutput(output) { session.addOutput(output) }
            session.commitConfiguration()
            configured = true
            DispatchQueue.main.async {
                self.deviceName = device.localizedName
            }
        }
        if !session.isRunning { session.startRunning() }
        DispatchQueue.main.async {
            self.isRunning = self.session.isRunning
            self.statusText = self.session.isRunning ? T("Preview active", "Đang xem trước") : T("The capture session did not start", "Không chạy được phiên thu hình")
        }
    }

    func stop() {
        queue.async { [weak self] in
            guard let self else { return }
            if self.session.isRunning { self.session.stopRunning() }
            DispatchQueue.main.async { self.isRunning = false }
        }
    }

    func capture() {
        guard session.isRunning else { return }
        let settings = AVCapturePhotoSettings()
        output.capturePhoto(with: settings, delegate: self)
    }
}

extension CameraModel: AVCapturePhotoCaptureDelegate {
    func photoOutput(_ output: AVCapturePhotoOutput,
                     didFinishProcessingPhoto photo: AVCapturePhoto,
                     error: Error?) {
        if let error {
            DispatchQueue.main.async { self.statusText = error.localizedDescription }
            return
        }
        guard let data = photo.fileDataRepresentation(), let image = UIImage(data: data) else { return }
        DispatchQueue.main.async {
            self.capturedImage = image
            self.statusText = T("Test photo made", "Đã chụp ảnh thử")
        }
    }
}

/// Lớp xem trước AVFoundation nhúng vào SwiftUI.
struct CameraPreview: UIViewRepresentable {
    let session: AVCaptureSession

    func makeUIView(context: Context) -> PreviewView {
        let view = PreviewView()
        view.videoPreviewLayer.session = session
        view.videoPreviewLayer.videoGravity = .resizeAspectFill
        return view
    }

    func updateUIView(_ uiView: PreviewView, context: Context) {}

    final class PreviewView: UIView {
        override class var layerClass: AnyClass { AVCaptureVideoPreviewLayer.self }
        var videoPreviewLayer: AVCaptureVideoPreviewLayer {
            layer as! AVCaptureVideoPreviewLayer
        }
    }
}
