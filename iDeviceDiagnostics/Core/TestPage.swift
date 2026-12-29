import SwiftUI

/// Khung chung cho mọi màn hình kiểm tra: nội dung + thanh chấm Đạt/Lỗi.
struct TestPage<Content: View>: View {
    let test: TestID
    @ViewBuilder var content: Content

    @EnvironmentObject private var store: ResultStore
    @EnvironmentObject private var lang: LanguageStore

    var body: some View {
        List {
            if DeviceFacts.isSimulator && test.requiresRealDevice {
                Section {
                    Label(T("This test needs a real device. The simulator has no such hardware.",
                            "Bài này cần máy thật. Simulator không có phần cứng này."),
                          systemImage: "exclamationmark.triangle.fill")
                        .font(.footnote)
                        .foregroundStyle(.orange)
                }
            }
            content
        }
        .navigationTitle(test.title)
        .navigationBarTitleDisplayMode(.inline)
        .safeAreaInset(edge: .bottom) {
            VerdictBar(test: test)
        }
    }
}

/// Thanh chấm kết quả ở đáy màn hình kiểm tra.
struct VerdictBar: View {
    let test: TestID
    @EnvironmentObject private var store: ResultStore
    @EnvironmentObject private var run: RunAllSession

    private var status: TestStatus { store.status(for: test) }

    /// Trong phiên chạy tuần tự, chấm xong thì sang bài kế tiếp.
    private func mark(_ newStatus: TestStatus) {
        if run.isActive {
            store.set(newStatus, for: test)
            withAnimation { run.advance() }
        } else {
            store.set(status == newStatus ? .untested : newStatus, for: test)
        }
    }

    var body: some View {
        VStack(spacing: 8) {
            Text(T("Does this part operate correctly?", "Bộ phận này hoạt động đúng?"))
                .font(.footnote)
                .foregroundStyle(.secondary)
            HStack(spacing: 12) {
                Button {
                    mark(.failed)
                } label: {
                    Label(T("Fail", "Lỗi"), systemImage: "xmark.circle.fill")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
                .tint(.red)
                .controlSize(.large)
                .background(status == .failed ? Color.red.opacity(0.18) : .clear,
                            in: RoundedRectangle(cornerRadius: 10))

                Button {
                    mark(.passed)
                } label: {
                    Label(T("Pass", "Đạt"), systemImage: "checkmark.circle.fill")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .tint(status == .passed ? .green : .accentColor)
                .controlSize(.large)
            }
        }
        .padding(.horizontal)
        .padding(.vertical, 10)
        .background(.bar)
    }
}

/// Hàng "nhãn — giá trị".
struct FactRow: View {
    let label: String
    let value: String
    var monospaced: Bool = false

    init(_ label: String, _ value: String, monospaced: Bool = false) {
        self.label = label
        self.value = value
        self.monospaced = monospaced
    }

    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            Text(label)
            Spacer(minLength: 12)
            Text(value)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.trailing)
                .monospacedDigit()
                .font(monospaced ? .system(.body, design: .monospaced) : .body)
        }
    }
}

/// Thanh giá trị cảm biến theo trục.
struct AxisBar: View {
    let axis: String
    let value: Double
    let range: Double

    var body: some View {
        HStack(spacing: 10) {
            Text(axis)
                .font(.system(.body, design: .monospaced))
                .frame(width: 18, alignment: .leading)
            GeometryReader { geo in
                let clamped = max(-range, min(range, value))
                let half = geo.size.width / 2
                let width = abs(clamped) / range * half
                ZStack(alignment: .leading) {
                    Capsule().fill(.quaternary).frame(height: 8)
                    Capsule()
                        .fill(Color.accentColor)
                        .frame(width: max(2, width), height: 8)
                        .offset(x: clamped >= 0 ? half : half - width)
                }
                .frame(height: geo.size.height, alignment: .center)
            }
            .frame(height: 18)
            Text(String(format: "%+.3f", value))
                .font(.system(.caption, design: .monospaced))
                .frame(width: 70, alignment: .trailing)
                .foregroundStyle(.secondary)
        }
    }
}

/// Dòng ghi chú ngắn ở cuối màn hình kiểm tra.
struct TestNote: View {
    let text: String

    init(_ en: String, _ vi: String) {
        self.text = T(en, vi)
    }

    var body: some View {
        Text(text)
            .font(.footnote)
            .foregroundStyle(.secondary)
    }
}
