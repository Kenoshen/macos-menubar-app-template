import Foundation

/// Decides whether Sparkle can run in this build.
public enum UpdateSupport {
    /// True only for a real app bundle whose Info.plist carries a public key from
    /// scripts/signing/sparkle-keys.sh. Under `swift run` there is no bundle, and
    /// before the key exists Sparkle would show an error at launch.
    public static func isAvailable(bundlePathExtension: String, publicKey: String?) -> Bool {
        guard bundlePathExtension == "app",
              let key = publicKey?.trimmingCharacters(in: .whitespacesAndNewlines),
              !key.isEmpty
        else { return false }
        return !key.hasPrefix("REPLACE")
    }
}
