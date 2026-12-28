# Testing

| What | Command |
|---|---|
| Analysis | `dart analyze lib test tool` |
| Rules, database and screens | `flutter test` |
| Draw every page to `build/previews`, no phone needed | `flutter test tool/preview_test.dart` |
| Draw the shared parts to `build/gallery` | `flutter test tool/gallery_test.dart` |
| Renew the pictures in the README | `flutter test --dart-define=README=true tool/preview_test.dart` |
| Android key storage and reminders, on a device | `cd android` then `./gradlew app:connectedDebugAndroidTest -PcheckApp=true` |
| Rules of the cloud database, needs Java and the Firebase tools | `cd firebase` then `firebase emulators:exec --only firestore --project demo-spendlight "cd .. && flutter test tool/cloud_rules_test.dart"` |
| Release build on a device | See below |

## Pictures of the pages

`tool/preview_test.dart` walks through the app with a made-up household and draws
each page and state in dark and light. Month, Add expense, Plan and Settings are
also drawn with text at 200 percent, on a phone 320 wide, and with both. There is
a folder for each part of the app, such as `build/previews/month`. A single part
takes a few seconds:

```
flutter test tool/preview_test.dart --plain-name "plan in dark"
```

A page that breaks or runs out of room fails here. Whether it looks right only a
person can say, so look at the pictures after changing a page. A new page or state
gets its own picture: add it to the `scene` of its part. The phone and what it can
do are in `tool/preview/stage.dart`, and the household in `household.dart` beside
it. The clock, battery and keyboard are drawn by the tool.

## Release build check

Proves on a device that the database is encrypted, a wrong key is refused, and
how long the password functions take.

```
flutter build apk --release --target-platform android-x64 -t tool/device_check.dart -P checkApp=true
adb install -r build/app/outputs/flutter-apk/app-release.apk
adb logcat -c
adb shell am start -n io.github.mvrk33.spendlight.check/io.github.mvrk33.spendlight.MainActivity
adb logcat -s flutter
```

How to build something to give to people is in [release.md](release.md).

Use `android-arm64` for a phone. `checkApp` installs a separate app, because
these checks erase keys. They must never run against the app you really use.
