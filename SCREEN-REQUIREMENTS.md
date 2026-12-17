# DAYLINE Screen — 正式要件定義書

- Project: DAYLINE Screen
- Publisher: forio.
- Target: macOS
- Delivery: Browser edition + dedicated macOS application
- Design principle: Customizable, calm, legible, low-distraction time display
- Existing product: Build alongside the existing DAYLINE workspace; do not replace or modify its current entry point.

## Product goals
1. Provide an elegant full-screen clock suitable for an idle desktop display.
2. Let users customize typography, size, alignment, colors, background, date, seconds, and motion.
3. Save preferences locally and provide presets.
4. Offer a browser edition with no installation and a native macOS edition with macOS window/full-screen behavior.
5. Respect reduced-motion preferences and avoid unnecessary background work.

## Functional requirements
- Live local time; 12/24-hour format; optional seconds.
- Optional date and weekday.
- Adjustable clock size and letter spacing.
- Font choices using system-safe font stacks in web; native system fonts in macOS.
- Text/background colors and solid/gradient backgrounds.
- Center/left/right alignment.
- Optional subtle drift animation, disabled when reduced motion is requested.
- Full-screen toggle and visible exit affordance before entering full screen.
- Presets: Midnight, Paper, Aurora; user settings saved locally.
- Reset to defaults.
- Responsive browser layout and keyboard accessibility.
- No network requests required for core clock behavior.

## macOS application requirements
- Native SwiftUI app shell with full-screen support and a settings sheet.
- Store preferences locally using UserDefaults.
- Use TimelineView for clock refresh; no busy polling.
- Respect macOS reduced-motion preference.
- Future release milestone: package as a true macOS Screen Saver (.saver) module if supported by the target macOS/Xcode toolchain. The initial native app is a dedicated full-screen clock app, not yet a system-installed Screen Saver module.

## Quality / acceptance criteria
- Clock updates correctly across minute/hour/day boundaries.
- 12/24-hour and seconds toggles work.
- All appearance settings update immediately and persist after reload/relaunch.
- Full-screen can be entered and exited using UI and Escape.
- Layout remains legible on common desktop sizes.
- Reduced-motion setting suppresses decorative movement.
- Existing DAYLINE workspace remains untouched.

## Delivery plan
- Phase 1: Browser screen and requirements (preview branch).
- Phase 2: Native macOS app source and Xcode packaging.
- Phase 3: Test on real macOS hardware, accessibility review, signing/notarization, release.


## Product-site and workspace evolution
- A dedicated product landing page lives at `site/index.html`.
- The existing workspace is extended in place; existing task, timeline, focus, progress, music, memo, and backup features remain.
- Time Tools include a countdown timer, stopwatch, world clock, and browser-based daily alarms.
- Screen includes digital/analog/hybrid layouts, timezone selection, typography and appearance controls.
- Browser alarms are best-effort only while the page is active; they are not guaranteed during sleep, browser termination, or OS notification restrictions.
- The macOS source is not a signed installer, and the browser Screen is not a native `.saver` module.

## Emergency-information roadmap
- Live emergency alert ingestion is not implemented.
- JMA EEW and J-ALERT must be treated as distinct systems and sources.
- A future integration requires a validated, permitted distribution route, reliable freshness and delivery guarantees, regional filtering, correction/cancellation handling, explicit stale/disconnected states, and extensive testing.
- DAYLINE emergency information is supplemental and must never be represented as a replacement for carrier emergency alerts, municipal broadcasts, or official instructions.
