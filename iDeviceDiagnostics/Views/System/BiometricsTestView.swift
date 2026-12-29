import SwiftUI
import LocalAuthentication

struct BiometricsTestView: View {
    @State private var resultText: String?
    @State private var succeeded = false

    private var context: LAContext {
        let context = LAContext()
        context.localizedCancelTitle = T("Cancel", "Huỷ")
        return context
    }

    var body: some View {
        TestPage(test: .biometrics) {
            Section(T("Biometric hardware", "Phần cứng sinh trắc")) {
                let probe = LAContext()
                var error: NSError?
                let canEvaluate = probe.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics,
                                                          error: &error)
                FactRow(T("Sensor type", "Loại cảm biến"), Self.biometryName(probe.biometryType))
                FactRow(T("Ready", "Sẵn sàng"), canEvaluate ? T("Yes", "Có") : T("No", "Không"))
                if let error {
                    Text(Self.errorText(error)).font(.footnote).foregroundStyle(.orange)
                }
            }
            Section(T("Authentication test", "Xác thực thử")) {
                Button {
                    authenticate(biometricsOnly: true)
                } label: {
                    Label(T("Authenticate with biometrics", "Xác thực sinh trắc"), systemImage: "faceid")
                }
                Button {
                    authenticate(biometricsOnly: false)
                } label: {
                    Label(T("Authenticate with biometrics or passcode", "Xác thực sinh trắc hoặc mật mã"), systemImage: "lock.shield")
                }
                if let resultText {
                    Label(resultText, systemImage: succeeded ? "checkmark.seal.fill" : "xmark.seal.fill")
                        .font(.footnote)
                        .foregroundStyle(succeeded ? .green : .red)
                }
            }
            Section {
                Text(T("Face ID must find your face in two seconds. Continuous errors show a defective sensor.", "Face ID phải nhận mặt trong 2 giây. Lỗi liên tục là cảm biến hỏng."))
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
    }

    private func authenticate(biometricsOnly: Bool) {
        let context = self.context
        let policy: LAPolicy = biometricsOnly
            ? .deviceOwnerAuthenticationWithBiometrics
            : .deviceOwnerAuthentication
        context.evaluatePolicy(policy, localizedReason: T("Test the biometric sensor", "Kiểm tra cảm biến sinh trắc")) { success, error in
            DispatchQueue.main.async {
                succeeded = success
                if success {
                    resultText = T("Authentication successful", "Xác thực thành công")
                } else if let error = error as NSError? {
                    resultText = Self.errorText(error)
                } else {
                    resultText = T("Authentication failed", "Xác thực thất bại")
                }
            }
        }
    }

    private static func biometryName(_ type: LABiometryType) -> String {
        switch type {
        case .faceID:  return "Face ID"
        case .touchID: return "Touch ID"
        case .opticID: return "Optic ID"
        case .none:    return T("None", "Không có")
        @unknown default: return T("Unknown", "Không rõ")
        }
    }

    private static func errorText(_ error: NSError) -> String {
        switch LAError.Code(rawValue: error.code) {
        case .biometryNotAvailable:  return T("No biometric sensor or no permission", "Máy không có cảm biến hoặc chưa cấp quyền")
        case .biometryNotEnrolled:   return T("No face or fingerprint is enrolled", "Chưa đăng ký mặt hoặc vân tay")
        case .biometryLockout:       return T("The sensor is locked. Use the passcode.", "Cảm biến bị khoá. Dùng mật mã.")
        case .passcodeNotSet:        return T("The device has no passcode", "Máy chưa đặt mật mã")
        case .userCancel:            return T("The user cancelled", "Người dùng huỷ")
        case .authenticationFailed:  return T("The face or the fingerprint does not agree", "Không khớp mặt hoặc vân tay")
        default:                     return error.localizedDescription
        }
    }
}
