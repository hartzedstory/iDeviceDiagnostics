import SwiftUI

struct KeyboardTestView: View {
    @State private var text = ""
    @State private var number = ""
    @State private var secret = ""
    @State private var submitCount = 0
    @FocusState private var focused: Field?

    private enum Field { case text, number, secret }

    var body: some View {
        TestPage(test: .keyboard) {
            Section(T("Text test", "Gõ thử")) {
                TextField(T("Write text with accents: ươ, ỗ, ặ…", "Gõ chữ có dấu: ươ, ỗ, ặ…"), text: $text, axis: .vertical)
                    .focused($focused, equals: .text)
                    .onSubmit { submitCount += 1 }
                FactRow(T("Characters", "Số ký tự"), "\(text.count)")
                FactRow(T("Words", "Số từ"), "\(text.split(separator: " ").count)")
                FactRow(T("Return count", "Số lần Return"), "\(submitCount)")
            }
            Section(T("Number keyboard", "Bàn phím số")) {
                TextField(T("Write a number", "Nhập số"), text: $number)
                    .keyboardType(.numberPad)
                    .focused($focused, equals: .number)
                FactRow(T("Digits only", "Chỉ chữ số"), number.allSatisfy(\.isNumber) ? T("Yes", "Có") : T("No", "Không"))
            }
            Section(T("Password field", "Ô mật khẩu")) {
                SecureField(T("Write a password", "Nhập mật khẩu"), text: $secret)
                    .focused($focused, equals: .secret)
                FactRow(T("Length", "Độ dài"), "\(secret.count)")
            }
            Section {
                Button(T("Hide the keyboard", "Ẩn bàn phím")) { focused = nil }
                Button(T("Clear all", "Xoá hết")) { text = ""; number = ""; secret = ""; submitCount = 0 }
            }
            Section {
                Text(T("Write all the letters. Also test the landscape position. A dead key shows a touch fault.", "Gõ đủ chữ cái, thử cả khi xoay ngang. Phím chết là lỗi cảm ứng."))
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
    }
}
