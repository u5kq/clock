# DAYLINE Evolution Roadmap

## Product direction
Evolve the existing DAYLINE workspace rather than replacing it. Preserve its current tasks, timeline, focus sessions, progress, music, voice memos, meeting notes, local backup/restore, and theme system.

## Current branch additions
- Time Tools: countdown timer, stopwatch, world clock, daily browser alarms.
- Screen: time-zone selection, optional zone label, adjustable font weight in addition to existing visual controls.
- Product site: product overview, transparent feature status, Web/Screen links, macOS development status.

## Planned modules
- More timers, lap timing, multiple alarms, calendar views and widgets.
- More Screen layouts, analog clock, multi-zone display, weather module with explicit location controls, saved themes.
- macOS native app, true macOS Screen Saver module, installer and signed release.
- Disaster information: research and validate authoritative sources, permitted delivery routes, freshness/latency, regional filtering, duplicate/correction handling, offline/error state, accessibility, and test mode before any live notification implementation.

## Disaster alert safety requirements
- Do not claim to receive J-ALERT directly unless an authorized, validated distribution route exists.
- Distinguish JMA earthquake early warning from J-ALERT as a national alert dissemination system; do not conflate the systems.
- Show source, issue/update time, target region, and connection status for every future alert.
- Provide an explicit stale/disconnected state; never imply "no alert" when data is unavailable.
- Do not use an unverified community API or a beta endpoint as a safety-critical sole source.
- DAYLINE is supplemental only and must not replace mobile emergency alerts, municipal disaster radio, or official public instructions.
- The initial implementation is an informational roadmap panel only; no live alert ingestion or notification is active.

## Release gates
1. Browser regression testing on Safari and Chrome, desktop and mobile.
2. Test persistence, notification permission behavior, sleep/resume, time zones and DST boundaries.
3. Xcode build and macOS device testing.
4. Accessibility, privacy, security, and performance review.
5. Signed/notarized macOS distribution and final website download links.
