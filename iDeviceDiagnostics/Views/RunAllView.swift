import SwiftUI

/// Chạy tuần tự đủ 44 bài kiểm tra.
struct RunAllView: View {
    @EnvironmentObject private var run: RunAllSession
    @EnvironmentObject private var store: ResultStore
    @EnvironmentObject private var lang: LanguageStore

    var body: some View {
        NavigationStack {
            Group {
                if run.isFinished {
                    RunSummaryView()
                } else {
                    destination(for: run.current)
                        .id("\(lang.language.rawValue)-\(run.current.rawValue)")
                        .safeAreaInset(edge: .top) {
                            ProgressView(value: run.progress)
                                .padding(.horizontal)
                                .padding(.bottom, 4)
                        }
                }
            }
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button(T("Stop", "Dừng")) { run.stop() }
                }
                ToolbarItem(placement: .principal) {
                    Text(run.isFinished ? T("Done", "Xong") : run.positionText)
                        .font(.footnote.monospacedDigit())
                        .foregroundStyle(.secondary)
                }
                ToolbarItem(placement: .topBarTrailing) {
                    if !run.isFinished {
                        Button(T("Skip", "Bỏ qua")) { withAnimation { run.advance() } }
                    }
                }
            }
        }
    }
}

/// Màn hình tổng kết sau khi chạy hết.
private struct RunSummaryView: View {
    @EnvironmentObject private var run: RunAllSession
    @EnvironmentObject private var store: ResultStore

    var body: some View {
        List {
            Section {
                VStack(spacing: 10) {
                    Image(systemName: store.failedCount == 0
                          ? "checkmark.seal.fill" : "exclamationmark.triangle.fill")
                        .font(.system(size: 48))
                        .foregroundStyle(store.failedCount == 0 ? .green : .orange)
                    Text(store.failedCount == 0
                         ? T("All the tests are complete.", "Đã thử xong tất cả.")
                         : T("\(store.failedCount) tests failed.", "Có \(store.failedCount) bài lỗi."))
                        .font(.headline)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
            }
            Section {
                FactRow(T("Pass", "Đạt"), "\(store.passedCount)")
                FactRow(T("Fail", "Lỗi"), "\(store.failedCount)")
                FactRow(T("Not tested", "Chưa thử"), "\(store.totalCount - store.testedCount)")
            }
            if store.failedCount > 0 {
                Section(T("Failed tests", "Bài bị lỗi")) {
                    ForEach(TestID.allCases.filter { store.status(for: $0) == .failed }) { test in
                        Label(test.title, systemImage: test.systemImage)
                            .foregroundStyle(.red)
                    }
                }
            }
            Section {
                ShareLink(item: store.reportText()) {
                    Label(T("Share the report", "Chia sẻ báo cáo"),
                          systemImage: "square.and.arrow.up")
                }
                Button {
                    run.stop()
                } label: {
                    Label(T("Close", "Đóng"), systemImage: "xmark.circle")
                }
            }
        }
        .navigationTitle(T("Test run", "Lượt chạy"))
        .navigationBarTitleDisplayMode(.inline)
    }
}
