# macOS menu bar app template

A starting point for small macOS menu bar apps that people download and install. It handles the parts every such app needs and nobody wants to redo:

- A menu bar icon and menu, with no Dock icon
- A global keyboard shortcut (no Accessibility permission needed)
- Launch at Login, offered once in a welcome window on first launch
- One copy at a time (a second launch quits right away)
- Automatic updates with [Sparkle](https://sparkle-project.org)
- Developer ID signing and Apple notarization, so the app opens on other Macs without security warnings
- A DMG installer with an icon, a background and a drag-to-Applications arrow
- A GitHub Actions workflow that does all of the above when you push a version tag

The app itself does one placeholder thing (says hello). Replace that with your feature.

## Requirements

- macOS 13 or later, with Xcode or the Command Line Tools (`xcode-select --install`)
- `brew install create-dmg gh`
- A paid Apple Developer account, for signing and notarization. You can build and run locally without one.

## Start a new app

1. On GitHub, click **Use this template** → **Create a new repository**. Make it public if you want people to download releases without a GitHub login.
2. Clone it and run setup with your app's name, a bundle ID and the repository:
   ```sh
   scripts/setup.sh ClipKeeper com.yourcompany.clipkeeper yourname/clipkeeper
   ```
   This renames the Swift targets, fills in `app.env` and `Resources/Info.plist`, points the test workflow at your branch, and redraws the icon and installer background with the new name.
3. Build and run it:
   ```sh
   swift run                 # quick run from the terminal (no Launch at Login)
   scripts/build-app.sh      # real app bundle and DMG in build/
   open build/ClipKeeper.app
   ```
   The welcome window appears once. To see it again, run `defaults delete com.yourcompany.clipkeeper hasShownWelcome`.
4. Commit.

`swift run` is fine for trying code, but Launch at Login and updates only work from the bundle that `build-app.sh` makes.

## Where your code goes

| Path | What it is |
|---|---|
| `Sources/<App>/MainFeature.swift` | The placeholder feature. Replace it. |
| `Sources/<App>/StatusItemController.swift` | The menu bar icon (any SF Symbol name) and menu items |
| `Sources/<App>/AppDelegate.swift` | Startup: the shortcut, the menu, the updater, the welcome |
| `Sources/<App>Core/` | Logic with no AppKit, so `swift test` can cover it. `Greeting.swift` is the example to replace. |
| `Sources/<App>/HotKey.swift`, `LoginItem.swift`, `Welcome.swift`, `Updater.swift` | Reusable pieces you usually leave alone |
| `Resources/Info.plist` | Bundle settings. `LSUIElement` hides the Dock icon. |
| `app.env` | Name, bundle ID and repository. Every script and the release workflow read it. |
| `scripts/art/` | Code that draws the icon and installer background |

To change the shortcut, edit the key code and modifiers in `AppDelegate.swift`. Carbon's `Events.h` lists the key codes (`kVK_ANSI_K` is 40). To drop the shortcut, delete those lines and pass `nil` as the shortcut.

### Icon and installer background

The placeholder icon is your app's first letter on a blue tile. You have two ways to replace it:

- Put a designed 1024×1024 PNG at `Resources/AppIcon.png`.
- Or change `drawSymbol` and `tileColors` in `scripts/art/make-icon.swift`.

Then run `scripts/art/build-art.sh` and commit the regenerated `Resources/AppIcon.icns` and `Resources/dmg-background.tiff`. Keep the drawing inside the 824-point rounded square, which is the size macOS expects within the 1024 canvas.

The installer background's text and arrow are in `scripts/art/make-dmg-background.swift`. If you move the arrow, change the icon positions in `scripts/build-app.sh` to match.

### A regular Dock app instead

For an app with a window and a Dock icon rather than a menu bar icon, keep the build, signing, update and release parts and swap out the menu bar parts. [ViComp](https://github.com/Kenoshen/vicomp) is a worked example.

1. In `Resources/Info.plist`, delete the `LSUIElement` key.
2. Delete `main.swift`, `AppDelegate.swift`, `StatusItemController.swift`, `MainFeature.swift`, `HotKey.swift` and `Welcome.swift` (its text says the app is in the menu bar). Keep `LoginItem.swift` only if the app should launch at login. macOS already keeps one copy of a bundled app running, so `SingleInstance` and its tests can go too.
3. Add a SwiftUI entry point with a window and the update command:
   ```swift
   import Sparkle
   import SwiftUI

   final class Updates: ObservableObject {
       let controller = Updater.start()
   }

   @main
   struct MyApp: App {
       @StateObject private var updates = Updates()

       var body: some Scene {
           Window(AppInfo.name, id: "main") {
               ContentView()
           }
           .commands {
               CommandGroup(after: .appInfo) {
                   Button("Check for Updates…") { updates.controller?.checkForUpdates(nil) }
                       .disabled(updates.controller == nil)
               }
           }
       }
   }
   ```
4. In `scripts/art/make-dmg-background.swift`, change the line that says the app lives in the menu bar, then run `scripts/art/build-art.sh`.

## Signing and notarization (once per Apple team)

You need two things from Apple. Both belong to your developer team, not to one app, so keep the files and reuse them for every app you make from this template.

Keep them in a private folder outside any repository, backed up somewhere like a cloud drive. The examples use `~/Keys/apple`.

### Developer ID Application certificate

This certificate signs the app so other Macs trust it. Only the team's Account Holder can create one.

```sh
scripts/signing/new-developer-id.sh ~/Keys/apple
```

That writes a private key and a certificate signing request. At [developer.apple.com → Certificates](https://developer.apple.com/account/resources/certificates/list), click **+**, choose **Developer ID Application**, then **G2 Sub-CA**, and upload `DeveloperID.certSigningRequest`. Don't check any of the Services boxes. Download the `.cer`, but don't double-click it. Then:

```sh
scripts/signing/make-p12.sh ~/Keys/apple ~/Downloads/developerID_application.cer
```

That builds `developer-id.p12` and its password file for GitHub, installs the certificate in your login keychain, and prints the fingerprint for local signed builds.

The scripts skip Keychain Access on purpose. Keychain Access can save the private key in a keychain it won't export from. You end up with a certificate that signs on your Mac but can never reach CI.

### App Store Connect API key (for notarization)

At [App Store Connect → Users and Access → Integrations](https://appstoreconnect.apple.com/access/integrations/api), open **Team Keys** and click **+**. Name it, give it the **Developer** role, and download the `.p8` into your keys folder. Apple only lets you download it once. Write down the **Key ID** from its row and the **Issuer ID** above the table.

## Auto-updates (once per app)

Sparkle checks a feed once a day and offers new versions. Each app gets its own signing key, so an update can only come from you:

```sh
scripts/signing/sparkle-keys.sh ~/Keys/clipkeeper
```

This writes the public key into `Resources/Info.plist`, which you commit. It exports the private key to the folder and also keeps it in your login keychain. If you lose the private key, installed copies will refuse every future update, and each Mac will need a manual reinstall.

Until the key is there, and always under `swift run`, the app doesn't start Sparkle and shows **Check for Updates…** disabled. System profiling is off (`SUEnableSystemProfiling`), so update checks send no information about the Mac.

How the feed works: each release uploads an `appcast.xml` next to the DMG. `SUFeedURL` points at `releases/latest/download/appcast.xml`, which GitHub redirects to the newest release. You don't need GitHub Pages or a server.

## Release secrets

The release workflow needs six repository secrets:

| Secret | Value |
|---|---|
| `DEVELOPER_ID_P12_BASE64` | `developer-id.p12`, base64-encoded |
| `DEVELOPER_ID_P12_PASSWORD` | Contents of `developer-id.p12-password.txt` |
| `NOTARY_KEY_P8_BASE64` | The `.p8` API key, base64-encoded |
| `NOTARY_KEY_ID` | The API key's Key ID |
| `NOTARY_ISSUER_ID` | Your team's Issuer ID |
| `SPARKLE_ED_PRIVATE_KEY` | Contents of `sparkle-ed25519-private.key` |

One command sets all six. It reads the files straight into `gh` and prints nothing secret:

```sh
scripts/signing/set-github-secrets.sh ~/Keys/apple ~/Keys/apple/AuthKey_XXXXXXXXXX.p8 <key id> <issuer id> \
    ~/Keys/clipkeeper/sparkle-ed25519-private.key
```

## Releasing

```sh
git tag v1.0.0
git push origin v1.0.0
```

The workflow runs the tests and builds a universal (Apple silicon and Intel) app. It signs and notarizes the DMG, writes the update feed and publishes a GitHub release with both. It takes about three minutes.

Version tags must always increase. Sparkle compares versions and only offers newer ones.

The first release is the one people install by hand: open the DMG and drag the app to Applications. Every later release reaches them through the app's update check, or right away from **Check for Updates…** in the menu.

### Signed builds on your Mac

```sh
SIGN_IDENTITY=<fingerprint from make-p12.sh> \
NOTARY_KEY_PATH=~/Keys/apple/AuthKey_XXXXXXXXXX.p8 NOTARY_KEY_ID=<key id> NOTARY_ISSUER_ID=<issuer id> \
VERSION=1.0.0 scripts/build-app.sh
```

Leave out the `NOTARY_` variables to sign without notarizing. Leave out `SIGN_IDENTITY` to get an ad-hoc build that only runs on your Mac.

To generate a feed locally, run `SPARKLE_KEY_FILE=~/Keys/clipkeeper/sparkle-ed25519-private.key scripts/make-appcast.sh 1.0.0`.

## Troubleshooting

**"Developer ID Application: no identity found" in CI.** The `.p12` holds the wrong certificate (often an Apple Development one) or no private key. Run `openssl pkcs12 -in developer-id.p12 -nokeys | grep subject` (it asks for the `.p12` password) to see what's inside. Rebuild it with `make-p12.sh`.

**"ambiguous" signing identity on your Mac.** You have more than one certificate named "Developer ID Application". Pass the SHA-1 fingerprint as `SIGN_IDENTITY` instead of the name. `security find-identity -v -p codesigning` lists them.

**Creating the certificate says "This operation can only be performed by the Account Holder".** Xcode can show an out-of-date role. Check **Membership details** at developer.apple.com. If you're the Account Holder there, use the website and the scripts above instead of Xcode.

**Revoking an old Developer ID certificate.** Apple only lets Developer Program Support revoke these, because revoking also blocks every app already signed with one. An unused certificate is harmless and expires on its own.

**The DMG window is the wrong size, or "AppleEvent timed out".** `create-dmg` scripts Finder to lay out the window. The first time, macOS asks whether your terminal may control Finder; allow it and build again. Tiling window managers (yabai, Amethyst, Rectangle's auto-snap) can resize the window mid-build. Exclude Finder from tiling while you build, for example `yabai -m rule --add app="^Finder$" manage=off`. GitHub's runners have no window manager, so releases are fine.

**Notarization fails.** The script prints Apple's log. The usual cause is something inside the bundle that isn't signed with the hardened runtime. If you add frameworks or helper tools, sign them in `build-app.sh` before the app itself, the way it signs Sparkle.

**An update downloads but won't install.** The DMG's bytes no longer match the signature in `appcast.xml`. Anything that changes the DMG after `make-appcast.sh` runs (re-signing, re-stapling) breaks it. Generate the feed last.

## License

[MIT No Attribution](LICENSE). Apps made from this template don't need to include the license or credit it. Replace `LICENSE` with your own app's license after running `setup.sh`.

Sparkle, which the app downloads as a dependency, has its own MIT license. Its terms apply to the copy bundled inside your app, so `build-app.sh` copies Sparkle's license into the app's `Contents/Resources`, along with your `LICENSE` (replace the template's first, or that's the one that ships).
