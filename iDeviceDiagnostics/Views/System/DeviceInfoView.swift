import SwiftUI
import UIKit

struct DeviceInfoView: View {
    var body: some View {
        TestPage(test: .deviceInfo) {
            Section(T("Device", "Thiết bị")) {
                FactRow(T("Device name", "Tên máy"), UIDevice.current.name)
                FactRow(T("Hardware code", "Mã phần cứng"), DeviceFacts.modelIdentifier, monospaced: true)
                FactRow(T("Market name", "Tên thương mại"), Self.marketingName(for: DeviceFacts.modelIdentifier))
                FactRow(T("Device class", "Loại máy"), UIDevice.current.model)
                FactRow(T("Simulator", "Simulator"), DeviceFacts.isSimulator ? T("Yes", "Có") : T("No", "Không"))
            }
            Section(T("System", "Hệ điều hành")) {
                FactRow(T("Version", "Phiên bản"), DeviceFacts.systemVersion)
                FactRow("Build", ProcessInfo.processInfo.operatingSystemVersionString)
            }
            Section(T("App", "Ứng dụng")) {
                FactRow(T("App version", "Phiên bản app"),
                        (Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "—")
                        + " (" + (Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "—") + ")")
                FactRow("Bundle ID", Bundle.main.bundleIdentifier ?? "—", monospaced: true)
                FactRow(T("Vendor identifier", "Định danh nhà cung cấp"),
                        UIDevice.current.identifierForVendor?.uuidString ?? "—",
                        monospaced: true)
            }
            Section(T("Region", "Khu vực")) {
                FactRow(T("Language", "Ngôn ngữ"), Locale.current.identifier)
                FactRow(T("Time zone", "Múi giờ"), TimeZone.current.identifier)
                FactRow(T("Calendar", "Lịch"), Calendar.current.identifier.debugDescription)
            }
            Section {
                Text(T("The hardware code must agree with the model on the box.", "Mã phần cứng phải khớp đời máy ghi trên hộp."))
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
    }

    /// Ánh xạ một số mã phần cứng phổ biến sang tên thương mại.
    static func marketingName(for identifier: String) -> String {
        let map: [String: String] = [
            "iPhone10,3": "iPhone X", "iPhone10,6": "iPhone X",
            "iPhone11,2": "iPhone XS", "iPhone11,4": "iPhone XS Max",
            "iPhone11,6": "iPhone XS Max", "iPhone11,8": "iPhone XR",
            "iPhone12,1": "iPhone 11", "iPhone12,3": "iPhone 11 Pro",
            "iPhone12,5": "iPhone 11 Pro Max", "iPhone12,8": "iPhone SE (2020)",
            "iPhone13,1": "iPhone 12 mini", "iPhone13,2": "iPhone 12",
            "iPhone13,3": "iPhone 12 Pro", "iPhone13,4": "iPhone 12 Pro Max",
            "iPhone14,2": "iPhone 13 Pro", "iPhone14,3": "iPhone 13 Pro Max",
            "iPhone14,4": "iPhone 13 mini", "iPhone14,5": "iPhone 13",
            "iPhone14,6": "iPhone SE (2022)",
            "iPhone14,7": "iPhone 14", "iPhone14,8": "iPhone 14 Plus",
            "iPhone15,2": "iPhone 14 Pro", "iPhone15,3": "iPhone 14 Pro Max",
            "iPhone15,4": "iPhone 15", "iPhone15,5": "iPhone 15 Plus",
            "iPhone16,1": "iPhone 15 Pro", "iPhone16,2": "iPhone 15 Pro Max",
            "iPhone17,1": "iPhone 16 Pro", "iPhone17,2": "iPhone 16 Pro Max",
            "iPhone17,3": "iPhone 16", "iPhone17,4": "iPhone 16 Plus",
            "iPhone17,5": "iPhone 16e",
            "iPhone18,1": "iPhone 17 Pro", "iPhone18,2": "iPhone 17 Pro Max",
            "iPhone18,3": "iPhone 17", "iPhone18,4": "iPhone Air"
        ]
        return map[identifier] ?? T("Not in the list", "Không có trong danh sách")
    }
}
