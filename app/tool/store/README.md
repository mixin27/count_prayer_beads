# Store listing tools

Scripts for the App Store and Google Play listings. The listing copy, the
store-form answers, raw captures and the generated images live in
`internal/store/` at the repository root (git-ignored), next to the upload
keystore in `internal/keystore/`. See `docs/release.md`.

| Script      | What it does                                                                                                                                                                       |
| ----------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `render.py` | Turns portrait captures into framed, captioned screenshots for both stores, plus the App Store header, search-results art and search preview, and Play's feature graphic and icon. |

## Screenshots

1. Start an Android phone emulator (a Pixel 9 Pro gives 1280×2856 captures) and put its status bar in demo mode:

   ```bash
   adb shell settings put global sysui_demo_allowed 1
   adb shell am broadcast -a com.android.systemui.demo -e command enter
   adb shell am broadcast -a com.android.systemui.demo -e command clock -e hhmm 0941
   adb shell am broadcast -a com.android.systemui.demo -e command battery -e level 100 -e plugged false
   adb shell am broadcast -a com.android.systemui.demo -e command network -e wifi show -e level 4
   adb shell am broadcast -a com.android.systemui.demo -e command notifications -e visible false
   ```

2. Set up the app (a few counters, a routine, some history) and capture each screen with
   `adb exec-out screencap -p > internal/store/raw/<name>.png`, using the names in `SHOTS` in `render.py`.
3. Tablet captures go in `internal/store/raw/tablet/` with the same names. The iPad Pro 13-inch simulator
   captures at exactly 2064×2752: `xcrun simctl status_bar <udid> override --time 9:41 --batteryState charged --batteryLevel 100`,
   then `xcrun simctl io <udid> screenshot internal/store/raw/tablet/<name>.png`. Run the app with `flutter run`; a debug
   build launched without it can stay blank. Tablet sets are skipped when there are no tablet captures.
4. `python3 app/tool/store/render.py` writes everything to `internal/store/assets/`.

| Output                                         | Size                              |
| ---------------------------------------------- | --------------------------------- |
| App Store iPhone 6.9" / 6.3" / 6.5"            | 1320×2868 / 1206×2622 / 1284×2778 |
| App Store iPhone Duo                           | 1398×2034                         |
| App Store iPad 13" (tablet captures)           | 2064×2752                         |
| App Store header / search results art          | 3840×1646 / 3840×2560             |
| App Store search-result preview (not uploaded) | 1170 wide                         |
| Google Play phone                              | 1080×1920                         |
| Google Play 7" / 10" tablet (tablet captures)  | 1200×1920 / 1600×2560             |
| Google Play feature graphic / icon             | 1024×500 / 512×512                |
