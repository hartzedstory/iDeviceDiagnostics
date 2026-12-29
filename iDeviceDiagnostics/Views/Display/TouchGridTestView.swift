import SwiftUI

struct TouchGridTestView: View {
    @State private var running = false

    var body: some View {
        TestPage(test: .touchGrid) {
            Section(T("Test procedure", "Cách thử")) {
                Text(T("Move your finger on all the cells. A gray cell has no touch function.", "Quét ngón tay hết lưới. Ô không đổi màu là vùng liệt."))
                Text(T("Move slowly. Small cells find small dead areas.", "Quét chậm. Ô nhỏ bắt được vùng liệt nhỏ."))
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                Text(T("Push Done to exit.", "Bấm Xong để thoát."))
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
            Section {
                Button {
                    running = true
                } label: {
                    Label(T("Open the full screen grid", "Mở lưới cảm ứng"), systemImage: "square.grid.3x3.fill")
                }
            }
        }
        .fullScreenCover(isPresented: $running) {
            TouchGridCanvas()
        }
    }
}

/// Lưới cảm ứng toàn màn hình.
/// Cạnh ô tính bằng point nên ô nhỏ hơn vùng tiếp xúc của ngón tay,
/// nhờ vậy một điểm liệt nhỏ vẫn hiện ra.
private struct TouchGridCanvas: View {
    @Environment(\.dismiss) private var dismiss

    /// Cạnh ô, tính bằng point. 8 pt ≈ 24 px trên màn 3x.
    private static let sides: [CGFloat] = [8, 12, 18]

    @State private var cellSide: CGFloat = 8
    @State private var filled: Set<Int> = []
    @State private var lastPoint: CGPoint?

    var body: some View {
        GeometryReader { geo in
            let columns = max(1, Int(geo.size.width / cellSide))
            let rows = max(1, Int(geo.size.height / cellSide))
            let cellWidth = geo.size.width / CGFloat(columns)
            let cellHeight = geo.size.height / CGFloat(rows)

            ZStack {
                Color(uiColor: .systemBackground).ignoresSafeArea()

                Canvas { context, _ in
                    // Nền xám cho cả lưới, sau đó chỉ vẽ ô đã quét.
                    for row in 0..<rows {
                        for column in 0..<columns {
                            let rect = CGRect(x: CGFloat(column) * cellWidth,
                                              y: CGFloat(row) * cellHeight,
                                              width: max(cellWidth - 0.5, 0.5),
                                              height: max(cellHeight - 0.5, 0.5))
                            let isFilled = filled.contains(row * columns + column)
                            context.fill(Path(rect),
                                         with: .color(isFilled
                                                      ? Color.green.opacity(0.85)
                                                      : Color.gray.opacity(0.18)))
                        }
                    }
                }
                .drawingGroup()

                VStack {
                    HStack(spacing: 12) {
                        Text("\(filled.count)/\(rows * columns)")
                            .font(.caption.monospacedDigit())
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(.regularMaterial, in: Capsule())

                        Picker(T("Cell size", "Cỡ ô"), selection: $cellSide) {
                            Text(T("Fine", "Mịn")).tag(Self.sides[0])
                            Text(T("Medium", "Vừa")).tag(Self.sides[1])
                            Text(T("Coarse", "Thô")).tag(Self.sides[2])
                        }
                        .pickerStyle(.segmented)
                        .frame(maxWidth: 190)

                        Spacer()

                        Button(T("Clear", "Xoá")) { filled.removeAll() }
                            .buttonStyle(.bordered)
                        Button(T("Done", "Xong")) { dismiss() }
                            .buttonStyle(.borderedProminent)
                    }
                    .padding(.horizontal)
                    .padding(.top, 8)
                    Spacer()
                }
            }
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { value in
                        // Nối điểm trước với điểm hiện tại, nếu không thì
                        // vuốt nhanh sẽ bỏ sót ô và báo liệt nhầm.
                        mark(from: lastPoint ?? value.location,
                             to: value.location,
                             columns: columns, rows: rows,
                             cellWidth: cellWidth, cellHeight: cellHeight)
                        lastPoint = value.location
                    }
                    .onEnded { _ in lastPoint = nil }
            )
        }
        .onChange(of: cellSide) { _, _ in
            // Số ô đổi nên chỉ số ô cũ không còn đúng.
            filled.removeAll()
            lastPoint = nil
        }
        .ignoresSafeArea(edges: .bottom)
        .statusBarHidden()
        .persistentSystemOverlays(.hidden)
    }

    private func mark(from start: CGPoint, to end: CGPoint,
                      columns: Int, rows: Int,
                      cellWidth: CGFloat, cellHeight: CGFloat) {
        guard cellWidth > 0, cellHeight > 0 else { return }

        let dx = end.x - start.x
        let dy = end.y - start.y
        let distance = max(abs(dx), abs(dy))
        let step = min(cellWidth, cellHeight) / 2
        let count = max(1, Int(distance / step))

        for i in 0...count {
            let t = CGFloat(i) / CGFloat(count)
            let point = CGPoint(x: start.x + dx * t, y: start.y + dy * t)
            let column = Int(point.x / cellWidth)
            let row = Int(point.y / cellHeight)
            guard column >= 0, column < columns, row >= 0, row < rows else { continue }
            filled.insert(row * columns + column)
        }
    }
}
