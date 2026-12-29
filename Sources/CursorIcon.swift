import AppKit

/// Menu bar images. The shake swaps images drawn once up front, so it costs nothing at rest.
final class CursorIcon {
    enum State { case off, on, needsPermission }

    static let shakeAngles: [CGFloat] = [14, -14, 14, -14, 12, -12, 10, -10, 8, -8, 5, -5, 0]
    private static let frameInterval: TimeInterval = 0.045

    private let button: NSStatusBarButton
    private let frames: [CGFloat: NSImage]
    private var shakeTimer: Timer?

    var state: State = .off {
        didSet { if shakeTimer == nil { showResting() } }
    }

    init(button: NSStatusBarButton) {
        self.button = button
        frames = Dictionary(uniqueKeysWithValues: Set(Self.shakeAngles).map {
            ($0, Self.arrow(filled: true, angle: $0))
        })
        showResting()
    }

    func shake() {
        shakeTimer?.invalidate()
        var step = 0
        let timer = Timer(timeInterval: Self.frameInterval, repeats: true) { [weak self] timer in
            guard let self, step < Self.shakeAngles.count else {
                timer.invalidate()
                self?.shakeTimer = nil
                self?.showResting()
                return
            }
            self.button.image = self.frames[Self.shakeAngles[step]]
            step += 1
        }
        RunLoop.main.add(timer, forMode: .common)
        shakeTimer = timer
    }

    private func showResting() {
        switch state {
        case .off: button.image = Self.arrow(filled: false)
        case .on: button.image = frames[0]
        case .needsPermission: button.image = Self.warning()
        }
    }

    /// The cursor arrow, centered on `center`. At scale 1 it is about 12 x 19 pt.
    static func arrowPath(center: NSPoint, scale: CGFloat, angle: CGFloat = 0) -> NSBezierPath {
        // Measured from the tip, with y pointing down.
        let points: [(CGFloat, CGFloat)] = [
            (0, 0), (0, 16.5), (3.8, 12.9), (6.3, 18.6), (8.8, 17.5), (6.3, 11.9), (11.5, 11.9),
        ]
        let path = NSBezierPath()
        for (index, point) in points.enumerated() {
            let centered = NSPoint(x: point.0 - 5.75, y: 9.3 - point.1)
            if index == 0 { path.move(to: centered) } else { path.line(to: centered) }
        }
        path.close()
        path.lineJoinStyle = .round

        let transform = NSAffineTransform()
        transform.translateX(by: center.x, yBy: center.y)
        transform.rotate(byDegrees: angle)
        transform.scale(by: scale)
        path.transform(using: transform as AffineTransform)
        return path
    }

    /// The menu bar arrow, outlined or filled.
    static func arrow(filled: Bool, angle: CGFloat = 0) -> NSImage {
        let image = NSImage(size: NSSize(width: 22, height: 20), flipped: false) { rect in
            let path = arrowPath(center: NSPoint(x: rect.midX, y: rect.midY), scale: 0.78, angle: angle)
            path.lineWidth = 1.4
            NSColor.black.set()
            path.stroke()
            if filled { path.fill() }
            return true
        }
        return finish(image)
    }

    static func warning() -> NSImage {
        let config = NSImage.SymbolConfiguration(pointSize: 15, weight: .regular)
        return finish(NSImage(systemSymbolName: "exclamationmark.triangle", accessibilityDescription: nil)?
            .withSymbolConfiguration(config) ?? NSImage())
    }

    private static func finish(_ image: NSImage) -> NSImage {
        image.isTemplate = true
        image.accessibilityDescription = "BuruMouse"
        return image
    }
}
