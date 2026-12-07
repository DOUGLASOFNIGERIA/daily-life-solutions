# Daily Life Solutions (Mobile)

Four small, practical mobile projects designed around common daily-life problems, plus an updated software-developer CV based on existing details.

## Projects

| Project | Platform | Problem it solves | Test/Run |
|---|---|---|---|
| **MedMind** | React Native (Expo) | Missed medications and refill confusion | `cd MedMind && npm install && npx expo start` (scan with Expo Go) |
| **FridgeFriend** | Flutter | Food waste from forgotten/expiring groceries | `cd FridgeFriend_flutter && flutter pub get && flutter run` |
| **QuickBudget** | Java (Android native) | Losing track of daily spending and bill due dates | Open `QuickBudget_java` in Android Studio, sync Gradle, Run |
| **HydrateMate** | Objective-C (iOS native) | Forgetting to drink water through the day | Open `HydrateMate_objc/HydrateMate.xcodeproj` in Xcode, Run |

## Why these ideas
- **Medication adherence** is a real daily challenge; reminders and a simple log reduce missed doses. (WHO highlights medication-without-harm/adherence as a global patient-safety issue.)
- **Food waste** often happens at home because items expire unnoticed; a pantry/expiry tracker makes "use soon" visible. (UNEP Food Waste Index 2021 estimates households account for a large share of food waste.)
- **Daily spending** leaks are easier to control with quick logging and category limits.
- **Hydration** is an easy-to-miss habit; lightweight reminders and one-tap logging help.

## CV
Updated software-developer CV (using existing details) is in [`cv/`](cv/):
- `Afeez_Moshood_CV_Software_Developer_2026.md` (source)
- `Afeez_Moshood_CV_Software_Developer_2026.html` (print-to-PDF ready)

## Store / Build notes
See [`docs/RELEASE.md`](docs/RELEASE.md) for Google Play / App Store / Expo EAS build steps. This environment cannot produce signed store binaries (no Android SDK/Flutter/Xcode/Apple signing configured), but the projects are structured for those builds.

## Repo layout
```
MedMind/                 # Expo React Native app (runnable with Expo Go)
FridgeFriend_flutter/    # Flutter app source
QuickBudget_java/        # Android native (Java) Gradle project
HydrateMate_objc/        # iOS native (Objective-C) Xcode project
cv/                      # Updated CV
docs/RELEASE.md          # Store build & submission checklist
```

## License
MIT (see LICENSE).
