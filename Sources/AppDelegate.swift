import AppKit
import ServiceManagement

final class AppDelegate: NSObject, NSApplicationDelegate {
    private let settings = Settings()
    private let jiggler = Jiggler()
    private var statusItem: NSStatusItem!
    private var icon: CursorIcon!
    private var deadlineTimer: Timer?
    private var permissionTimer: Timer?
    private var isLocked = false

    func applicationDidFinishLaunching(_ notification: Notification) {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        let button = statusItem.button!
        button.target = self
        button.action = #selector(clicked)
        button.sendAction(on: [.leftMouseUp, .rightMouseUp])
        icon = CursorIcon(button: button)
        jiggler.onJiggle = { [weak self] in self?.icon.shake() }

        observeSystem()
        setUpLoginItemOnce()
        if settings.isOn && !Jiggler.isTrusted { Jiggler.requestTrust() }
        refresh()
    }

    // MARK: On / off

    @objc private func clicked() {
        let event = NSApp.currentEvent
        if event?.type == .rightMouseUp || event?.modifierFlags.contains(.control) == true {
            showMenu()
        } else {
            toggle()
        }
    }

    @objc private func toggle() {
        settings.isOn.toggle()
        resetDeadline()
        if settings.isOn && !Jiggler.isTrusted { Jiggler.requestTrust() }
        refresh()
        // Immediate feedback that it is running.
        if settings.isOn && Jiggler.isTrusted { icon.shake() }
    }

    private func resetDeadline() {
        settings.deadline = settings.isOn && settings.duration > 0
            ? Date(timeIntervalSinceNow: settings.duration) : nil
    }

    /// Brings the timers and the icon in line with the settings and the system state.
    private func refresh() {
        deadlineTimer?.invalidate()
        deadlineTimer = nil
        if let deadline = settings.deadline, deadline <= Date() {
            settings.isOn = false
            settings.deadline = nil
        }

        let trusted = Jiggler.isTrusted
        if settings.isOn && trusted && !isLocked {
            jiggler.start(interval: settings.interval)
        } else {
            jiggler.stop()
        }

        if settings.isOn, let deadline = settings.deadline {
            let timer = Timer(fire: deadline, interval: 0, repeats: false) { [weak self] _ in self?.refresh() }
            RunLoop.main.add(timer, forMode: .common)
            deadlineTimer = timer
        }

        // Check again every few seconds, but only while waiting for the user to allow it.
        permissionTimer?.invalidate()
        permissionTimer = settings.isOn && !trusted
            ? .scheduledTimer(withTimeInterval: 3, repeats: false) { [weak self] _ in self?.refresh() }
            : nil

        icon.state = !settings.isOn ? .off : trusted ? .on : .needsPermission
        statusItem.button?.toolTip = "BuruMouse: \(statusText)"
    }

    private var statusText: String {
        guard settings.isOn else { return L("オフ", "Off") }
        guard Jiggler.isTrusted else {
            return L("カーソルを動かす許可が必要です", "Permission to move the cursor needed")
        }
        guard let deadline = settings.deadline else { return L("オン", "On") }
        let time = DateFormatter.localizedString(from: deadline, dateStyle: .none, timeStyle: .short)
        return L("オン(\(time) まで)", "On until \(time)")
    }

    // MARK: Menu

