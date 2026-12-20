# Releasing Beads

## Identity

| | |
| --- | --- |
| Name on the home screen | Beads |
| Store names | Beads: Quiet Counter (App Store), Beads: Quiet Tally Counter (Google Play) |
| Bundle ID / application ID | `dev.mixin27.beads` (permanent once uploaded) |
| Dart package | `count_prayer_beads` (internal only, never shown) |
| Privacy policy | https://kyawzayartun.com/apps/beads/privacy |
| Project page | https://kyawzayartun.com/projects/beads |

## What lives where

- **In git:** the app, the icon source (`app/tool/make_icon.py`, `app/assets/icon/`), the store tools (`app/tool/store/`).
- **In `app/android/` (git-ignored):** the upload keystore (`beads-upload.jks`) and `key.properties`. Back both up somewhere safe: losing the upload key means asking Google to reset it.
- **In `internal/` (git-ignored):** the listing pack, raw captures and rendered store graphics (`internal/store/`).

## Version

`version:` in `app/pubspec.yaml` is `x.y.z+build`. Raise the build number for every upload to either store, and add the release to [CHANGELOG.md](../CHANGELOG.md).

## App icon

`python3 app/tool/make_icon.py && (cd app && dart run flutter_launcher_icons)` redraws the bead ring from the Calm tokens and regenerates every iOS and Android size, including the Android adaptive and themed (monochrome) icons. The tool also rewrites `ASSETCATALOG_COMPILER_GENERATE_SWIFT_ASSET_SYMBOL_EXTENSIONS` in `app/ios/Runner.xcodeproj/project.pbxproj` to `AppIcon`; set it back to `YES` before committing.

## Android

1. Once, create the upload key (keep the passwords in your password manager):

   ```bash
   keytool -genkeypair -v -keystore app/android/beads-upload.jks -alias upload -keyalg RSA -keysize 2048 -validity 10000
   ```

   and `app/android/key.properties` (`storeFile` is relative to `app/android/`, or an absolute path):

   ```properties
   storeFile=beads-upload.jks
   storePassword=…
   keyAlias=upload
   keyPassword=…
   ```

   Without these files release builds are signed with the debug key, which Play rejects; the build prints a warning when that happens. `android/.gitignore` keeps `key.properties` and `*.jks` out of git.

   Play remembers the key of the first bundle you upload as the upload key. To check which key signed a bundle:

   ```bash
   keytool -printcert -jarfile app/build/app/outputs/bundle/release/app-release.aab | grep SHA1
   ```

   It must match the upload key certificate in Play Console → Test and release → App integrity → App signing.
2. `cd app && flutter build appbundle --release`, then upload `build/app/outputs/bundle/release/app-release.aab` to Play internal testing. Enrol in Play App Signing when asked.

## iOS

1. In Xcode, set the Runner team and let it manage signing for `dev.mixin27.beads`; create the app in App Store Connect with the same bundle ID.
2. `cd app && flutter build ipa --release`, then upload `build/ios/ipa/*.ipa` with Transporter (or archive from Xcode) and add it to TestFlight.
3. `ITSAppUsesNonExemptEncryption` is false in `Info.plist`, so there is no export compliance question per build. The plugins (wakelock_plus, sqlite3, path_provider) ship their own privacy manifests; check Xcode's privacy report on the archive.

## Store listing and screenshots

The listing pack is `internal/store/listing.md`: every field for both stores with its limit, the review notes, age rating, App Privacy and Data safety answers. `python3 internal/store/check_lengths.py` checks the limits.

Screenshots and Play graphics come from real captures: see [app/tool/store/README.md](../app/tool/store/README.md).

## Before the first upload

- [ ] Upload key created and backed up
- [ ] Privacy policy and project page live on the portfolio
- [ ] Support email filled in `internal/store/listing.md`
- [ ] iPad: keep support (needs 13" iPad screenshots and a check of the iPad layout) or make the app iPhone-only
- [ ] Haptics, sound and force-quit checked on a real phone
