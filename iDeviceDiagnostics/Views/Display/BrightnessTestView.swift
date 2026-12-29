import SwiftUI
import UIKit

struct BrightnessTestView: View {
    @State private var brightness: Double = Double(UIScreen.main.brightness)

    var body: some View {
        TestPage(test: .brightness) {
            Section(T("Brightness", "Độ sáng")) {
                Slider(value: $brightness, in: 0...1) {
                    Text(T("Brightness", "Độ sáng"))
                } minimumValueLabel: {
                    Image(systemName: "sun.min")
                } maximumValueLabel: {
                    Image(systemName: "sun.max.fill")
                }
                .onChange(of: brightness) { _, value in
                    UIScreen.main.brightness = CGFloat(value)
                }
                FactRow(T("Value", "Giá trị"), String(format: "%.0f%%", brightness * 100))
            }
            Section {
                Button(T("Set 0%", "Đặt 0%")) { set(0) }
                Button(T("Set 50%", "Đặt 50%")) { set(0.5) }
                Button(T("Set 100%", "Đặt 100%")) { set(1) }
            } header: {
                Text(T("Quick levels", "Mức nhanh"))
            } footer: {
                Text(T("Look at the backlight. It must be equal on all the screen.", "Nhìn đèn nền. Phải sáng đều, không nhấp nháy."))
            }
        }
        .onAppear { brightness = Double(UIScreen.main.brightness) }
    }

    private func set(_ value: Double) {
        brightness = value
        UIScreen.main.brightness = CGFloat(value)
    }
}