    private func showMenu() {
        refresh()
        let menu = NSMenu()
        menu.addItem(withTitle: statusText, action: nil, keyEquivalent: "")
        if !Jiggler.isTrusted {
            add(to: menu, L("許可の設定を開く…", "Open Permission Settings…"), #selector(openAccessibility))
        }
        menu.addItem(.separator())
        add(to: menu, settings.isOn ? L("オフにする", "Turn Off") : L("オンにする", "Turn On"), #selector(toggle))
        add(to: menu, L("今すぐ動かす", "Jiggle Now"), Jiggler.isTrusted ? #selector(jiggleNow) : nil)
        menu.addItem(.separator())
        addChoices(to: menu, L("動かすまでの放置時間", "Jiggle After Idle For"), Settings.intervals,
                   current: settings.interval, #selector(chooseInterval))
        addChoices(to: menu, L("自動でオフ", "Turn Off Automatically"), Settings.durations,
                   current: settings.duration, #selector(chooseDuration))
        let login = add(to: menu, L("ログイン時に起動", "Launch at Login"), #selector(toggleLoginItem))
        login.state = SMAppService.mainApp.status == .enabled ? .on : .off
        menu.addItem(.separator())
        add(to: menu, L("BuruMouseを終了", "Quit BuruMouse"), #selector(quit))

        // Attached only while open, so that a left click stays a toggle.
        statusItem.menu = menu
        statusItem.button?.performClick(nil)
        statusItem.menu = nil
    }

    @discardableResult
    private func add(to menu: NSMenu, _ title: String, _ action: Selector?) -> NSMenuItem {
        let item = menu.addItem(withTitle: title, action: action, keyEquivalent: "")
        item.target = self
        return item
    }

    private func addChoices(to menu: NSMenu, _ title: String, _ values: [TimeInterval],
                            current: TimeInterval, _ action: Selector) {
        let submenu = NSMenu()
        for value in values {
            let item = add(to: submenu, Self.label(value), action)
            item.representedObject = value
            item.state = value == current ? .on : .off
        }
        menu.addItem(withTitle: title, action: nil, keyEquivalent: "").submenu = submenu
    }

    private static func label(_ seconds: TimeInterval) -> String {
        let n = Int(seconds)
        if n == 0 { return L("しない", "Never") }
        if n < 60 { return L("\(n)秒", "\(n) seconds") }
        if n < 3600 { return L("\(n / 60)分", n == 60 ? "1 minute" : "\(n / 60) minutes") }
        return L("\(n / 3600)時間後", n == 3600 ? "After 1 hour" : "After \(n / 3600) hours")
    }

    @objc private func jiggleNow() { jiggler.jiggle() }

    @objc private func quit() { NSApp.terminate(nil) }

    @objc private func chooseInterval(_ sender: NSMenuItem) {
        settings.interval = sender.representedObject as! TimeInterval
        refresh()
    }

    @objc private func chooseDuration(_ sender: NSMenuItem) {
        settings.duration = sender.representedObject as! TimeInterval
        resetDeadline()
        refresh()
    }

    @objc private func openAccessibility() {
        Jiggler.requestTrust()
        NSWorkspace.shared.open(URL(string:
            "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility")!)
    }

    // MARK: Login item

    /// Turns on launch at login the first time the app runs from an Applications folder.
    private func setUpLoginItemOnce() {
        guard !settings.didSetUpLoginItem,
              Bundle.main.bundlePath.contains("/Applications/") else { return }
        do {
            try SMAppService.mainApp.register()
            settings.didSetUpLoginItem = true
        } catch {
            NSLog("BuruMouse: could not register the login item: \(error)")
        }
    }

    @objc private func toggleLoginItem() {
        let service = SMAppService.mainApp
        do {
            if service.status == .enabled { try service.unregister() } else { try service.register() }
        } catch {
            NSLog("BuruMouse: could not change the login item: \(error)")
        }
        // macOS may want the user to approve it in System Settings.
        if service.status == .requiresApproval { SMAppService.openSystemSettingsLoginItems() }
    }

    // MARK: System events

    private func observeSystem() {
        let distributed = DistributedNotificationCenter.default()
        distributed.addObserver(self, selector: #selector(screenLocked),
                                name: .init("com.apple.screenIsLocked"), object: nil)
        distributed.addObserver(self, selector: #selector(screenUnlocked),
                                name: .init("com.apple.screenIsUnlocked"), object: nil)
        distributed.addObserver(self, selector: #selector(trustChanged),
                                name: .init("com.apple.accessibility.api"), object: nil)
        // Timers do not advance during sleep.
        NSWorkspace.shared.notificationCenter.addObserver(
            self, selector: #selector(didWake), name: NSWorkspace.didWakeNotification, object: nil)
    }

    @objc private func screenLocked() { isLocked = true; refresh() }
    @objc private func screenUnlocked() { isLocked = false; refresh() }
    @objc private func didWake() { refresh() }

    @objc private func trustChanged() {
        // The notification arrives slightly before the new value can be read.
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { self.refresh() }
    }
}
