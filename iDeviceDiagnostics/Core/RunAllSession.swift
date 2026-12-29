import SwiftUI

/// Phiên chạy tuần tự toàn bộ bài kiểm tra.
final class RunAllSession: ObservableObject {
    let tests = TestID.allCases

    @Published var isActive = false
    @Published var index = 0

    var isFinished: Bool { index >= tests.count }

    var current: TestID { tests[min(index, tests.count - 1)] }

    var progress: Double {
        tests.isEmpty ? 0 : Double(min(index, tests.count)) / Double(tests.count)
    }

    var positionText: String { "\(min(index + 1, tests.count)) / \(tests.count)" }

    func start() {
        index = 0
        isActive = true
    }

    func advance() {
        index = min(index + 1, tests.count)
    }

    func back() {
        index = max(index - 1, 0)
    }

    func stop() {
        isActive = false
        index = 0
    }
}
