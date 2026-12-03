import AppKit
import MenuBarAppCore

/// Placeholder for what the app actually does. Replace `run()` (and this file)
/// with the real feature; keep testable logic in MenuBarAppCore.
final class MainFeature {
    func run() {
        NSApp.activate(ignoringOtherApps: true)
        let alert = NSAlert()
        alert.messageText = "Hello from \(AppInfo.name)"
        alert.informativeText = Greeting.message(launchCount: launchCount())
        alert.runModal()
    }

    private func launchCount() -> Int {
        let defaults = UserDefaults.standard
        let count = defaults.integer(forKey: "featureRunCount") + 1
        defaults.set(count, forKey: "featureRunCount")
        return count
    }
}
