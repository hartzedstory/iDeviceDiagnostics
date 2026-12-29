// Sinh icon 1024x1024 cho iDeviceDiagnostics.
// Chạy: swift Tools/GenerateAppIcon.swift <đường dẫn PNG>
import Foundation
import CoreGraphics
import ImageIO
import UniformTypeIdentifiers

let side = 1024
let outputPath = CommandLine.arguments.count > 1
    ? CommandLine.arguments[1]
    : FileManager.default.currentDirectoryPath + "/AppIcon1024.png"

let colorSpace = CGColorSpaceCreateDeviceRGB()
guard let context = CGContext(data: nil,
                              width: side,
                              height: side,
                              bitsPerComponent: 8,
                              bytesPerRow: 0,
                              space: colorSpace,
                              bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue) else {
    fatalError("Không tạo được bitmap context")
}

context.setAllowsAntialiasing(true)
context.interpolationQuality = .high

func color(_ r: Double, _ g: Double, _ b: Double, _ a: Double = 1) -> CGColor {
    CGColor(colorSpace: colorSpace, components: [CGFloat(r), CGFloat(g), CGFloat(b), CGFloat(a)])!
}

// 1. Nền chuyển sắc xanh y tế
let gradient = CGGradient(colorsSpace: colorSpace,
                          colors: [color(0.03, 0.22, 0.36),
                                   color(0.04, 0.42, 0.60),
                                   color(0.05, 0.60, 0.74)] as CFArray,
                          locations: [0.0, 0.55, 1.0])!
context.drawLinearGradient(gradient,
                           start: CGPoint(x: 0, y: CGFloat(side)),
                           end: CGPoint(x: CGFloat(side), y: 0),
                           options: [])

// Căn giữa lại toàn bộ cụm hình (máy + sóng âm) trên khung 1024
context.translateBy(x: -108, y: 0)

// 2. Vòng sáng mờ phía sau cho có chiều sâu
context.saveGState()
let glow = CGGradient(colorsSpace: colorSpace,
                      colors: [color(1, 1, 1, 0.16), color(1, 1, 1, 0.0)] as CFArray,
                      locations: [0.0, 1.0])!
context.drawRadialGradient(glow,
                           startCenter: CGPoint(x: 512, y: 600), startRadius: 40,
                           endCenter: CGPoint(x: 512, y: 600), endRadius: 460,
                           options: [])
context.restoreGState()

// 3. Thân máy iPhone
let bodyRect = CGRect(x: 302, y: 150, width: 420, height: 724)
let bodyPath = CGPath(roundedRect: bodyRect, cornerWidth: 76, cornerHeight: 76, transform: nil)

context.saveGState()
context.setShadow(offset: CGSize(width: 0, height: -14), blur: 36, color: color(0, 0, 0, 0.35))
context.addPath(bodyPath)
context.setFillColor(color(1, 1, 1, 0.97))
context.fillPath()
context.restoreGState()

// 4. Màn hình bên trong
let screenRect = bodyRect.insetBy(dx: 34, dy: 34)
let screenPath = CGPath(roundedRect: screenRect, cornerWidth: 48, cornerHeight: 48, transform: nil)
context.addPath(screenPath)
context.setFillColor(color(0.04, 0.13, 0.20))
context.fillPath()

// 5. Tai thỏ / loa thoại
let notchRect = CGRect(x: 452, y: 790, width: 120, height: 26)
context.addPath(CGPath(roundedRect: notchRect, cornerWidth: 13, cornerHeight: 13, transform: nil))
context.setFillColor(color(1, 1, 1, 0.9))
context.fillPath()

// 6. Đường nhịp tim ECG - trái tim của ý tưởng "khám sức khoẻ máy"
context.saveGState()
context.addPath(screenPath)
context.clip()

let pulse = CGMutablePath()
let baseline: CGFloat = 512
let points: [CGPoint] = [
    CGPoint(x: 330, y: baseline),
    CGPoint(x: 410, y: baseline),
    CGPoint(x: 450, y: baseline + 54),
    CGPoint(x: 492, y: baseline - 128),
    CGPoint(x: 540, y: baseline + 190),
    CGPoint(x: 586, y: baseline - 60),
    CGPoint(x: 626, y: baseline),
    CGPoint(x: 700, y: baseline)
]
pulse.move(to: points[0])
for point in points.dropFirst() { pulse.addLine(to: point) }

// Hào quang quanh đường nhịp
context.setLineCap(.round)
context.setLineJoin(.round)
context.addPath(pulse)
context.setStrokeColor(color(0.19, 0.82, 0.35, 0.28))
context.setLineWidth(56)
context.strokePath()

context.addPath(pulse)
context.setStrokeColor(color(0.24, 0.90, 0.42))
context.setLineWidth(26)
context.strokePath()
context.restoreGState()

// 7. Hai cung sóng âm bên phải - đại diện cho loa và mic
context.setLineCap(.round)
for (index, radius) in [CGFloat(132), CGFloat(196)].enumerated() {
    let arc = CGMutablePath()
    arc.addArc(center: CGPoint(x: 742, y: 512),
               radius: radius,
               startAngle: -.pi / 4.4,
               endAngle: .pi / 4.4,
               clockwise: false)
    context.addPath(arc)
    context.setStrokeColor(color(1, 1, 1, index == 0 ? 0.85 : 0.5))
    context.setLineWidth(index == 0 ? 24 : 20)
    context.strokePath()
}

// 8. Nút Home / vạch điều hướng
let barRect = CGRect(x: 462, y: 196, width: 100, height: 12)
context.addPath(CGPath(roundedRect: barRect, cornerWidth: 6, cornerHeight: 6, transform: nil))
context.setFillColor(color(1, 1, 1, 0.55))
context.fillPath()

guard let image = context.makeImage() else { fatalError("Không tạo được ảnh") }
let url = URL(fileURLWithPath: outputPath)
guard let destination = CGImageDestinationCreateWithURL(url as CFURL,
                                                        UTType.png.identifier as CFString,
                                                        1, nil) else {
    fatalError("Không mở được tệp đích")
}
CGImageDestinationAddImage(destination, image, nil)
if CGImageDestinationFinalize(destination) {
    print("Đã ghi icon: \(outputPath)")
} else {
    fatalError("Không ghi được PNG")
}
