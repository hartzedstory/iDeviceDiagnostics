import SwiftUI
import Network

struct NetworkTestView: View {
    @StateObject private var monitor = NetworkMonitor()

    var body: some View {
        TestPage(test: .network) {
            Section(T("Status", "Trạng thái")) {
                HStack {
                    Image(systemName: monitor.isConnected ? "wifi" : "wifi.slash")
                        .font(.largeTitle)
                        .foregroundStyle(monitor.isConnected ? Color.green : Color.red)
                    VStack(alignment: .leading) {
                        Text(monitor.isConnected ? T("Network connected", "Có mạng") : T("No connection", "Không có mạng"))
                            .font(.headline)
                        Text(monitor.interfaceText)
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                }
                .padding(.vertical, 4)
            }
            Section(T("Details", "Chi tiết")) {
                FactRow(T("Connection type", "Loại kết nối"), monitor.interfaceText)
                FactRow(T("Expensive network", "Mạng tốn phí"), monitor.isExpensive ? T("Yes (mobile data or hotspot)", "Có (di động / hotspot)") : T("No", "Không"))
                FactRow(T("Low data mode", "Tiết kiệm dữ liệu"), monitor.isConstrained ? T("On", "Bật") : T("Off", "Tắt"))
                FactRow(T("IPv4", "IPv4"), monitor.supportsIPv4 ? T("Yes", "Có") : T("No", "Không"))
                FactRow(T("IPv6", "IPv6"), monitor.supportsIPv6 ? T("Yes", "Có") : T("No", "Không"))
                FactRow(T("DNS", "DNS"), monitor.supportsDNS ? T("Yes", "Có") : T("No", "Không"))
            }
            Section(T("Local IP addresses", "Địa chỉ IP")) {
                if monitor.addresses.isEmpty {
                    Text(T("No address found", "Không đọc được địa chỉ")).foregroundStyle(.secondary)
                } else {
                    ForEach(monitor.addresses, id: \.self) { entry in
                        Text(entry).font(.system(.footnote, design: .monospaced))
                    }
                }
            }
            Section {
                Text(T("Set Wi-Fi and mobile data to OFF and to ON. The status must change.", "Tắt bật Wi-Fi và dữ liệu di động. Trạng thái phải đổi."))
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
        .onAppear { monitor.start() }
    }
}

final class NetworkMonitor: ObservableObject {
    private let monitor = NWPathMonitor()
    private let queue = DispatchQueue(label: "idevicediagnostics.network")

    @Published var isConnected = false
    @Published var interfaceText = T("Unknown", "Chưa rõ")
    @Published var isExpensive = false
    @Published var isConstrained = false
    @Published var supportsIPv4 = false
    @Published var supportsIPv6 = false
    @Published var supportsDNS = false
    @Published var addresses: [String] = []

    private var started = false

    func start() {
        guard !started else { return }
        started = true
        monitor.pathUpdateHandler = { [weak self] path in
            DispatchQueue.main.async {
                guard let self else { return }
                self.isConnected = path.status == .satisfied
                self.isExpensive = path.isExpensive
                self.isConstrained = path.isConstrained
                self.supportsIPv4 = path.supportsIPv4
                self.supportsIPv6 = path.supportsIPv6
                self.supportsDNS = path.supportsDNS
                var names: [String] = []
                if path.usesInterfaceType(.wifi) { names.append("Wi-Fi") }
                if path.usesInterfaceType(.cellular) { names.append(T("Mobile", "Di động")) }
                if path.usesInterfaceType(.wiredEthernet) { names.append("Ethernet") }
                if path.usesInterfaceType(.loopback) { names.append("Loopback") }
                if path.usesInterfaceType(.other) { names.append(T("Other / VPN", "Khác / VPN")) }
                self.interfaceText = names.isEmpty ? T("No active interface", "Không có giao diện nào")
                                                   : names.joined(separator: ", ")
                self.addresses = Self.localAddresses()
            }
        }
        monitor.start(queue: queue)
    }

    /// Liệt kê địa chỉ IP của các giao diện mạng đang hoạt động.
    static func localAddresses() -> [String] {
        var result: [String] = []
        var ifaddr: UnsafeMutablePointer<ifaddrs>?
        guard getifaddrs(&ifaddr) == 0, let first = ifaddr else { return result }
        defer { freeifaddrs(ifaddr) }

        var pointer: UnsafeMutablePointer<ifaddrs>? = first
        while let current = pointer {
            let interface = current.pointee
            let family = interface.ifa_addr.pointee.sa_family
            if family == UInt8(AF_INET) || family == UInt8(AF_INET6) {
                let name = String(cString: interface.ifa_name)
                if name == "lo0" { pointer = interface.ifa_next; continue }
                var host = [CChar](repeating: 0, count: Int(NI_MAXHOST))
                if getnameinfo(interface.ifa_addr,
                               socklen_t(interface.ifa_addr.pointee.sa_len),
                               &host, socklen_t(host.count),
                               nil, 0, NI_NUMERICHOST) == 0 {
                    let address = String(cString: host)
                    let kind = family == UInt8(AF_INET) ? "IPv4" : "IPv6"
                    let label = name == "en0" ? "Wi-Fi" : (name.hasPrefix("pdp_ip") ? T("Mobile", "Di động") : name)
                    result.append("\(label) · \(kind): \(address)")
                }
            }
            pointer = interface.ifa_next
        }
        return result
    }
}
