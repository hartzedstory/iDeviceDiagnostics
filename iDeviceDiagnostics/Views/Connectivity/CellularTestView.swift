import SwiftUI
import CoreTelephony

struct CellularTestView: View {
    private let info = CTTelephonyNetworkInfo()

    private var radioTechnologies: [(String, String)] {
        (info.serviceCurrentRadioAccessTechnology ?? [:])
            .map { ($0.key, Self.friendlyRadio($0.value)) }
            .sorted { $0.0 < $1.0 }
    }

    var body: some View {
        TestPage(test: .cellular) {
            Section(T("Radio technology", "Công nghệ sóng")) {
                if radioTechnologies.isEmpty {
                    Text(T("No mobile connection. Examine the SIM card and the airplane mode.", "Không có kết nối di động. Kiểm tra SIM và chế độ máy bay."))
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(radioTechnologies, id: \.0) { service, tech in
                        FactRow(shortService(service), tech)
                    }
                }
            }
            Section("Khe SIM") {
                FactRow(T("Services found", "Số dịch vụ"), "\((info.serviceCurrentRadioAccessTechnology ?? [:]).count)")
                FactRow(T("Dual SIM", "SIM kép"), (info.serviceCurrentRadioAccessTechnology ?? [:]).count > 1 ? T("2 services active", "Đang dùng 2") : T("1 service active", "Đang dùng 1"))
            }
            Section {
                Text(T("From iOS 16, apps cannot read the operator name. The radio technology is sufficient.", "Từ iOS 16 app không đọc được tên nhà mạng. Công nghệ sóng là đủ."))
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                Button(T("Open Settings > General > About for the SIM data", "Mở Cài đặt > Giới thiệu để xem SIM")) {
                    if let url = URL(string: UIApplication.openSettingsURLString) {
                        UIApplication.shared.open(url)
                    }
                }
            }
            Section {
                Text(T("Make a test call and send a message. A weak signal shows an antenna fault.", "Gọi thử và gửi tin nhắn. Sóng yếu khắp nơi là lỗi ăng-ten."))
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
    }

    private func shortService(_ key: String) -> String {
        T("Service ", "Dịch vụ ") + key.suffix(4)
    }

    private static func friendlyRadio(_ value: String) -> String {
        switch value {
        case CTRadioAccessTechnologyGPRS:          return "GPRS (2G)"
        case CTRadioAccessTechnologyEdge:          return "EDGE (2G)"
        case CTRadioAccessTechnologyWCDMA:         return "WCDMA (3G)"
        case CTRadioAccessTechnologyHSDPA:         return "HSDPA (3G+)"
        case CTRadioAccessTechnologyHSUPA:         return "HSUPA (3G+)"
        case CTRadioAccessTechnologyCDMA1x:        return "CDMA 1x"
        case CTRadioAccessTechnologyCDMAEVDORev0,
             CTRadioAccessTechnologyCDMAEVDORevA,
             CTRadioAccessTechnologyCDMAEVDORevB:  return "CDMA EV-DO"
        case CTRadioAccessTechnologyeHRPD:         return "eHRPD"
        case CTRadioAccessTechnologyLTE:           return "LTE (4G)"
        case CTRadioAccessTechnologyNRNSA:         return "5G NSA"
        case CTRadioAccessTechnologyNR:            return "5G SA"
        default:                                   return value
        }
    }
}
