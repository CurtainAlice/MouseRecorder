import Cocoa

// MARK: - 生成鼠标录制器图标
// 使用 CoreGraphics 直接绘制到内存位图

let width = 1024
let height = 1024
let bytesPerRow = width * 4

// 分配位图数据内存
let dataSize = bytesPerRow * height
let bitmapData = UnsafeMutableRawPointer.allocate(byteCount: dataSize, alignment: 64)
bitmapData.initializeMemory(as: UInt8.self, repeating: 0, count: dataSize)

let colorSpace = CGColorSpaceCreateDeviceRGB()
let bitmapInfo = CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue)

guard let ctx = CGContext(
    data: bitmapData,
    width: width,
    height: height,
    bitsPerComponent: 8,
    bytesPerRow: bytesPerRow,
    space: colorSpace,
    bitmapInfo: bitmapInfo.rawValue
) else {
    print("错误: 无法创建位图上下文")
    bitmapData.deallocate()
    exit(1)
}

// 翻转坐标系
ctx.translateBy(x: 0, y: CGFloat(height))
ctx.scaleBy(x: 1, y: -1)

// --- 1. 圆角矩形背景（蓝色渐变）---
let bgRect = CGRect(x: 0, y: 0, width: width, height: height)
let bgPath = CGPath(roundedRect: bgRect, cornerWidth: 220, cornerHeight: 220, transform: nil)

let bgColor1 = CGColor(red: 0.20, green: 0.30, blue: 0.60, alpha: 1.0)
let bgColor2 = CGColor(red: 0.08, green: 0.10, blue: 0.22, alpha: 1.0)
let gradient = CGGradient(colorsSpace: colorSpace, colors: [bgColor1, bgColor2] as CFArray, locations: [0.0, 1.0])!

ctx.saveGState()
ctx.addPath(bgPath)
ctx.clip()
ctx.drawLinearGradient(
    gradient,
    start: CGPoint(x: 0, y: 0),
    end: CGPoint(x: CGFloat(width), y: CGFloat(height)),
    options: []
)
ctx.restoreGState()

// --- 2. 鼠标主体 ---
let mouseW: CGFloat = 280
let mouseH: CGFloat = 460
let mouseX = (CGFloat(width) - mouseW) / 2
let mouseY = (CGFloat(height) - mouseH) / 2 + 60
let mouseRect = CGRect(x: mouseX, y: mouseY, width: mouseW, height: mouseH)
let mousePath = CGPath(roundedRect: mouseRect, cornerWidth: mouseW / 2, cornerHeight: mouseW / 2, transform: nil)

// 阴影
ctx.saveGState()
ctx.setShadow(offset: CGSize(width: 0, height: 10), blur: 40, color: CGColor(gray: 0, alpha: 0.4))
ctx.addPath(mousePath)
ctx.setFillColor(CGColor(red: 1, green: 1, blue: 1, alpha: 1))
ctx.fillPath()
ctx.restoreGState()

// 鼠标本体
ctx.addPath(mousePath)
ctx.setFillColor(CGColor(red: 0.95, green: 0.95, blue: 0.97, alpha: 1))
ctx.fillPath()

// --- 3. 中线和滚轮 ---
let lineX = CGFloat(width) / 2
let lineTop = mouseY + mouseH - 30
let lineBottom = mouseY + mouseH / 2 + 20

ctx.setStrokeColor(CGColor(red: 0.82, green: 0.83, blue: 0.86, alpha: 1))
ctx.setLineWidth(3)
ctx.move(to: CGPoint(x: lineX, y: lineTop))
ctx.addLine(to: CGPoint(x: lineX, y: lineBottom))
ctx.strokePath()

let wheelW: CGFloat = 36
let wheelH: CGFloat = 70
let wheelRect = CGRect(x: lineX - wheelW / 2, y: lineTop - wheelH - 20, width: wheelW, height: wheelH)
let wheelPath = CGPath(roundedRect: wheelRect, cornerWidth: wheelW / 2, cornerHeight: wheelW / 2, transform: nil)
ctx.addPath(wheelPath)
ctx.setStrokeColor(CGColor(red: 0.75, green: 0.76, blue: 0.80, alpha: 1))
ctx.setLineWidth(4)
ctx.strokePath()

// --- 4. 录制红点 ---
let dotRadius: CGFloat = 60
let dotX = mouseX + mouseW - 40
let dotY = mouseY + mouseH - 40

// 光晕
ctx.saveGState()
let glowColor1 = CGColor(red: 1.0, green: 0.2, blue: 0.2, alpha: 0.3)
let glowColor2 = CGColor(red: 1.0, green: 0.2, blue: 0.2, alpha: 0.0)
let glowGradient = CGGradient(colorsSpace: colorSpace, colors: [glowColor1, glowColor2] as CFArray, locations: [0.0, 1.0])!
ctx.drawRadialGradient(
    glowGradient,
    startCenter: CGPoint(x: dotX, y: dotY), startRadius: 0,
    endCenter: CGPoint(x: dotX, y: dotY), endRadius: dotRadius * 2.5,
    options: []
)
ctx.restoreGState()

// 红点
let dotPath = CGPath(ellipseIn: CGRect(x: dotX - dotRadius, y: dotY - dotRadius, width: dotRadius * 2, height: dotRadius * 2), transform: nil)
ctx.addPath(dotPath)
ctx.setFillColor(CGColor(red: 0.95, green: 0.22, blue: 0.21, alpha: 1))
ctx.fillPath()

// 高光
let highlightPath = CGPath(ellipseIn: CGRect(x: dotX - dotRadius * 0.45, y: dotY + dotRadius * 0.1, width: dotRadius * 0.9, height: dotRadius * 0.6), transform: nil)
ctx.addPath(highlightPath)
ctx.setFillColor(CGColor(red: 1, green: 0.45, blue: 0.45, alpha: 0.6))
ctx.fillPath()

// --- 5. 光标箭头 ---
let cursorX = CGFloat(width) / 2 - 120
let cursorY = mouseY - 30
let cursorPath = CGMutablePath()
cursorPath.move(to: CGPoint(x: cursorX, y: cursorY))
cursorPath.addLine(to: CGPoint(x: cursorX, y: cursorY - 130))
cursorPath.addLine(to: CGPoint(x: cursorX + 40, y: cursorY - 90))
cursorPath.addLine(to: CGPoint(x: cursorX + 75, y: cursorY - 110))
cursorPath.closeSubpath()

ctx.saveGState()
ctx.setShadow(offset: CGSize(width: 3, height: 3), blur: 8, color: CGColor(gray: 0, alpha: 0.3))
ctx.addPath(cursorPath)
ctx.setFillColor(CGColor(red: 0.22, green: 0.35, blue: 0.65, alpha: 1))
ctx.fillPath()
ctx.setStrokeColor(CGColor(red: 1, green: 1, blue: 1, alpha: 0.9))
ctx.setLineWidth(5)
ctx.strokePath()
ctx.restoreGState()

// --- 保存为 PNG ---
guard let image = ctx.makeImage() else {
    print("错误: 无法从上下文创建 CGImage")
    bitmapData.deallocate()
    exit(1)
}

let nsRep = NSBitmapImageRep(cgImage: image)
guard let pngData = nsRep.representation(using: .png, properties: [:]) else {
    print("错误: 无法转换为 PNG")
    bitmapData.deallocate()
    exit(1)
}

let outputPath = CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : "/tmp/mouse_recorder_icon_1024.png"
try! pngData.write(to: URL(fileURLWithPath: outputPath))
bitmapData.deallocate()

print("✅ 图标已保存: \(outputPath)")
