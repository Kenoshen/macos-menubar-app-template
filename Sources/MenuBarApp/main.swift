import AppKit
import MenuBarAppCore

// Only one copy may run: two copies would both register the global shortcut
// and both show a menu bar icon. Match on executable name so this also works
// for `swift run` builds, which have no bundle identifier.
let executableName = ProcessInfo.processInfo.processName
let running = NSWorkspace.shared.runningApplications.map {
    RunningProcess(pid: $0.processIdentifier, executableName: $0.executableURL?.lastPathComponent)
}
if SingleInstance.anotherInstanceRunning(
    selfPID: ProcessInfo.processInfo.processIdentifier,
    executableName: executableName,
    among: running
) {
    exit(0)
}

let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate
// Menu bar only: no Dock icon, no app menu (LSUIElement in Info.plist does the same for the bundle).
app.setActivationPolicy(.accessory)
app.run()
