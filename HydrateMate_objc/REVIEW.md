# HydrateMate — Review & Next Steps

## What was refined
- One-tap log + undo, daily goal/glass size settings, progress meter.
- Local reminders every 2 hours (8am–8pm).
- Local persistence (NSUserDefaults), daily auto-reset.
- Added weekly history view, quick-add controls, reset-day action, and share-summary.

## Systematic review (remaining / recommended)

### Product & UX
- [ ] HealthKit integration (optional) for water intake.
- [ ] Custom reminder schedule and smart reminders.
- [ ] Widgets (Today / Lock Screen) for quick logging.
- [ ] Apple Watch companion.
- [ ] Streaks and gentle motivational insights.
- [ ] Accessibility (VoiceOver labels, Dynamic Type).

### Data & reliability
- [ ] Persist 30/90-day history with migration.
- [ ] Handle timezone changes / DST robustly.
- [ ] iCloud backup/sync (opt-in).

### Notifications
- [ ] Actionable notifications (Log glass / Snooze).
- [ ] Respect Focus modes / quiet hours.
- [ ] Permission-denied settings deep link.

### Quality
- [ ] XCTest unit tests for goal/progress/history logic.
- [ ] XCUITest smoke for log/undo/reset.
- [ ] Memory/leak checks.

### Store readiness
- [ ] Real app icon set and branding.
- [ ] Privacy policy (local-only; HealthKit if added).
- [ ] App Store screenshots, description, keywords.
- [ ] Signing, archive, TestFlight, App Store Connect submission.

### Engineering
- [ ] Refactor into model/view-model for testability.
- [ ] Consider Swift/SwiftUI migration for long-term maintainability.
- [ ] CI (xcodebuild test) on macOS runner.
