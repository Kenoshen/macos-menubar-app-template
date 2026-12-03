import Foundation

enum AppInfo {
    /// The app's display name from Info.plist (falls back to the process name under `swift run`).
    static var name: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleName") as? String
            ?? ProcessInfo.processInfo.processName
    }
}
