import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var store: ResultStore
    @EnvironmentObject private var lang: LanguageStore
    @EnvironmentObject private var run: RunAllSession
    @State private var showResetAlert = false

    var body: some View {
        NavigationStack {
            List {
                Section {
                    SummaryHeader()
                    Button {
                        run.start()
                    } label: {
                        Label(T("Run all tests", "Chạy tất cả bài test"),
                              systemImage: "play.circle.fill")
                    }
                    NavigationLink {
                        ReportView()
                    } label: {
                        Label(T("Report", "Báo cáo"), systemImage: "list.clipboard")
                    }
                } header: {
                    Text(DeviceFacts.modelIdentifier + " · " + DeviceFacts.systemVersion)
                } footer: {
                    Text(T("Touch a test. Then set the result to Pass or Fail.",
                           "Chạm một bài để thử, rồi chấm Đạt hoặc Lỗi."))
                }

                ForEach(TestCategory.allCases) { category in
                    Section {
                        ForEach(category.tests) { test in
                            NavigationLink(value: test) {
                                TestRow(test: test)
                            }
                        }
                    } header: {
                        HStack {
                            Label(category.title, systemImage: category.systemImage)
                            Spacer()
                            Text("\(store.count(.passed, in: category))/\(category.tests.count)")
                        }
                    }
                }
            }
            .navigationTitle("iDevice Diagnostics")
            .navigationDestination(for: TestID.self) { test in
                destination(for: test)
            }
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Menu {
                        Picker(T("Language", "Ngôn ngữ"), selection: $lang.language) {
                            ForEach(AppLanguage.allCases) { value in
                                Text(value.name).tag(value)
                            }
                        }
                    } label: {
                        Label(lang.language.code, systemImage: "globe")
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button(T("Reset", "Đặt lại"), systemImage: "arrow.counterclockwise") {
                        showResetAlert = true
                    }
                }
            }
            .alert(T("Delete all the results?", "Xoá hết kết quả?"), isPresented: $showResetAlert) {
                Button(T("Delete", "Xoá"), role: .destructive) { store.resetAll() }
                Button(T("Cancel", "Huỷ"), role: .cancel) {}
            }
        }
        .id(lang.language)
        .fullScreenCover(isPresented: $run.isActive) {
            RunAllView()
                .environmentObject(store)
                .environmentObject(lang)
                .environmentObject(run)
        }
    }
}

private struct SummaryHeader: View {
    @EnvironmentObject private var store: ResultStore

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            ProgressView(value: store.progress) {
                Text(T("\(store.testedCount) of \(store.totalCount) tests done",
                       "Đã thử \(store.testedCount)/\(store.totalCount) bài"))
                    .font(.subheadline)
            }
            HStack(spacing: 16) {
                Label("\(store.passedCount)", systemImage: "checkmark.circle.fill")
                    .foregroundStyle(.green)
                Label("\(store.failedCount)", systemImage: "xmark.circle.fill")
                    .foregroundStyle(.red)
                Label("\(store.totalCount - store.testedCount)", systemImage: "circle.dashed")
                    .foregroundStyle(.secondary)
            }
            .font(.footnote)
        }
        .padding(.vertical, 4)
    }
}

private struct TestRow: View {
    let test: TestID
    @EnvironmentObject private var store: ResultStore

    var body: some View {
        let status = store.status(for: test)
        Label {
            VStack(alignment: .leading, spacing: 2) {
                Text(test.title)
                Text(test.subtitle)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        } icon: {
            Image(systemName: test.systemImage)
                .foregroundStyle(status == .untested ? Color.accentColor : status.tint)
        }
        .badge(status == .untested ? nil : Text(status.title))
    }
}

/// Bộ định tuyến từ mã bài kiểm tra sang màn hình tương ứng.
@ViewBuilder
func destination(for test: TestID) -> some View {
    switch test {
    case .deadPixel:     DeadPixelTestView()
    case .touchGrid:     TouchGridTestView()
    case .multiTouch:    MultiTouchTestView()
    case .touchPressure: TouchPressureTestView()
    case .brightness:    BrightnessTestView()
    case .displayInfo:   DisplayInfoView()

    case .speaker:       SpeakerTestView()
    case .receiver:      ReceiverTestView()
    case .microphone:    MicrophoneTestView()
    case .audioRoute:    AudioRouteTestView()
    case .volumeButtons: VolumeButtonsTestView()
    case .silentSwitch:  SilentSwitchTestView()

    case .vibration:     VibrationTestView()
    case .haptics:       HapticsTestView()

    case .rearCamera:    CameraTestView(position: .back, test: .rearCamera)
    case .frontCamera:   CameraTestView(position: .front, test: .frontCamera)
    case .lenses:        LensInventoryView()
    case .torch:         TorchTestView()

    case .accelerometer: AccelerometerTestView()
    case .gyroscope:     GyroscopeTestView()
    case .magnetometer:  MagnetometerTestView()
    case .compass:       CompassTestView()
    case .deviceMotion:  DeviceMotionTestView()
    case .barometer:     BarometerTestView()
    case .proximity:     ProximityTestView()
    case .pedometer:     PedometerTestView()
    case .orientation:   OrientationTestView()
    case .shake:         ShakeTestView()

    case .network:       NetworkTestView()
    case .cellular:      CellularTestView()
    case .bluetooth:     BluetoothTestView()
    case .location:      LocationTestView()
    case .nfc:           NFCTestView()
    case .speedtest:     SpeedTestView()

    case .battery:       BatteryTestView()
    case .thermal:       ThermalTestView()
    case .storage:       StorageTestView()
    case .memory:        MemoryTestView()
    case .cpu:           CPUTestView()
    case .deviceInfo:    DeviceInfoView()
    case .biometrics:    BiometricsTestView()
    case .notifications: NotificationsTestView()
    case .clipboard:     ClipboardTestView()
    case .keyboard:      KeyboardTestView()
    }
}
