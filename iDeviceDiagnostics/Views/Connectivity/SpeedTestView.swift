import SwiftUI

struct SpeedTestView: View {
    @StateObject private var model = SpeedTestModel()

    var body: some View {
        TestPage(test: .speedtest) {
            Section(T("Result", "Kết quả")) {
                FactRow(T("Delay (ping)", "Độ trễ"), model.latencyText)
                FactRow(T("Download speed", "Tốc độ tải"), model.downloadText)
                FactRow(T("Data received", "Đã tải"), model.downloadedText)
                FactRow(T("Status", "Trạng thái"), model.statusText)
            }
            Section(T("Run", "Chạy")) {
                Button {
                    Task { await model.runPing() }
                } label: {
                    Label(T("Measure the delay", "Đo độ trễ"), systemImage: "timer")
                }
                .disabled(model.isRunning)

                Button {
                    Task { await model.runDownload() }
                } label: {
                    Label(T("Measure the download speed (10 MB)", "Đo tốc độ tải (10 MB)"), systemImage: "arrow.down.circle")
                }
                .disabled(model.isRunning)

                if model.isRunning {
                    ProgressView().frame(maxWidth: .infinity)
                }
            }
            Section(T("Test server", "Máy chủ")) {
                TextField(T("Server address", "Địa chỉ máy chủ"), text: $model.downloadURLString, axis: .vertical)
                    .font(.system(.footnote, design: .monospaced))
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                Text(T("The test downloads data from this server. You can use a different server.", "Phép đo tải dữ liệu từ máy chủ này. Có thể đổi."))
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
            Section {
                Text(T("Compare Wi-Fi with mobile data. A low speed on one path shows an antenna fault.", "So sánh Wi-Fi với di động. Chỉ một bên chậm là lỗi ăng-ten."))
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
    }
}

@MainActor
final class SpeedTestModel: ObservableObject {
    @Published var latencyText = "—"
    @Published var downloadText = "—"
    @Published var downloadedText = "—"
    @Published var statusText = T("Not started", "Chưa chạy")
    @Published var isRunning = false
    @Published var downloadURLString = "https://speed.cloudflare.com/__down?bytes=10000000"

    private let pingURLString = "https://speed.cloudflare.com/__down?bytes=1000"

    func runPing() async {
        guard let url = URL(string: pingURLString) else { return }
        isRunning = true
        statusText = T("Delay test in progress…", "Đang đo độ trễ…")
        var samples: [Double] = []
        for _ in 0..<5 {
            let start = Date()
            var request = URLRequest(url: url)
            request.cachePolicy = .reloadIgnoringLocalAndRemoteCacheData
            request.timeoutInterval = 10
            do {
                _ = try await URLSession.shared.data(for: request)
                samples.append(Date().timeIntervalSince(start) * 1000)
            } catch {
                statusText = T("Error: \(error.localizedDescription)", "Lỗi: \(error.localizedDescription)")
                isRunning = false
                return
            }
        }
        let average = samples.reduce(0, +) / Double(samples.count)
        let best = samples.min() ?? average
        latencyText = String(format: T("%.0f ms (minimum %.0f ms)", "%.0f ms (thấp nhất %.0f ms)"), average, best)
        statusText = T("Delay test complete", "Đo độ trễ xong")
        isRunning = false
    }

    func runDownload() async {
        guard let url = URL(string: downloadURLString.trimmingCharacters(in: .whitespacesAndNewlines)) else {
            statusText = T("The server address is not valid", "Địa chỉ máy chủ sai")
            return
        }
        isRunning = true
        statusText = T("Download in progress…", "Đang tải…")
        var request = URLRequest(url: url)
        request.cachePolicy = .reloadIgnoringLocalAndRemoteCacheData
        request.timeoutInterval = 60
        let start = Date()
        do {
            let (data, _) = try await URLSession.shared.data(for: request)
            let seconds = Date().timeIntervalSince(start)
            let megabits = Double(data.count) * 8 / 1_000_000
            downloadText = String(format: "%.2f Mbps", megabits / max(seconds, 0.001))
            downloadedText = String(format: T("%.1f MB in %.2f s", "%.1f MB trong %.2f giây"),
                                    Double(data.count) / 1_000_000, seconds)
            statusText = T("Speed test complete", "Đo tốc độ xong")
        } catch {
            statusText = T("Error: \(error.localizedDescription)", "Lỗi: \(error.localizedDescription)")
        }
        isRunning = false
    }
}
