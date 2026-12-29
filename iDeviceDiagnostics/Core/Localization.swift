import SwiftUI

/// Hai ngôn ngữ của app. Tiếng Anh viết theo ASD-STE100.
enum AppLanguage: String, CaseIterable, Identifiable, Codable {
    case en
    case vi

    var id: String { rawValue }

    var code: String { rawValue.uppercased() }

    var name: String {
        switch self {
        case .en: return "English"
        case .vi: return "Tiếng Việt"
        }
    }
}

/// Giữ ngôn ngữ đang chọn và lưu lại giữa các lần mở app.
final class LanguageStore: ObservableObject {
    static let shared = LanguageStore()

    private static let storageKey = "iDeviceDiagnostics.language.v1"

    @Published var language: AppLanguage {
        didSet { UserDefaults.standard.set(language.rawValue, forKey: Self.storageKey) }
    }

    private init() {
        let saved = UserDefaults.standard.string(forKey: Self.storageKey)
        if let saved, let value = AppLanguage(rawValue: saved) {
            language = value
        } else {
            // Lần đầu mở: theo ngôn ngữ hệ thống.
            language = Locale.current.language.languageCode?.identifier == "vi" ? .vi : .en
        }
    }
}

/// Chọn chuỗi theo ngôn ngữ hiện tại.
/// - Parameters:
///   - en: bản tiếng Anh, viết theo ASD-STE100.
///   - vi: bản tiếng Việt, viết ngắn.
func T(_ en: String, _ vi: String) -> String {
    LanguageStore.shared.language == .en ? en : vi
}
