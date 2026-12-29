import SwiftUI

struct CPUTestView: View {
    @State private var benchmarkResult: String?
    @State private var running = false

    var body: some View {
        TestPage(test: .cpu) {
            Section(T("Processor", "Bộ xử lý")) {
                FactRow(T("Cores", "Số nhân"), "\(ProcessInfo.processInfo.processorCount)")
                FactRow(T("Active cores", "Nhân hoạt động"), "\(ProcessInfo.processInfo.activeProcessorCount)")
                FactRow(T("Architecture", "Kiến trúc"), architecture)
                FactRow(T("Model code", "Mã máy"), DeviceFacts.modelIdentifier)
                FactRow(T("Low power mode", "Nguồn thấp"), ProcessInfo.processInfo.isLowPowerModeEnabled ? T("On", "Bật") : T("Off", "Tắt"))
            }
            Section(T("Speed test", "Phép thử hiệu năng")) {
                Button {
                    runBenchmark()
                } label: {
                    Label(running ? T("Test in progress…", "Đang chạy…") : T("Start the arithmetic test", "Chạy phép thử"), systemImage: "bolt.horizontal")
                }
                .disabled(running)
                if let benchmarkResult {
                    Text(benchmarkResult).font(.system(.footnote, design: .monospaced))
                }
            }
            Section {
                Text(T("The test does 20 million operations on one thread, then on all the cores. Heat decreases the result.", "Chạy 20 triệu phép tính trên 1 luồng rồi trên mọi nhân. Máy nóng thì kết quả thấp."))
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
    }

    private var architecture: String {
        #if arch(arm64)
        return "arm64 (Apple Silicon)"
        #elseif arch(x86_64)
        return "x86_64"
        #else
        return T("Unknown", "Không rõ")
        #endif
    }

    private func runBenchmark() {
        running = true
        benchmarkResult = nil
        DispatchQueue.global(qos: .userInitiated).async {
            let iterations = 20_000_000

            let singleStart = Date()
            var accumulator = 0.0
            for index in 0..<iterations {
                accumulator += (Double(index) * 1.000001).squareRoot()
            }
            let singleSeconds = Date().timeIntervalSince(singleStart)

            let cores = ProcessInfo.processInfo.activeProcessorCount
            let multiStart = Date()
            DispatchQueue.concurrentPerform(iterations: cores) { _ in
                var local = 0.0
                for index in 0..<iterations {
                    local += (Double(index) * 1.000001).squareRoot()
                }
                if local < 0 { print(local) }
            }
            let multiSeconds = Date().timeIntervalSince(multiStart)

            let template = T("""
            One thread: %.2f s (%.1f M ops/s)
            %d threads: %.2f s (%.1f M ops/s)
            Speed increase: %.2fx
            """, """
            Một luồng: %.2f s (%.1f M phép/s)
            %d luồng:  %.2f s (%.1f M phép/s)
            Tăng tốc: %.2fx
            """)
            let text = String(format: template,
                              singleSeconds, Double(iterations) / singleSeconds / 1_000_000,
                              cores, multiSeconds,
                              Double(iterations * cores) / multiSeconds / 1_000_000,
                              (Double(iterations * cores) / multiSeconds) / (Double(iterations) / singleSeconds))
            DispatchQueue.main.async {
                if accumulator.isNaN { benchmarkResult = T("Calculation error", "Lỗi tính toán") } else { benchmarkResult = text }
                running = false
            }
        }
    }
}
