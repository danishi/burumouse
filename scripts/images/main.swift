// Renders the app icon and the README images from the same arrow the app uses.
// Run through scripts/make-images.sh.
import AppKit
import ImageIO

let icns = URL(fileURLWithPath: CommandLine.arguments[1])
let docs = URL(fileURLWithPath: CommandLine.arguments[2])

func render(width: Int, height: Int, _ draw: () -> Void) -> CGImage {
    let context = CGContext(
        data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: 0,
        space: CGColorSpace(name: CGColorSpace.sRGB)!,
        bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    NSGraphicsContext.current = NSGraphicsContext(cgContext: context, flipped: false)
    draw()
    return context.makeImage()!
}

func color(_ hex: Int, _ alpha: CGFloat = 1) -> NSColor {
    NSColor(srgbRed: CGFloat(hex >> 16 & 255) / 255, green: CGFloat(hex >> 8 & 255) / 255,
            blue: CGFloat(hex & 255) / 255, alpha: alpha)
}

func png(_ image: CGImage) -> Data {
    let data = NSMutableData()
    let file = CGImageDestinationCreateWithData(data, "public.png" as CFString, 1, nil)!
    CGImageDestinationAddImage(file, image, nil)
    precondition(CGImageDestinationFinalize(file))
    return data as Data
}

func writePNG(_ image: CGImage, _ url: URL) {
    try! png(image).write(to: url)
}

// MARK: App icon

/// Drawn on Apple's 1024 pt grid, where the tile is 824 pt wide.
func appIcon(pixels: Int) -> CGImage {
    render(width: pixels, height: pixels) {
        let context = NSGraphicsContext.current!.cgContext
        context.scaleBy(x: CGFloat(pixels) / 1024, y: CGFloat(pixels) / 1024)
        let center = NSPoint(x: 512, y: 512)
        let tile = NSBezierPath(roundedRect: NSRect(x: 100, y: 100, width: 824, height: 824),
                                xRadius: 185, yRadius: 185)
        NSGradient(starting: color(0xFFB627), ending: color(0xF4512C))!.draw(in: tile, angle: -70)

        // Too small to read below 64 px.
        if pixels >= 64 {
            color(0xFFFFFF, 0.95).set()
            for side in [0.0, 180.0] {
                for (radius, spread) in [(286.0, 16.0), (338.0, 20.0)] {
                    let arc = NSBezierPath()
                    arc.appendArc(withCenter: center, radius: radius,
                                  startAngle: side - spread, endAngle: side + spread)
                    arc.lineWidth = 26
                    arc.lineCapStyle = .round
                    arc.stroke()
                }
            }
        }

        let arrow = CursorIcon.arrowPath(center: center, scale: 25)
        arrow.lineWidth = 64
        color(0xFFFFFF).set()
        arrow.stroke()
        color(0x2B2B33).set()
        arrow.fill()
    }
}

/// An .icns file is a list of chunks: a four-letter type, a big-endian length, and a PNG.
func writeICNS(_ url: URL) {
    func bigEndian(_ value: Int) -> Data {
        withUnsafeBytes(of: UInt32(value).bigEndian) { Data($0) }
    }
    let types: [(String, Int)] = [
        ("icp4", 16), ("ic11", 32), ("icp5", 32), ("ic12", 64), ("ic07", 128),
        ("ic13", 256), ("ic08", 256), ("ic14", 512), ("ic09", 512), ("ic10", 1024),
    ]
    var body = Data()
    for (type, pixels) in types {
        let image = png(appIcon(pixels: pixels))
        body += Data(type.utf8) + bigEndian(image.count + 8) + image
    }
    try! (Data("icns".utf8) + bigEndian(body.count + 8) + body).write(to: url)
}

writeICNS(icns)
writePNG(appIcon(pixels: 256), docs.appendingPathComponent("app-icon.png"))

// MARK: Menu bar icons for the README

func menuIcon(_ image: NSImage) -> CGImage {
    render(width: 176, height: 160) {
        color(0xF2F2F5).setFill()
        NSRect(x: 0, y: 0, width: 176, height: 160).fill()
        let size = NSSize(width: image.size.width * 6, height: image.size.height * 6)
        image.draw(in: NSRect(x: 88 - size.width / 2, y: 80 - size.height / 2,
                              width: size.width, height: size.height))
    }
}

writePNG(menuIcon(CursorIcon.arrow(filled: false)), docs.appendingPathComponent("icon-off.png"))
writePNG(menuIcon(CursorIcon.arrow(filled: true)), docs.appendingPathComponent("icon-on.png"))
writePNG(menuIcon(CursorIcon.warning()), docs.appendingPathComponent("icon-permission.png"))

let frames: [(CGFloat, Double)] = [(0, 1.2)] + CursorIcon.shakeAngles.dropLast().map { ($0, 0.05) }
let gif = CGImageDestinationCreateWithURL(
    docs.appendingPathComponent("icon-shake.gif") as CFURL, "com.compuserve.gif" as CFString, frames.count, nil)!
CGImageDestinationSetProperties(gif, [
    kCGImagePropertyGIFDictionary: [kCGImagePropertyGIFLoopCount: 0],
] as CFDictionary)
for (angle, delay) in frames {
    CGImageDestinationAddImage(gif, menuIcon(CursorIcon.arrow(filled: true, angle: angle)), [
        kCGImagePropertyGIFDictionary: [kCGImagePropertyGIFDelayTime: delay],
    ] as CFDictionary)
}
precondition(CGImageDestinationFinalize(gif))
