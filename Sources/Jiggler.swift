import AppKit
import IOKit.pwr_mgt

/// Nudges the cursor once the user has been idle for `interval` seconds.
///
/// There is no polling: a single timer is set for the moment the idle time could
/// first reach the interval, and set again if the user was active in the meantime.
final class Jiggler {
    var onJiggle: (() -> Void)?

    private var interval: TimeInterval = 60
    private var timer: Timer?
    private var activity: NSObjectProtocol?
    private var lastJiggle = Date.distantPast
    private var assertionID = IOPMAssertionID(0)

    static var isTrusted: Bool { AXIsProcessTrusted() }

    /// Shows the system prompt that leads to the Accessibility settings.
    static func requestTrust() {
        let key = kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String
        _ = AXIsProcessTrustedWithOptions([key: true] as CFDictionary)
    }

    func start(interval: TimeInterval) {
        self.interval = interval
        if activity == nil {
            // Keeps the display awake, and keeps App Nap from delaying the timer.
            activity = ProcessInfo.processInfo.beginActivity(
                options: [.userInitiated, .idleDisplaySleepDisabled],
                reason: "BuruMouse is on")
        }
        scheduleNext()
    }

    func stop() {
        timer?.invalidate()
        timer = nil
        if let activity { ProcessInfo.processInfo.endActivity(activity) }
        activity = nil
    }

    /// Moves the cursor a few points and puts it back.
    func jiggle() {
        guard Self.isTrusted, NSEvent.pressedMouseButtons == 0,
              let origin = CGEvent(source: nil)?.location else { return }
        lastJiggle = Date()

        post(Self.nudged(origin))
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) { self.post(origin) }

        // Tells the power manager as well, which resets the screen saver countdown.
        IOPMAssertionDeclareUserActivity(
            "BuruMouse" as CFString, kIOPMUserActiveLocal, &assertionID)
        onJiggle?()
    }

    private func tick() {
        if Self.delay(idle: idleTime, interval: interval) <= 0 { jiggle() }
        scheduleNext()
    }

    private func scheduleNext() {
        timer?.invalidate()
        // The lower bound avoids a busy loop when a nudge had to be skipped.
        let delay = max(1, Self.delay(idle: idleTime, interval: interval))
        let next = Timer(timeInterval: delay, repeats: false) { [weak self] _ in self?.tick() }
        next.tolerance = min(1, delay * 0.05)
        RunLoop.main.add(next, forMode: .common)
        timer = next
    }

    private var idleTime: TimeInterval {
        let anyInput = CGEventType(rawValue: ~0)!
        let system = CGEventSource.secondsSinceLastEventType(.combinedSessionState, eventType: anyInput)
        return min(system, Date().timeIntervalSince(lastJiggle))
    }

    static func delay(idle: TimeInterval, interval: TimeInterval) -> TimeInterval {
        interval - idle
    }

    /// A point 4 pt away that is still on a display, so the nudge is never clamped to nothing.
    static func nudged(_ point: CGPoint) -> CGPoint {
        let right = CGPoint(x: point.x + 4, y: point.y)
        var count: UInt32 = 0
        CGGetDisplaysWithPoint(right, 0, nil, &count)
        return count > 0 ? right : CGPoint(x: point.x - 4, y: point.y)
    }

    private func post(_ point: CGPoint) {
        CGEvent(mouseEventSource: CGEventSource(stateID: .hidSystemState),
                mouseType: .mouseMoved, mouseCursorPosition: point,
                mouseButton: .left)?.post(tap: .cghidEventTap)
    }
}
