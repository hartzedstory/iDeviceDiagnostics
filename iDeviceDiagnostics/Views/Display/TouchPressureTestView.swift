import SwiftUI

struct TouchPressureTestView: View {
    @State private var touches: [TouchInfo] = []
    @State private var peakForce: CGFloat = 0

    private var primary: TouchInfo? { touches.first }

    var body: some View {
        TestPage(test: .touchPressure) {
            Section(T("Touch data", "Thông số chạm")) {
                FactRow(T("Force now", "Lực hiện tại"), primary.map { String(format: "%.3f", $0.force) } ?? "—")
                FactRow(T("Maximum force", "Lực tối đa"), primary.map { String(format: "%.3f", $0.maximumPossibleForce) } ?? "—")
                FactRow(T("Peak force", "Lực lớn nhất"), String(format: "%.3f", peakForce))
                FactRow(T("Contact radius", "Bán kính chạm"), primary.map { String(format: "%.1f pt", $0.majorRadius) } ?? "—")
                FactRow(T("Touch type", "Loại điểm chạm"), primary?.typeName ?? "—")
            }
            Section(T("Test area", "Vùng thử")) {
                ZStack {
                    RoundedRectangle(cornerRadius: 12).fill(Color.gray.opacity(0.12))
                    if let touch = primary {
                        Circle()
                            .fill(Color.accentColor.opacity(0.3))
                            .frame(width: 40 + touch.majorRadius * 2.5,
                                   height: 40 + touch.majorRadius * 2.5)
                            .position(touch.location)
                    }
                    TouchTrackerView { samples in
                        touches = samples
                        if let force = samples.first?.force { peakForce = max(peakForce, force) }
                    }
                    if touches.isEmpty {
                        Text(T("Push and hold. Change the force.", "Nhấn giữ và đổi lực."))
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                }
                .frame(height: 260)
                .listRowInsets(EdgeInsets())
            }
            Section {
                Text(T("The iPhone 11 and newer have no 3D Touch. A change of the contact radius shows a good digitizer.", "Từ iPhone 11 không còn 3D Touch. Bán kính đổi theo lực là tốt."))
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
    }
}
