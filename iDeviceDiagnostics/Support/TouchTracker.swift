import SwiftUI
import UIKit

/// Thông tin một điểm chạm đọc trực tiếp từ UIKit.
struct TouchInfo: Identifiable {
    let id: Int
    let location: CGPoint
    let force: CGFloat
    let maximumPossibleForce: CGFloat
    let majorRadius: CGFloat
    let type: UITouch.TouchType

    var typeName: String {
        switch type {
        case .direct:        return T("Finger", "Ngón tay")
        case .indirect:      return T("Indirect device", "Thiết bị trỏ")
        case .pencil:        return "Apple Pencil"
        case .indirectPointer: return T("Pointer", "Con trỏ")
        @unknown default:    return T("Other", "Khác")
        }
    }
}

/// View UIKit nhận đa điểm chạm và báo ngược lên SwiftUI.
struct TouchTrackerView: UIViewRepresentable {
    var onChange: ([TouchInfo]) -> Void

    func makeUIView(context: Context) -> RawTouchView {
        let view = RawTouchView()
        view.onChange = onChange
        view.backgroundColor = .clear
        view.isMultipleTouchEnabled = true
        return view
    }

    func updateUIView(_ uiView: RawTouchView, context: Context) {
        uiView.onChange = onChange
    }

    final class RawTouchView: UIView {
        var onChange: (([TouchInfo]) -> Void)?
        private var active: [ObjectIdentifier: UITouch] = [:]

        override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
            touches.forEach { active[ObjectIdentifier($0)] = $0 }
            report()
        }

        override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
            touches.forEach { active[ObjectIdentifier($0)] = $0 }
            report()
        }

        override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
            touches.forEach { active.removeValue(forKey: ObjectIdentifier($0)) }
            report()
        }

        override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
            touches.forEach { active.removeValue(forKey: ObjectIdentifier($0)) }
            report()
        }

        private func report() {
            let samples = active.values.enumerated().map { index, touch in
                TouchInfo(id: index,
                          location: touch.location(in: self),
                          force: touch.force,
                          maximumPossibleForce: touch.maximumPossibleForce,
                          majorRadius: touch.majorRadius,
                          type: touch.type)
            }
            onChange?(samples)
        }
    }
}
