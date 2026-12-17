# DAYLINE for macOS

This directory contains the native SwiftUI macOS app and the separate native Screen Saver target.

## Build the app

Requires Xcode on macOS 13 or later.

```sh
xcodebuild -project DAYLINE.xcodeproj -scheme DAYLINE -configuration Release CODE_SIGNING_ALLOWED=NO build
```

The app currently includes:
- A live clock with 12/24-hour, seconds, date, alignment, font-size and color settings.
- A countdown timer with start, pause and reset.
- A stopwatch with lap recording.
- A world clock for Tokyo, London, New York, Los Angeles, Singapore and Sydney.

The app stores appearance settings locally using AppStorage. Timer and stopwatch sessions are currently in-memory and reset when the app process exits. No account, cloud sync, analytics, microphone, camera or location access is required.

## Build the Screen Saver

See [ScreenSaver/README.md](ScreenSaver/README.md). The Screen Saver is a separate .saver bundle and does not read the app's tasks or personal workspace data.

## Development artifacts

The GitHub Actions workflow `.github/workflows/build-dayline-mac.yml` builds unsigned ZIP artifacts for testing. Unsigned development artifacts are not a public release and may trigger macOS security warnings. General distribution requires device testing, Developer ID signing, notarization and a verified installer.
