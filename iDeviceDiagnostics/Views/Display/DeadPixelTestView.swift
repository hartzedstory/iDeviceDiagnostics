import SwiftUI

struct DeadPixelTestView: View {
    @State private var running = false

    // Tính lại mỗi lần vẽ để đổi theo ngôn ngữ đang chọn.
    private static var palette: [(String, Color)] {
        [
            (T("Red", "Đỏ"), .red), (T("Green", "Lục"), .green), (T("Blue", "Lam"), .blue),
            (T("White", "Trắng"), .white), (T("Black", "Đen"), .black), (T("Gray 50%", "Xám 50%"), Color(white: 0.5)),
            (T("Cyan", "Lục lam"), .cyan), (T("Magenta", "Đỏ tươi"), Color(red: 1, green: 0, blue: 1)), (T("Yellow", "Vàng"), .yellow)
        ]
    }

    var body: some View {
        TestPage(test: .deadPixel) {
            Section(T("Test procedure", "Cách thử")) {
                Text(T("The screen shows each color. Touch for the next color. Move down to exit.", "Màn hình tô từng màu. Chạm để sang màu. Vuốt xuống để thoát."))
                Text(T("Look for white dots, black dots or areas with a different color.", "Tìm chấm trắng, chấm đen hoặc vùng khác màu."))
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
            Section {
                Button {
                    running = true
                } label: {
                    Label(T("Start the full screen test", "Bắt đầu"), systemImage: "play.fill")
                }
            }
            Section(T("Colors", "Bảng màu")) {
                ForEach(Self.palette, id: \.0) { name, color in
                    HStack {
                        RoundedRectangle(cornerRadius: 4)
                            .fill(color)
                            .frame(width: 28, height: 20)
                            .overlay(RoundedRectangle(cornerRadius: 4).stroke(.quaternary))
                        Text(name)
                    }
                }
            }
        }
        .fullScreenCover(isPresented: $running) {
            FullScreenColorCycle(palette: Self.palette)
        }
    }
}

private struct FullScreenColorCycle: View {
    let palette: [(String, Color)]
    @Environment(\.dismiss) private var dismiss
    @State private var index = 0
    @State private var showHint = true

    var body: some View {
        ZStack {
            palette[index].1
                .ignoresSafeArea()
            if showHint {
                VStack(spacing: 8) {
                    Text(palette[index].0)
                        .font(.title2.bold())
                    Text(T("Touch for the next color · Move down to exit", "Chạm để đổi màu · Vuốt xuống để thoát"))
                        .font(.footnote)
                    Text("\(index + 1)/\(palette.count)")
                        .font(.caption)
                }
                .padding(16)
                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 12))
            }
        }
        .contentShape(Rectangle())
        .onTapGesture {
            index = (index + 1) % palette.count
            flashHint()
        }
        .gesture(
            DragGesture(minimumDistance: 40)
                .onEnded { value in
                    if value.translation.height > 60 { dismiss() }
                }
        )
        .statusBarHidden()
        .persistentSystemOverlays(.hidden)
        .onAppear { flashHint() }
    }

    private func flashHint() {
        showHint = true
        Task {
            try? await Task.sleep(nanoseconds: 1_200_000_000)
            withAnimation { showHint = false }
        }
    }
}
