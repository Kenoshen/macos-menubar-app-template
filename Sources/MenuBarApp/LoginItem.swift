import ServiceManagement

/// Launch at Login via SMAppService (macOS 13+). Only works from an app bundle,
/// so test it with scripts/build-app.sh, not `swift run`.
enum LoginItem {
    static var isEnabled: Bool {
        SMAppService.mainApp.status == .enabled
    }

    /// Registers or unregisters the app as a login item. Throws on failure.
    static func setEnabled(_ enabled: Bool) throws {
        if enabled {
            try SMAppService.mainApp.register()
        } else {
            try SMAppService.mainApp.unregister()
        }
    }
}
