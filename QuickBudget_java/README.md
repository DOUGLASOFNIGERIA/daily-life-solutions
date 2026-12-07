# QuickBudget (Java / Android)

QuickBudget is a lightweight Android app for tracking daily spending against a monthly budget.

## Problem
Small daily expenses add up unnoticed, making it hard to stay within a monthly budget.

## Solution
- Log an expense in seconds (amount, category, note)
- Monthly total with budget progress bar
- Overspend / near-limit warnings
- Local persistence (SharedPreferences + JSON) — no account needed
- Long-press an entry to delete

## Tech
- Native Android, **Java**
- Material components, AndroidX
- Gradle build (`com.android.application`)

## Run / Build
Open `QuickBudget_java/` in **Android Studio** (Giraffe+), let Gradle sync, then Run on a device/emulator.

CLI (with Android SDK installed):
```bash
./gradlew assembleDebug
./gradlew bundleRelease   # Play Store AAB (requires signing config)
```

## Store readiness
- `applicationId`: `com.afeez.quickbudget`
- `versionCode`/`versionName` set
- For Play Store: configure signing in `app/build.gradle` and upload the `.aab`.

## Review
See [REVIEW.md](REVIEW.md) for the systematic review and next-step roadmap.

## Refined in this version
- Monthly budget progress with warning/over-budget states
- Category + note capture, recent list, long-press delete
- Local-only persistence (no account)
- Simple Material-styled UI
