# DAYLINE for macOS

This directory contains a native SwiftUI macOS app and a separate native Screen Saver module.

## Native app features

- Clock: 12/24-hour mode, seconds, date, alignment, font size and color settings.
- Timer: configurable countdown, pause, resume and reset.
- Stopwatch: centisecond display and lap list.
- World clock: Tokyo, London, New York, Los Angeles, Singapore and Sydney.
- Tasks: add, complete, filter and delete local tasks.
- Schedule: add and remove dated agenda entries.
- Focus: 15/25/45/60/90-minute sessions with recorded focus totals.
- Data management: JSON backup export and import with a replacement confirmation.

## Local data and privacy

Tasks, agenda entries and focus records are stored as JSON under the user's macOS Application Support directory in the DAYLINE folder. No account, cloud sync, analytics, microphone, camera or location permission is required. Import explicitly replaces the current workspace only after a confirmation dialog. Export a backup before importing if the current data matters.

The current timer and stopwatch are session tools; their live in-progress state is not persisted across app termination. Focus records are saved when the user ends a session. JSON import/export uses the Web app's tasks/events/sessions structure so the two editions can exchange those core records by a deliberate file transfer. Web voice memos, notes, alarms and theme settings are not imported into the Mac workspace.

## Build the app

Requires Xcode on macOS 13 or later.

```sh
xcodebuild -project DAYLINE.xcodeproj -scheme DAYLINE -configuration Release CODE_SIGNING_ALLOWED=NO build
```

## Build the Screen Saver

See [ScreenSaver/README.md](ScreenSaver/README.md). The Screen Saver is a separate `.saver` bundle. It displays only local time/date and does not read the app's tasks or personal workspace data.

## Development artifacts

The GitHub Actions workflow `.github/workflows/build-dayline-mac.yml` builds unsigned ZIP artifacts and an unsigned development PKG containing the app and Screen Saver. The PKG installs the app under `/Applications` and the Screen Saver under `/Library/Screen Savers`; installation may require administrator approval. These artifacts are for testing only and may trigger macOS security warnings. General distribution requires device testing, Developer ID signing, notarization and a verified installer.
