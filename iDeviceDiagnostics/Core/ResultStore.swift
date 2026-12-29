import SwiftUI

enum TestStatus: String, Codable {
    case untested
    case passed
    case failed

    var title: String {
        switch self {
        case .untested: return T("Not tested", "Chưa thử")
        case .passed:   return T("Pass", "Đạt")
        case .failed:   return T("Fail", "Lỗi")
        }
    }

    var systemImage: String {
        switch self {
        case .untested: return "circle.dashed"
        case .passed:   return "checkmark.circle.fill"
        case .failed:   return "xmark.circle.fill"
        }
    }

    var tint: Color {
        switch self {
        case .untested: return .secondary
        case .passed:   return .green
        case .failed:   return .red
        }
    }
}

/// Lưu kết quả người dùng tự chấm cho từng bài kiểm tra.
final class ResultStore: ObservableObject {
    private static let storageKey = "iDeviceDiagnostics.results.v1"

    @Published private(set) var results: [String: TestStatus] = [:]

    init() {
        if let data = UserDefaults.standard.data(forKey: Self.storageKey),
           let decoded = try? JSONDecoder().decode([String: TestStatus].self, from: data) {
            results = decoded
        }
    }

    func status(for test: TestID) -> TestStatus {
        results[test.rawValue] ?? .untested
    }

    func set(_ status: TestStatus, for test: TestID) {
        if status == .untested {
            results.removeValue(forKey: test.rawValue)
        } else {
            results[test.rawValue] = status
        }
        persist()
    }

    func resetAll() {
        results.removeAll()
        persist()
    }

    private func persist() {
        if let data = try? JSONEncoder().encode(results) {
            UserDefaults.standard.set(data, forKey: Self.storageKey)
        }
    }

    // MARK: - Thống kê

    var passedCount: Int { results.values.filter { $0 == .passed }.count }
    var failedCount: Int { results.values.filter { $0 == .failed }.count }
    var testedCount: Int { passedCount + failedCount }
    var totalCount: Int { TestID.allCases.count }
    var progress: Double {
        totalCount == 0 ? 0 : Double(testedCount) / Double(totalCount)
    }

    func count(_ status: TestStatus, in category: TestCategory) -> Int {
        category.tests.filter { self.status(for: $0) == status }.count
    }

    /// Báo cáo dạng văn bản để chia sẻ.
    func reportText() -> String {
        var lines: [String] = []
        lines.append(T("HARDWARE TEST REPORT - iDevice Diagnostics",
                       "BÁO CÁO KIỂM TRA PHẦN CỨNG - iDevice Diagnostics"))
        lines.append(DeviceFacts.summaryLine)
        lines.append(T("Date: ", "Ngày: ") + Date().formatted(date: .numeric, time: .shortened))
        lines.append(T("Pass \(passedCount) / Fail \(failedCount) / Not tested \(totalCount - testedCount) of \(totalCount)",
                       "Đạt \(passedCount) / Lỗi \(failedCount) / Chưa thử \(totalCount - testedCount) trên \(totalCount)"))
        lines.append("")
        for category in TestCategory.allCases {
            lines.append("## " + category.title)
            for test in category.tests {
                let mark: String
                switch self.status(for: test) {
                case .passed:   mark = T("[x] Pass", "[x] Đạt")
                case .failed:   mark = T("[!] Fail", "[!] Lỗi")
                case .untested: mark = T("[ ] Not tested", "[ ] Chưa thử")
                }
                lines.append("  \(mark) - \(test.title)")
            }
            lines.append("")
        }
        return lines.joined(separator: "\n")
    }
}
