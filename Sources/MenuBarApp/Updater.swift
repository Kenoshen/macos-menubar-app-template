import Foundation
import MenuBarAppCore
import Sparkle

enum Updater {
    /// Starts Sparkle, which checks the appcast named by SUFeedURL in Info.plist
    /// on a daily schedule. Returns nil when this build can't update: under
    /// `swift run`, or before scripts/signing/sparkle-keys.sh has written a real
    /// public key into Info.plist.
    static func start() -> SPUStandardUpdaterController? {
        let key = Bundle.main.object(forInfoDictionaryKey: "SUPublicEDKey") as? String
        guard UpdateSupport.isAvailable(
            bundlePathExtension: Bundle.main.bundleURL.pathExtension, publicKey: key)
        else { return nil }
        return SPUStandardUpdaterController(
            startingUpdater: true, updaterDelegate: nil, userDriverDelegate: nil)
    }
}
