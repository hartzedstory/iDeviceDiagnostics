import UIKit

/// Thông tin tĩnh của máy, dùng chung cho nhiều bài kiểm tra.
enum DeviceFacts {

    /// Mã định danh phần cứng, ví dụ "iPhone16,2".
    static var modelIdentifier: String {
        #if targetEnvironment(simulator)
        return ProcessInfo.processInfo.environment["SIMULATOR_MODEL_IDENTIFIER"] ?? "Simulator"
        #else
        var systemInfo = utsname()
        uname(&systemInfo)
        let mirror = Mirror(reflecting: systemInfo.machine)
        return mirror.children.reduce(into: "") { result, element in
            guard let value = element.value as? Int8, value != 0 else { return }
            result.append(Character(UnicodeScalar(UInt8(value))))
        }
        #endif
    }

    static var isSimulator: Bool {
        #if targetEnvironment(simulator)
        return true
        #else
        return false
        #endif
    }

    static var systemVersion: String {
        "\(UIDevice.current.systemName) \(UIDevice.current.systemVersion)"
    }

    static var deviceName: String { UIDevice.current.name }

    static var summaryLine: String {
        T("Device: \(modelIdentifier) · \(systemVersion)", "Thiết bị: \(modelIdentifier) · \(systemVersion)")
            + (isSimulator ? " · (Simulator)" : "")
    }

    static var totalDiskBytes: Int64 {
        (try? URL(fileURLWithPath: NSHomeDirectory())
            .resourceValues(forKeys: [.volumeTotalCapacityKey]).volumeTotalCapacity)
            .flatMap { Int64($0) } ?? 0
    }

    static var freeDiskBytes: Int64 {
        (try? URL(fileURLWithPath: NSHomeDirectory())
            .resourceValues(forKeys: [.volumeAvailableCapacityForImportantUsageKey])
            .volumeAvailableCapacityForImportantUsage) ?? 0
    }

    static var totalMemoryBytes: UInt64 { ProcessInfo.processInfo.physicalMemory }

    static var usedMemoryBytes: UInt64 {
        var info = task_vm_info_data_t()
        var count = mach_msg_type_number_t(MemoryLayout<task_vm_info_data_t>.size) / 4
        let result = withUnsafeMutablePointer(to: &info) {
            $0.withMemoryRebound(to: integer_t.self, capacity: Int(count)) {
                task_info(mach_task_self_, task_flavor_t(TASK_VM_INFO), $0, &count)
            }
        }
        return result == KERN_SUCCESS ? UInt64(info.phys_footprint) : 0
    }

    static func formatBytes(_ bytes: Int64) -> String {
        let formatter = ByteCountFormatter()
        formatter.countStyle = .file
        return formatter.string(fromByteCount: bytes)
    }

    static func formatBytes(_ bytes: UInt64) -> String {
        formatBytes(Int64(clamping: bytes))
    }
}
