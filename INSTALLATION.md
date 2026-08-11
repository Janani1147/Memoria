# Installation guide

## Prerequisites

- **Flutter SDK** ≥ 3.27 (stable channel), which bundles a matching Dart SDK ≥ 3.6.
- **Android SDK** with platform 34 and build-tools installed (via Android
  Studio's SDK Manager, or `sdkmanager` directly).
- **JDK 17** (Android Gradle Plugin 8.5 requires it — Android Studio ships
  its own, or install Temurin 17 and point `JAVA_HOME` at it).
- A device or emulator running **Android 8.0 (API 26)** or newer.

Verify your setup:

```bash
flutter doctor -v
```

## One-time setup steps (do these before the first build)

### 1. Gradle wrapper jar

`android/gradlew` / `gradlew.bat` and `android/gradle/wrapper/gradle-wrapper.properties`
are included, but `gradle-wrapper.jar` is a small compiled binary that ships
with every Gradle project and isn't something to hand-author as source.
Generate it once:

```bash
cd android
gradle wrapper --gradle-version 8.10.2
cd ..
```

(If you don't have a standalone Gradle install, opening the `android/`
folder once in Android Studio will fetch it automatically instead.)

### 2. The semantic search model

Semantic search needs a MediaPipe `.tflite` text-embedder model that can't
be checked into the repo (binary, Google-distributed). Follow
**[`assets/models/README.md`](assets/models/README.md)** — download one of
the two listed models and save it as `assets/models/text_embedder.tflite`.
The app builds and runs without this file; search simply shows a
"semantic search model not installed" error until it's added.

### 3. `local.properties`

Not checked in (machine-specific). Flutter/Android Studio generates it
automatically on first build with your local `sdk.dir`. If you ever need to
create it by hand:

```properties
sdk.dir=/path/to/Android/sdk
flutter.sdk=/path/to/flutter
```

## Build

```bash
flutter pub get
flutter build apk
```

This produces `build/app/outputs/flutter-apk/app-release.apk`. The `release`
build type in `android/app/build.gradle` is currently pointed at
`signingConfigs.debug` so `flutter build apk` succeeds with zero manual
setup — before distributing outside your own devices, add a real
`signingConfigs { release { ... } }` block (keystore path, alias,
passwords) and point the `release` build type at it instead. See the
official Flutter docs, "Build and release an Android app", for the
standard keystore-generation steps.

## Run on a device/emulator

```bash
flutter devices
flutter run
```

## Runtime permissions

On first "Import files" / "Import a folder", Memoria requests:

- **All-files access** (`MANAGE_EXTERNAL_STORAGE`, Android 11+) or the
  legacy **Photos** permission on older Android — needed to read arbitrary
  files the user picks and to let background indexing rescan folders.
- No location, contacts, camera, or microphone permissions are requested;
  none are needed.

If denied, Memoria shows a dialog with a direct link to the app's system
Settings page rather than silently failing.

## Tests

```bash
flutter test
```

## Release signing

For a real release build, generate a keystore and reference it from
`android/app/build.gradle`'s `signingConfigs.release` block (standard
Flutter/Android release-signing flow — see the official Flutter docs
"Build and release an Android app"). This project intentionally ships
without a production keystore.
