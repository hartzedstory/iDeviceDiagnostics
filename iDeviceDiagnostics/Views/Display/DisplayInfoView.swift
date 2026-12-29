import SwiftUI
import UIKit

struct DisplayInfoView: View {
    @Environment(\.displayScale) private var displayScale

    private var screen: UIScreen { UIScreen.main }

    var body: some View {
        TestPage(test: .displayInfo) {
            Section(T("Size", "Kích thước")) {
                FactRow(T("Point size", "Kích thước điểm"), String(format: "%.0f × %.0f pt",
                                                  screen.bounds.width, screen.bounds.height))
                FactRow(T("Resolution", "Độ phân giải"), String(format: "%.0f × %.0f px",
                                               screen.nativeBounds.width, screen.nativeBounds.height))
                FactRow(T("Scale", "Tỉ lệ @x"), String(format: "%.1fx", screen.scale))
                FactRow(T("Native scale", "Tỉ lệ gốc"), String(format: "%.2fx", screen.nativeScale))
            }
            Section(T("Display", "Hiển thị")) {
                FactRow(T("Maximum refresh rate", "Tần số quét"), "\(screen.maximumFramesPerSecond) Hz")
                FactRow("HDR headroom", String(format: "%.2f×", screen.potentialEDRHeadroom))
                FactRow(T("HDR now", "HDR hiện tại"), String(format: "%.2f×", screen.currentEDRHeadroom))
                FactRow(T("System brightness", "Độ sáng hệ thống"), String(format: "%.0f%%", screen.brightness * 100))
            }
            Section(T("Interface", "Giao diện")) {
                FactRow(T("Appearance", "Chế độ màu"), UITraitCollection.current.userInterfaceStyle == .dark ? T("Dark", "Tối") : T("Light", "Sáng"))
                FactRow(T("Color gamut", "Dải màu"), UITraitCollection.current.displayGamut == .P3 ? "Display P3" : "sRGB")
                FactRow(T("Text size", "Cỡ chữ"), UIApplication.shared.preferredContentSizeCategory.rawValue
                    .replacingOccurrences(of: "UICTContentSizeCategory", with: ""))
            }
            Section {
                Text(T("Only ProMotion screens give 120 Hz. An HDR headroom more than 1 shows HDR support.", "Chỉ màn ProMotion có 120 Hz. HDR headroom > 1 là có HDR."))
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
    }
}
