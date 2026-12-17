# DAYLINE Screen Saver for macOS

This target builds a native macOS Screen Saver bundle (.saver) using Apple's ScreenSaver framework. It is separate from the browser clock and SwiftUI window app. Preferences use ScreenSaverDefaults, the framework-specific preference store.

## Build

Requires Xcode on macOS 13 or later.

    cd macOS/ScreenSaver
    xcodebuild -project DAYLINESaver.xcodeproj -scheme DAYLINESaver -configuration Release -derivedDataPath build CODE_SIGNING_ALLOWED=NO build

The product is build/Build/Products/Release/DAYLINESaver.saver.

## Install locally

1. Quit System Settings if it is open.
2. Copy DAYLINESaver.saver into ~/Library/Screen Savers/ (create the folder if needed).
3. Open System Settings → Screen Saver and select DAYLINE Screen Saver.
4. Use the screen saver preview to verify it before setting a hot corner or start delay.

For a local unsigned build, macOS may show a security warning. Only install builds from a source you trust. This development build is not Developer ID signed or notarized; a signed/notarized release is a separate release step.

## GitHub Actions artifact

The repository workflow builds an unsigned .saver bundle on an Apple-hosted macOS runner and uploads a ZIP artifact. Download the artifact from the successful workflow run, unzip it, then follow the local install steps above.

The bundle currently displays local time and date. It does not access the network or provide emergency alerts.
