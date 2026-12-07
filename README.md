# Daily Life Solutions (Mobile)

Four practical mobile projects (each also split into its own repo), plus an updated software-developer CV.

## Repos (split)
| Project | Stack | Repo |
|---|---|---|
| MedMind | React Native (Expo) | https://github.com/DOUGLASOFNIGERIA/medmind-app |
| FridgeFriend | Flutter | https://github.com/DOUGLASOFNIGERIA/fridgefriend-flutter |
| QuickBudget | Java (Android native) | https://github.com/DOUGLASOFNIGERIA/quickbudget-android |
| HydrateMate | Objective-C (iOS native) | https://github.com/DOUGLASOFNIGERIA/hydratemate-ios |

## Projects
- **MedMind** – medication reminders, one-tap dose logging, refill alerts, adherence history, export summary. (Expo Go testable)
- **FridgeFriend** – grocery expiry tracker with expiring-soon dashboard, search/filter, used-history undo/restore.
- **QuickBudget** – daily expense logging with monthly budget progress/warnings, local storage.
- **HydrateMate** – water intake tracker with goal/glass settings, 2-hour reminders, 7-day history, share summary.

## CV
Updated software-developer CV (from existing details): `cv/` (DOCX/MD/HTML).

## Run / test
- MedMind: `cd MedMind && npm install && npx expo start` (scan QR with Expo Go)
- FridgeFriend: `cd FridgeFriend_flutter && flutter pub get && flutter run`
- QuickBudget: open `QuickBudget_java` in Android Studio and Run
- HydrateMate: open `HydrateMate_objc/HydrateMate.xcodeproj` in Xcode and Run

## Notes
- Store builds require platform SDKs + signing (see `docs/RELEASE.md`). This environment couldn't produce signed Play Store/App Store binaries.
- See each project's `REVIEW.md` for a systematic review and next-step roadmap.
