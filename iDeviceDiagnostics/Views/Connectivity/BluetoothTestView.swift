import SwiftUI
import CoreBluetooth

struct BluetoothTestView: View {
    @StateObject private var scanner = BluetoothScanner()

    var body: some View {
        TestPage(test: .bluetooth) {
            Section(T("Chip status", "Trạng thái chip")) {
                HStack {
                    Image(systemName: scanner.isPoweredOn ? "dot.radiowaves.right" : "exclamationmark.triangle")
                        .font(.largeTitle)
                        .foregroundStyle(scanner.isPoweredOn ? Color.green : Color.orange)
                    VStack(alignment: .leading) {
                        Text(scanner.stateText).font(.headline)
                        Text(T("\(scanner.devices.count) devices found", "Thấy \(scanner.devices.count) thiết bị"))
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                }
                .padding(.vertical, 4)
            }
            Section(T("Controls", "Điều khiển")) {
                Button {
                    scanner.isScanning ? scanner.stopScan() : scanner.startScan()
                } label: {
                    Label(scanner.isScanning ? T("Stop the scan", "Dừng quét") : T("Scan for devices", "Quét thiết bị"),
                          systemImage: scanner.isScanning ? "stop.fill" : "antenna.radiowaves.left.and.right")
                }
                .disabled(!scanner.isPoweredOn)
            }
            Section(T("Devices found", "Thiết bị thấy được")) {
                if scanner.devices.isEmpty {
                    Text(T("No device found. Set a Bluetooth device to ON near the device.", "Chưa thấy gì. Bật một thiết bị Bluetooth gần máy."))
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(scanner.devices) { device in
                        VStack(alignment: .leading, spacing: 2) {
                            Text(device.name)
                            Text("RSSI \(device.rssi) dBm · \(device.identifier.prefix(8))")
                                .font(.caption.monospacedDigit())
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }
            Section {
                Text(T("The app finds only Bluetooth Low Energy devices. A result shows a good antenna.", "App chỉ thấy thiết bị BLE. Có kết quả là ăng-ten tốt."))
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
        .onDisappear { scanner.stopScan() }
    }
}

final class BluetoothScanner: NSObject, ObservableObject, CBCentralManagerDelegate {
    struct Device: Identifiable {
        let id: UUID
        let name: String
        let rssi: Int
        var identifier: String { id.uuidString }
    }

    @Published var devices: [Device] = []
    @Published var stateText = T("Not ready", "Chưa sẵn sàng")
    @Published var isPoweredOn = false
    @Published var isScanning = false

    private var central: CBCentralManager?

    override init() {
        super.init()
        central = CBCentralManager(delegate: self, queue: .main,
                                   options: [CBCentralManagerOptionShowPowerAlertKey: false])
    }

    func startScan() {
        guard let central, central.state == .poweredOn else { return }
        devices.removeAll()
        central.scanForPeripherals(withServices: nil,
                                   options: [CBCentralManagerScanOptionAllowDuplicatesKey: false])
        isScanning = true
    }

    func stopScan() {
        central?.stopScan()
        isScanning = false
    }

    func centralManagerDidUpdateState(_ central: CBCentralManager) {
        isPoweredOn = central.state == .poweredOn
        switch central.state {
        case .poweredOn:   stateText = T("Bluetooth is ON", "Bluetooth bật")
        case .poweredOff:  stateText = T("Bluetooth is OFF", "Bluetooth tắt")
        case .unauthorized: stateText = T("No Bluetooth permission", "Chưa cấp quyền Bluetooth")
        case .unsupported: stateText = T("The device has no Bluetooth", "Máy không có Bluetooth")
        case .resetting:   stateText = T("Reset in progress", "Đang khởi động lại")
        default:           stateText = T("Unknown", "Không rõ")
        }
    }

    func centralManager(_ central: CBCentralManager,
                        didDiscover peripheral: CBPeripheral,
                        advertisementData: [String: Any],
                        rssi RSSI: NSNumber) {
        let name = peripheral.name
            ?? (advertisementData[CBAdvertisementDataLocalNameKey] as? String)
            ?? T("Unnamed device", "Thiết bị ẩn danh")
        let device = Device(id: peripheral.identifier, name: name, rssi: RSSI.intValue)
        if let index = devices.firstIndex(where: { $0.id == device.id }) {
            devices[index] = device
        } else {
            devices.append(device)
        }
    }
}
