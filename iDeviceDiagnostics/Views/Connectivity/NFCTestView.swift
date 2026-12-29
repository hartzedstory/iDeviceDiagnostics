import SwiftUI
#if canImport(CoreNFC) && !targetEnvironment(simulator)
import CoreNFC
#endif

struct NFCTestView: View {
    @StateObject private var reader = NFCReaderModel()

    var body: some View {
        TestPage(test: .nfc) {
            Section(T("Status", "Trạng thái")) {
                FactRow(T("NFC reader", "Đọc thẻ NFC"), reader.readingAvailable ? T("Available", "Khả dụng") : T("Not available", "Không khả dụng"))
                FactRow(T("Tags read", "Số thẻ đã đọc"), "\(reader.messages.count)")
                if let error = reader.errorText {
                    Text(error).font(.footnote).foregroundStyle(.red)
                }
            }
            Section {
                Button {
                    reader.beginScan()
                } label: {
                    Label(T("Scan an NFC tag", "Quét thẻ NFC"), systemImage: "wave.3.right.circle.fill")
                }
                .disabled(!reader.readingAvailable)
            }
            if !reader.messages.isEmpty {
                Section(T("Tag data", "Nội dung thẻ")) {
                    ForEach(Array(reader.messages.enumerated()), id: \.offset) { _, text in
                        Text(text).font(.system(.footnote, design: .monospaced))
                    }
                }
            }
            Section(T("Note", "Lưu ý")) {
                Text(T("To use this test, add the Near Field Communication Tag Reading capability in Xcode.", "Thêm capability Near Field Communication Tag Reading trong Xcode."))
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                Text(T("Put the tag near the rear camera. A transport card is sufficient.", "Áp thẻ gần camera sau. Thẻ xe buýt cũng được."))
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
    }
}

#if canImport(CoreNFC) && !targetEnvironment(simulator)

final class NFCReaderModel: NSObject, ObservableObject, NFCNDEFReaderSessionDelegate {
    @Published var messages: [String] = []
    @Published var errorText: String?

    private var session: NFCNDEFReaderSession?

    var readingAvailable: Bool { NFCNDEFReaderSession.readingAvailable }

    func beginScan() {
        guard NFCNDEFReaderSession.readingAvailable else {
            errorText = T("This device cannot read NFC tags", "Máy không đọc được thẻ NFC")
            return
        }
        let session = NFCNDEFReaderSession(delegate: self, queue: nil, invalidateAfterFirstRead: false)
        session.alertMessage = T("Put the NFC tag near the rear camera.", "Áp thẻ NFC gần camera sau.")
        session.begin()
        self.session = session
    }

    func readerSession(_ session: NFCNDEFReaderSession, didDetectNDEFs messages: [NFCNDEFMessage]) {
        let texts = messages.flatMap { message in
            message.records.map { record -> String in
                let payload = String(data: record.payload, encoding: .utf8) ?? record.payload.map { String(format: "%02X", $0) }.joined()
                return "\(record.typeNameFormat.rawValue): \(payload)"
            }
        }
        DispatchQueue.main.async {
            self.messages.append(contentsOf: texts)
            self.errorText = nil
        }
    }

    func readerSession(_ session: NFCNDEFReaderSession, didInvalidateWithError error: Error) {
        DispatchQueue.main.async {
            let nsError = error as NSError
            // Mã 200/201: người dùng tự huỷ hoặc hết thời gian chờ, không coi là lỗi.
            if nsError.code != 200 && nsError.code != 201 {
                self.errorText = error.localizedDescription
            }
            self.session = nil
        }
    }
}

#else

/// Bản thay thế khi build cho Simulator hoặc SDK không có CoreNFC.
final class NFCReaderModel: NSObject, ObservableObject {
    @Published var messages: [String] = []
    @Published var errorText: String? = T("The simulator has no NFC hardware. Use a real device.", "Simulator không có NFC. Dùng máy thật.")
    var readingAvailable: Bool { false }
    func beginScan() {}
}

#endif
