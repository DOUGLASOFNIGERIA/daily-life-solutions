# Release & Store Checklist

This document explains how to test and build each project.

## Environment status (this machine)
- Node/npm: available (used to scaffold MedMind)
- Expo project dependencies: installed for `MedMind/`
- Flutter SDK: **not installed**
- Android SDK / adb / Gradle: **not installed** (only JRE present)
- Xcode / CocoaPods: **not installed** (Windows machine)
- GitHub CLI (`gh`): **not installed** / no GitHub auth token found in environment

Because of the above, signed Google Play / Apple App Store binaries could not be produced on this machine. The source projects are prepared for those builds on properly configured machines/accounts.

## 1) MedMind (React Native / Expo) — testable now
```bash
cd MedMind
npm install
npx expo start
```
- Scan the QR code with **Expo Go** on Android/iOS.
- Press `w` for web preview, `a` for Android emulator (if available).

### EAS production builds (requires Expo account)
```bash
npm install -g eas-cli
eas login
eas build:configure
eas build -p android --profile production   # produces AAB for Play Store
eas build -p ios --profile production       # produces IPA for App Store (Apple dev account required)
eas submit -p android
eas submit -p ios
```

## 2) FridgeFriend (Flutter)
Requires Flutter SDK.
```bash
cd FridgeFriend_flutter
flutter create .          # generate platform folders if missing on your machine
# keep the provided pubspec.yaml and lib/main.dart
flutter pub get
flutter run
flutter test
flutter build appbundle --release   # Play Store
flutter build ipa --release         # App Store (macOS + Xcode + Apple account)
```

## 3) QuickBudget (Java / Android native)
Requires Android Studio + Android SDK.
1. Open `QuickBudget_java/` in Android Studio.
2. Let Gradle sync (uses AGP 8.5.2 / Gradle 8.7).
3. Run on emulator/device.
4. Build signed bundle: **Build > Generate Signed Bundle / APK > Android App Bundle**.
5. Upload `.aab` to Google Play Console (requires Play developer account, app listing, privacy policy, content rating, etc.).

CLI:
```bash
cd QuickBudget_java
./gradlew assembleDebug
./gradlew bundleRelease
```

## 4) HydrateMate (Objective-C / iOS native)
Requires macOS + Xcode + Apple Developer account.
1. Open `HydrateMate_objc/HydrateMate.xcodeproj` in Xcode.
2. Set Signing Team.
3. Run on simulator/device.
4. Archive & distribute: **Product > Archive > Distribute App** to App Store Connect.

## Push to GitHub (manual, since no auth on this machine)
```bash
cd daily-life-solutions
git add .
git commit -m "Add 4 daily-life mobile solutions and updated CV"
# create a repo on GitHub named daily-life-solutions, then:
git remote add origin https://github.com/DOUGLASOFNIGERIA/daily-life-solutions.git
git branch -M main
git push -u origin main
```

## Store submission notes (both stores)
- Provide privacy policy URL (all apps store data locally; no account required).
- Complete content rating / data safety forms.
- Add screenshots, icon, feature graphic, description.
- Test on real devices before submission.
- MedMind uses local notifications: declare notification permission usage.
