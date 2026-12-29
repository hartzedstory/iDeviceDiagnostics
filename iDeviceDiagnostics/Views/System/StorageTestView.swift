import SwiftUI

struct StorageTestView: View {
    @State private var writeResult: String?

    private var total: Int64 { DeviceFacts.totalDiskBytes }
    private var free: Int64 { DeviceFacts.freeDiskBytes }
    private var used: Int64 { max(0, total - free) }

    var body: some View {
        TestPage(test: .storage) {
            Section(T("Capacity", "Dung lượng")) {
                ProgressView(value: total > 0 ? Double(used) / Double(total) : 0) {
                    Text(T("\(DeviceFacts.formatBytes(used)) of \(DeviceFacts.formatBytes(total)) used", "Đã dùng \(DeviceFacts.formatBytes(used)) / \(DeviceFacts.formatBytes(total))"))
                        .font(.subheadline)
                }
                FactRow(T("Total", "Tổng"), DeviceFacts.formatBytes(total))
                FactRow(T("Free", "Còn trống"), DeviceFacts.formatBytes(free))
                FactRow(T("Used", "Đã dùng"), DeviceFacts.formatBytes(used))
            }
            Section(T("Write and read test", "Thử ghi đọc")) {
                Button {
                    runWriteTest()
                } label: {
                    Label(T("Write and read a 20 MB file", "Ghi và đọc tệp 20 MB"), systemImage: "externaldrive.badge.checkmark")
                }
                if let writeResult {
                    Text(writeResult).font(.footnote)
                }
            }
            Section {
                Text(T("The test writes 20 MB, reads it again, then deletes it. A low speed shows a defective memory chip.", "Ghi 20 MB, đọc lại rồi xoá. Tốc độ thấp là chip nhớ lỗi."))
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
    }

    private func runWriteTest() {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("storage-test.bin")
        let size = 20 * 1024 * 1024
        let payload = Data(repeating: 0xAB, count: size)
        do {
            let writeStart = Date()
            try payload.write(to: url, options: .atomic)
            let writeSeconds = Date().timeIntervalSince(writeStart)

            let readStart = Date()
            let readBack = try Data(contentsOf: url)
            let readSeconds = Date().timeIntervalSince(readStart)

            try? FileManager.default.removeItem(at: url)

            let writeSpeed = Double(size) / 1_048_576 / max(writeSeconds, 0.001)
            let readSpeed = Double(readBack.count) / 1_048_576 / max(readSeconds, 0.001)
            writeResult = String(format: T("Write %.1f MB/s · Read %.1f MB/s · Data agrees: %@", "Ghi %.1f MB/s · Đọc %.1f MB/s · Khớp: %@"),
                                 writeSpeed, readSpeed,
                                 readBack.count == size ? T("yes", "có") : T("no", "không"))
        } catch {
            writeResult = T("Error: \(error.localizedDescription)", "Lỗi: \(error.localizedDescription)")
        }
    }
}
