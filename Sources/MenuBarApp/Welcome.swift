import AppKit

/// One-time welcome shown on first launch: explains where the app lives (it has
/// no Dock icon) and offers to launch it at login.
/// To see it again while developing: `defaults delete <bundle id> hasShownWelcome`.
enum Welcome {
    private static let shownKey = "hasShownWelcome"

    static func showIfFirstLaunch(shortcut: String?) {
        let defaults = UserDefaults.standard
        guard !defaults.bool(forKey: shownKey) else { return }
        defaults.set(true, forKey: shownKey)

        // Already set up (for example, enabled from the menu in an earlier version).
        guard !LoginItem.isEnabled else { return }

        let name = AppInfo.name
        let howTo = shortcut.map { "Press \($0), or click the \(name) icon in the menu bar, to get started." }
            ?? "Click the \(name) icon in the menu bar to get started."

        NSApp.activate(ignoringOtherApps: true)
        let alert = NSAlert()
        alert.messageText = "\(name) is in your menu bar"
        alert.informativeText = """
            \(howTo)

            Open \(name) automatically when you log in?
            """
        alert.addButton(withTitle: "Launch at Login")
        alert.addButton(withTitle: "Not Now")
        guard alert.runModal() == .alertFirstButtonReturn else { return }

        do {
            try LoginItem.setEnabled(true)
        } catch {
            let failure = NSAlert()
            failure.messageText = "Couldn't turn on Launch at Login"
            failure.informativeText = """
                \(error.localizedDescription)

                You can try again later from the \(name) menu: Launch at Login.
                """
            failure.runModal()
        }
    }
}
