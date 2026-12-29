import SwiftUI
import UIKit

struct ClipboardTestView: View {
    @State private var input = T("iDevice Diagnostics clipboard test", "iDevice Diagnostics thử bảng tạm")
    @State private var readBack = "—"
    @State private var matches: Bool?

    var body: some View {
        TestPage(test: .clipboard) {
            Section(T("Text to copy", "Nội dung sao chép")) {
                TextField(T("Write the text", "Nhập nội dung"), text: $input, axis: .vertical)
            }
            Section(T("Actions", "Thao tác")) {
                Button {
                    UIPasteboard.general.string = input
                    readBack = "—"
                    matches = nil
                } label: {
                    Label(T("Copy", "Sao chép"), systemImage: "doc.on.doc")
                }
                Button {
                    readBack = UIPasteboard.general.string ?? T("(empty)", "(trống)")
                    matches = readBack == input
                } label: {
                    Label(T("Read the clipboard", "Đọc bảng tạm"), systemImage: "doc.on.clipboard")
                }
            }
            Section(T("Result", "Kết quả")) {
                FactRow(T("Data read", "Đọc được"), readBack)
                if let matches {
                    Label(matches ? T("The data agrees with the copy", "Khớp nội dung đã chép") : T("The data does not agree", "Không khớp"),
                          systemImage: matches ? "checkmark.circle.fill" : "xmark.circle.fill")
                        .foregroundStyle(matches ? .green : .red)
                }
                FactRow(T("Text in clipboard", "Có chữ"), UIPasteboard.general.hasStrings ? T("Yes", "Có") : T("No", "Không"))
                FactRow(T("Image in clipboard", "Có ảnh"), UIPasteboard.general.hasImages ? T("Yes", "Có") : T("No", "Không"))
                FactRow(T("Link in clipboard", "Có liên kết"), UIPasteboard.general.hasURLs ? T("Yes", "Có") : T("No", "Không"))
            }
            Section {
                Text(T("Copy here and paste in a different app. Then do the opposite.", "Sao chép ở đây rồi dán sang app khác, và ngược lại."))
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
    }
}
