# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Repository overview

Coursework for "Sovellusohjelmoinnin jatkokurssi" (TUNI 5G00EV07, Finnish: advanced application programming course). Work is organized by week in top-level directories (`week-1/`, `week-2/`, ...). The repo holds code and screenshots only. Written answers go in a separate learning journal (.docx), which is what gets submitted to Moodle; it links to each week's folder on GitHub.

Each week's directory is self-contained. Weeks 8–10 are the student's own app project, built incrementally (final hand-in 17.12.2026), so from then on new work builds on existing code instead of starting fresh.

| Week | Folder | Tech | Exercise |
|---|---|---|---|
| 1 | `week-1/react`, `week-1/flutter` | React Native (Expo), Flutter | Counter, same behavior and UI text in both |
| 2 | `week-2/android` | Jetpack Compose | Todo Viewer: JSONPlaceholder REST via Retrofit + ViewModel |
| 3 | `week-3/android` | Jetpack Compose | Weather app: two screens, a ViewModel per screen, shared Retrofit service, OpenWeather API, Navigation Compose with a `city` route parameter |
| 4 | `week-4/android` | Jetpack Compose | Device APIs: accelerometer + light sensor (DisposableEffect), web page via implicit intent |
| 5 | `week-5/android` | Jetpack Compose | Week 4 app + location runtime permission (FusedLocationProvider) + Preferences DataStore |
| 6 | `week-6/flutter_explorer` | Flutter | Sääkortti: Material 3, StatefulWidget/StatelessWidget, setState, Celsius/Fahrenheit switch |
| 7 | `week-7/flutter_explorer` | Flutter | Week 6 app + second screen (Navigator.push/pop) + `url_launcher` |
| 8–10 | `project/saakortti` | Flutter | Own app project "Sääkortti": week 7 app + OpenWeather current weather and 5-day forecast (`http`), favourites and last city (`shared_preferences`), current location (`geolocator`), three screens (home, forecast, favourites) |

Each week folder also has `screenshots/` used in the journal.

## Commands

Run commands from inside the app directory. Node, the Flutter SDK (`C:\Users\eetua\flutter`) and Android Studio with the Android SDK are installed on Windows. The emulator AVD is `Medium_Phone`.

Android / Jetpack Compose (`week-N/android/`):
- Open the `android` folder in Android Studio and press Run, or build from the shell with `JAVA_HOME="/c/Program Files/Android/Android Studio/jbr" ./gradlew assembleDebug` and install with `adb install -r app/build/outputs/apk/debug/app-debug.apk`
- Gradle/AGP/Compose versions come from the basic-course project `~/AndroidStudioProjects/vk8app` (AGP 9.4, Kotlin 2.2, compileSdk 37) and live in `gradle/libs.versions.toml`
- Week 3 needs `OPEN_WEATHER_API_KEY=...` in `week-3/android/local.properties`; it is exposed as `BuildConfig.OPEN_WEATHER_API_KEY`. Never put the key in code, git, screenshots or AI prompts. `local.properties` is gitignored.
- In Git Bash, set `MSYS_NO_PATHCONV=1` before `adb shell` commands that take device paths

React Native (`week-N/react/`):
- `npm install`, then `npx expo install --fix` (aligns dependency versions with the Expo SDK)
- `npm start` opens the Expo dev server (scan its QR code with Expo Go to run on a phone); `npm run android` opens it on an emulator or device
- `npx expo start --web` runs it in the browser (`react-native-web` is a dependency, but `package.json` has no `web` script)

Flutter (`week-N/flutter/`, `week-N/flutter_explorer/`, `project/saakortti/`):
- New projects: `flutter create --platforms android,web <name>`. Week 1 has only `web/`; add Android to an existing project with `flutter create --platforms android .`
- `flutter pub get`, then `flutter run -d chrome` for web, or `flutter devices` and `flutter run -d <device>` for an Android phone or emulator
- `dart format .` and `flutter analyze` (with `flutter_lints`) before handing in; the exercises require no analyzer errors
- The project reads the OpenWeather key from gitignored `project/saakortti/env.json` (template `env.example.json`): run with `flutter run --dart-define-from-file=env.json`. Same key rules as week 3.
- Emulator quirk (Android 17 image): Flutter apps can freeze or go black after a system dialog or app switch. Setting window and transition animation scales to 0 made it rarer; force-stopping and relaunching the app or a cold emulator restart clears it.

There are no test suites and no JS linter.

## Conventions

- UI strings are in Finnish; code comments are in English. Exception: week 3 keeps the English UI text of the teacher's starter project.
- Changes the student made on top of the course's template code are marked with an `// Own change: ...` comment (`{/* Own change: ... */}` in JSX).
- Keep architecture as light as the exercises ask: Screen → ViewModel → service. No Repository, Hilt/Koin or Clean Architecture unless an exercise asks for it.
- AI use is allowed and encouraged by the course, but the student must understand, run and test the code and be able to explain it (the optional exam is without AI). Keep changes small and explainable.
- `.gitattributes` uses `* text=auto` (LF normalization). The development machine is Windows, so keep line endings consistent.
