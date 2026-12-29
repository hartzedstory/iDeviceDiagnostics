import SwiftUI

struct CompassTestView: View {
    @StateObject private var location = LocationCenter()

    var body: some View {
        TestPage(test: .compass) {
            Section(T("Heading", "Hướng")) {
                CompassRose(heading: location.heading?.magneticHeading ?? 0)
                    .frame(height: 240)
                    .listRowInsets(EdgeInsets())
                FactRow(T("Magnetic heading", "Hướng từ"), location.heading.map { String(format: "%.1f°", $0.magneticHeading) } ?? "—")
                FactRow(T("True heading", "Hướng thực"), location.heading.map { String(format: "%.1f°", $0.trueHeading) } ?? "—")
                FactRow(T("Accuracy", "Sai số"), location.heading.map { String(format: "±%.1f°", $0.headingAccuracy) } ?? "—")
                FactRow(T("Compass available", "La bàn khả dụng"), location.headingAvailable ? T("Yes", "Có") : T("No", "Không"))
            }
            Section {
                Text(T("Turn around one time. The needle must point to the north. A negative accuracy needs calibration.", "Xoay một vòng. Kim phải chỉ Bắc. Sai số âm là chưa hiệu chuẩn."))
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
        .onAppear { location.startHeading() }
        .onDisappear { location.stop() }
    }
}

private struct CompassRose: View {
    let heading: Double

    var body: some View {
        ZStack {
            Circle().stroke(.quaternary, lineWidth: 2)
            ForEach(0..<36) { tick in
                Rectangle()
                    .fill(.secondary)
                    .frame(width: tick % 9 == 0 ? 2 : 1,
                           height: tick % 9 == 0 ? 16 : 8)
                    .offset(y: -100)
                    .rotationEffect(.degrees(Double(tick) * 10))
            }
            VStack {
                Text(T("N", "B")).font(.caption.bold())
                Spacer()
                Text(T("S", "N")).font(.caption)
            }
            .frame(height: 170)
            HStack {
                Text(T("S", "N")).font(.caption)
                Spacer()
                Text(T("S", "N")).font(.caption)
            }
            .frame(width: 170)
            Image(systemName: "location.north.fill")
                .font(.system(size: 48))
                .foregroundStyle(.red)
                .rotationEffect(.degrees(-heading))
                .animation(.interactiveSpring, value: heading)
            Text(String(format: "%.0f°", heading))
                .font(.caption.monospacedDigit())
                .offset(y: 70)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
    }
}
