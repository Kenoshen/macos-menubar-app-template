import AppKit

final class AppDelegate: NSObject, NSApplicationDelegate {
    private let feature = MainFeature()
    private var hotKey: HotKey?
    private var statusItem: StatusItemController?
    // nil when this build can't update (see Updater.start).
    private let updater = Updater.start()

    func applicationDidFinishLaunching(_ notification: Notification) {
        // Global shortcut ⌃⌥⌘K (Carbon virtual key 40 is "K"; see Carbon's Events.h for others).
        // Delete these lines if the app doesn't need a shortcut.
        let hotKey = HotKey(keyCode: 40, modifiers: HotKey.control | HotKey.option | HotKey.command) { [feature] in
            feature.run()
        }
        self.hotKey = hotKey

        statusItem = StatusItemController(
            shortcut: hotKey != nil ? Shortcut(display: "⌃⌥⌘K", keyEquivalent: "k") : nil,
            updater: updater,
            runFeature: { [feature] in feature.run() })

        // After launch finishes, so the menu bar icon is already showing.
        DispatchQueue.main.async {
            Welcome.showIfFirstLaunch(shortcut: hotKey != nil ? "⌃⌥⌘K" : nil)
        }
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        false
    }
}
