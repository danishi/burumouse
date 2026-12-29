import Foundation

/// User preferences, persisted in UserDefaults.
final class Settings {
    static let intervals: [TimeInterval] = [30, 60, 180, 300]
    static let durations: [TimeInterval] = [0, 3600, 2 * 3600, 4 * 3600, 8 * 3600]

    private let store: UserDefaults

    init(store: UserDefaults = .standard) {
        self.store = store
        store.register(defaults: ["interval": 60.0])
    }

    var isOn: Bool {
        get { store.bool(forKey: "isOn") }
        set { store.set(newValue, forKey: "isOn") }
    }

    /// Seconds without input before the cursor is nudged.
    var interval: TimeInterval {
        get { max(5, store.double(forKey: "interval")) }
        set { store.set(newValue, forKey: "interval") }
    }

    /// Seconds until BuruMouse turns itself off. 0 means never.
    var duration: TimeInterval {
        get { store.double(forKey: "duration") }
        set { store.set(newValue, forKey: "duration") }
    }

    /// When the current session ends. Persisted so that a restart does not extend it.
    var deadline: Date? {
        get { store.object(forKey: "deadline") as? Date }
        set { store.set(newValue, forKey: "deadline") }
    }

    var didSetUpLoginItem: Bool {
        get { store.bool(forKey: "didSetUpLoginItem") }
        set { store.set(newValue, forKey: "didSetUpLoginItem") }
    }
}

/// Picks Japanese or English to match the system language.
func L(_ ja: String, _ en: String) -> String {
    Locale.preferredLanguages.first?.hasPrefix("ja") == true ? ja : en
}
