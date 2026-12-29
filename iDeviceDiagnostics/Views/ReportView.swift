import SwiftUI

struct ReportView: View {
    @EnvironmentObject private var store: ResultStore

    var body: some View {
        List {
            Section(T("Summary", "Tổng quan")) {
                FactRow(T("Device", "Thiết bị"), DeviceFacts.modelIdentifier)
                FactRow(T("System", "Hệ điều hành"), DeviceFacts.systemVersion)
                FactRow(T("Pass", "Đạt"), "\(store.passedCount)")
                FactRow(T("Fail", "Lỗi"), "\(store.failedCount)")
                FactRow(T("Not tested", "Chưa thử"), "\(store.totalCount - store.testedCount)")
            }

            if store.failedCount > 0 {
                Section(T("Failed tests", "Bài bị lỗi")) {
                    ForEach(TestID.allCases.filter { store.status(for: $0) == .failed }) { test in
                        NavigationLink(value: test) {
                            Label(test.title, systemImage: test.systemImage)
                                .foregroundStyle(.red)
                        }
                    }
                }
            }

            ForEach(TestCategory.allCases) { category in
                Section(category.title) {
                    ForEach(category.tests) { test in
                        let status = store.status(for: test)
                        HStack {
                            Image(systemName: status.systemImage)
                                .foregroundStyle(status.tint)
                            Text(test.title)
                            Spacer()
                            Text(status.title)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }

            Section {
                ShareLink(item: store.reportText()) {
                    Label(T("Share the report", "Chia sẻ báo cáo"),
                          systemImage: "square.and.arrow.up")
                }
            }
        }
        .navigationTitle(T("Report", "Báo cáo"))
        .navigationBarTitleDisplayMode(.inline)
    }
}
