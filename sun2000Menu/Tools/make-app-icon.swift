import AppKit
import Foundation

let resourcesDir: String
if CommandLine.arguments.count > 1 {
    resourcesDir = CommandLine.arguments[1]
} else {
    let scriptURL = URL(fileURLWithPath: CommandLine.arguments[0])
    resourcesDir = scriptURL
        .deletingLastPathComponent()
        .deletingLastPathComponent()
        .appendingPathComponent("Resources").path
}

let iconsetURL = URL(fileURLWithPath: resourcesDir)
    .appendingPathComponent("AppIcon.iconset")
try? FileManager.default.removeItem(at: iconsetURL)
try FileManager.default.createDirectory(at: iconsetURL, withIntermediateDirectories: true)

let entries: [(String, Int)] = [
    ("icon_16x16.png", 16), ("icon_16x16@2x.png", 32),
    ("icon_32x32.png", 32), ("icon_32x32@2x.png", 64),
    ("icon_128x128.png", 128), ("icon_128x128@2x.png", 256),
    ("icon_256x256.png", 256), ("icon_256x256@2x.png", 512),
    ("icon_512x512.png", 512), ("icon_512x512@2x.png", 1024)
]

let top = NSColor(red: 1.00, green: 0.82, blue: 0.34, alpha: 1)
let bottom = NSColor(red: 0.95, green: 0.45, blue: 0.12, alpha: 1)

for (fileName, size) in entries {
    guard let rep = NSBitmapImageRep(
        bitmapDataPlanes: nil,
        pixelsWide: size, pixelsHigh: size,
        bitsPerSample: 8, samplesPerPixel: 4,
        hasAlpha: true, isPlanar: false,
        colorSpaceName: .deviceRGB,
        bytesPerRow: 0, bitsPerPixel: 0
    ) else {
        fatalError("Konnte Bitmap-Replication fuer \(fileName) nicht erzeugen.")
    }
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
    let rect = NSRect(x: 0, y: 0, width: size, height: size)
    let radius = CGFloat(size) * 0.2237
    let background = NSBezierPath(roundedRect: rect, xRadius: radius, yRadius: radius)
    let gradient = NSGradient(colors: [bottom, top])!
    gradient.draw(in: background, angle: 90)

    let config = NSImage.SymbolConfiguration(pointSize: CGFloat(size) * 0.60, weight: .medium)
        .applying(NSImage.SymbolConfiguration(paletteColors: [NSColor.white]))
    let symbol = NSImage(systemSymbolName: "sun.max.fill", accessibilityDescription: nil)?
        .withSymbolConfiguration(config)
    if let symbol {
        let ratio = symbol.size.height / symbol.size.width
        let width = CGFloat(size) * 0.62
        let height = width * ratio
        symbol.draw(
            in: NSRect(
                x: (CGFloat(size) - width) / 2,
                y: (CGFloat(size) - height) / 2,
                width: width, height: height
            ),
            from: .zero, operation: .sourceOver, fraction: 1
        )
    }
    NSGraphicsContext.restoreGraphicsState()
    guard let data = rep.representation(using: .png, properties: [:]) else {
        fatalError("PNG-Daten fuer \(fileName) nicht verfuegbar.")
    }
    try data.write(to: iconsetURL.appendingPathComponent(fileName))
}
print("Icon-Set geschrieben nach \(iconsetURL.path)")
