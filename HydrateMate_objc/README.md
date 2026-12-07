# HydrateMate (Objective-C / iOS)

HydrateMate is a simple iOS water-intake tracker that nudges you to drink regularly.

## Problem
People often forget to drink water during busy work/study days, which affects energy and focus.

## Solution
- One-tap "Log a glass" with undo
- Daily goal and glass-size settings (200/250/300 ml)
- Progress view showing ml consumed vs goal
- Local daily state persisted with NSUserDefaults
- Local reminders every 2 hours (8:00–20:00) via UNUserNotificationCenter

## Tech
- Native iOS, **Objective-C**
- UIKit, UserNotifications
- Xcode project (`HydrateMate.xcodeproj`)

## Run / Build
1. Open `HydrateMate_objc/HydrateMate.xcodeproj` in Xcode (macOS).
2. Select an iPhone simulator or device.
3. Press Run.

## App Store build
- Set your signing team in Xcode (Signing & Capabilities).
- Product > Archive > Distribute App (App Store Connect).
- Bundle ID: `com.afeez.hydratemate`.

## Notes
This is a source-complete Objective-C app. Building/signing for the Apple App Store requires macOS + Xcode + an Apple Developer account.

## Review
See [REVIEW.md](REVIEW.md) for the systematic review and next-step roadmap.

## Refined in this version
- Daily progress ring/bar with ml totals
- Goal + glass-size settings
- 2-hour local reminders (8am–8pm)
- Undo/reset and 7-day local history
- Shareable daily summary
