# Testing

| What | Command |
|---|---|
| Analysis | `dart analyze lib test tool` |
| Rules, database and screens | `flutter test` |
| Draw the screens to `build/previews`, no phone needed | `flutter test tool/preview_test.dart` |
| Android key storage and reminders, on a device | `cd android` then `./gradlew app:connectedDebugAndroidTest -PcheckApp=true` |
| Rules of the cloud database, needs Java and the Firebase tools | `cd firebase` then `firebase emulators:exec --only firestore --project demo-spendlight "cd .. && flutter test tool/cloud_rules_test.dart"` |
| Release build on a device | See below |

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

For a build to give to people, use `android-arm64` and add
`--split-debug-info=build/symbols`. That leaves debugging data out of the app.
Keep the symbols of every release: they are needed to read a crash report.

Use `android-arm64` for a phone. `checkApp` installs a separate app, because
these checks erase keys. They must never run against the app you really use.
