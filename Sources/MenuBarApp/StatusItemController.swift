import AppKit
import Sparkle

struct Shortcut {
    /// Shown to people, e.g. "⌃⌥⌘K".
    let display: String
    /// The menu item's key equivalent (shown with ⌃⌥⌘ in the menu).
    let keyEquivalent: String
}

/// The menu bar icon and its menu.
final class StatusItemController: NSObject, NSMenuDelegate {
    private let statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
    private let runFeature: () -> Void
    private let loginItem = NSMenuItem(title: "Launch at Login", action: nil, keyEquivalent: "")

    init(shortcut: Shortcut?, updater: SPUStandardUpdaterController?, runFeature: @escaping () -> Void) {
        self.runFeature = runFeature
        super.init()

        // Any SF Symbol name works here: https://developer.apple.com/sf-symbols/
        statusItem.button?.image = NSImage(
            systemSymbolName: "sparkles", accessibilityDescription: AppInfo.name)

        let menu = NSMenu()
        menu.delegate = self

        // The app's main action. Rename and add items for the real feature.
        let main = NSMenuItem(title: "Say Hello…", action: #selector(runMain), keyEquivalent: shortcut?.keyEquivalent ?? "")
        main.keyEquivalentModifierMask = [.control, .option, .command]
        main.target = self
        menu.addItem(main)

        if shortcut == nil {
            let note = NSMenuItem(title: "Shortcut unavailable (used by another app)", action: nil, keyEquivalent: "")
            note.isEnabled = false
            menu.addItem(note)
        }

        menu.addItem(.separator())
        loginItem.action = #selector(toggleLoginItem)
        loginItem.target = self
        loginItem.state = LoginItem.isEnabled ? .on : .off
        menu.addItem(loginItem)

        // Sparkle validates this item (disabled while a check is in progress). With
        // no updater the item has no action, so the menu shows it disabled.
        let updates = NSMenuItem(title: "Check for Updates…", action: nil, keyEquivalent: "")
        if let updater {
            updates.action = #selector(SPUStandardUpdaterController.checkForUpdates(_:))
            updates.target = updater
        } else {
            updates.toolTip = "Updates work in app bundles built after scripts/signing/sparkle-keys.sh."
        }
        menu.addItem(updates)

        menu.addItem(.separator())
        let quit = NSMenuItem(title: "Quit \(AppInfo.name)", action: #selector(quit), keyEquivalent: "")
        quit.target = self
        menu.addItem(quit)

        statusItem.menu = menu
    }

    func menuNeedsUpdate(_ menu: NSMenu) {
        // The setting can also change in System Settings → General → Login Items.
        loginItem.state = LoginItem.isEnabled ? .on : .off
    }

    @objc private func runMain() {
        runFeature()
    }

    @objc private func toggleLoginItem() {
        do {
            try LoginItem.setEnabled(!LoginItem.isEnabled)
        } catch {
            NSApp.activate(ignoringOtherApps: true)
            let alert = NSAlert()
            alert.messageText = "Couldn't change Launch at Login"
            alert.informativeText = error.localizedDescription
            alert.runModal()
        }
        loginItem.state = LoginItem.isEnabled ? .on : .off
    }

    @objc private func quit() {
        NSApp.terminate(nil)
    }
}
