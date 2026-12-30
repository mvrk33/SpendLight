# Testing

| What | Command |
|---|---|
| Analysis | `dart analyze lib test tool` |
| Rules, database and screens | `flutter test` |
| Draw every page to `build/previews`, no phone needed | `flutter test tool/preview_test.dart` |
| Draw the shared parts to `build/gallery` | `flutter test tool/gallery_test.dart` |
| Renew the moving diagrams | `python tool/draw_diagrams.py`, and `--check` to see whether they are up to date |
| Renew the pictures in the README | `flutter test --dart-define=README=true tool/preview_test.dart` |
| Android key storage, reminders, the widget and updates, on a device | `cd android` then `./gradlew app:connectedDebugAndroidTest -PcheckApp=true` |
| The link with Event Counter, the live notification, the widgets and their inbox, as far as they need no device | `cd android` then `./gradlew app:testDebugUnitTest` |
| Rules of the cloud database, needs Java and the Firebase tools | `cd firebase` then `firebase emulators:exec --only firestore --project demo-spendlight "cd .. && flutter test -j 1 tool/cloud_rules_test.dart tool/cloud_pin_rules_test.dart"` |
| Release build on a device | See below |

`gradlew` is not in git. `flutter build apk --debug` makes it, so run that once in
a new copy before the tests on a device.

## Pictures of the pages

`tool/preview_test.dart` walks through the app with a made-up household and draws
each page and state in dark, light and true black, with text at 200 percent, on a
phone 320 wide, and with both. There is
a folder for each part of the app, such as `build/previews/month`. A single part
takes a few seconds:

```
flutter test tool/preview_test.dart --plain-name "plan in dark"
```

The pictures `link-event` and `link-list` in the README show Event Counter, so they are
drawn in its repository. The widget, its small sheet, the notification and `settings` were taken
on an emulator with made-up data, as only a phone draws them.

A page that breaks or runs out of room fails here. Whether it looks right only a
person can say, so look at the pictures after changing a page. A new page or state
gets its own picture: add it to the `scene` of its part. The phone and what it can
do are in `tool/preview/stage.dart`, and the household in `household.dart` beside
it. The clock, battery and keyboard are drawn by the tool.

The scene `together` has everything at once: a loan, bills of every rhythm, money
between friends, and an expense for an event that a goal pays and friends share.
Draw it after adding a row to a page that it shows. The scene `year` also writes
the PDFs of both years to `build/previews/year`, such as `2027-light.pdf`. Open
them after a change to the page of a year.

## The Google backup

`test/data/cloud/fake_google.dart` stands in for Google, and `fake_rules.dart` beside it
says yes and no like `firebase/firestore.rules`, also like those of version 1.7.0
(`knowsPins`). It can lose replies, and its clock can be set. Change both together, and
run the tests with Google's emulator from the table above: `cloud_rules_test.dart` goes
through every step with the code of the app, `cloud_pin_rules_test.dart` attacks. The
scenes `cloud` and `cloud-pin` draw the pages.

Not tried on the real service yet. Before the rules are published, set, open, change,
forget and delete a PIN once in a separate test project, with two phones: one of them
asks for a new PIN, and the other one says so and stops it.

## Languages

`test/l10n` compares every language with English: no text is missing, zero has a
form of its own, and typed names stand where they can. Look at the pages in Hindi
with `--plain-name "hindi"`, and in the others with `"language-"`. `tool/cut_indian.py` renews the fonts, and
needs fonttools and uharfbuzz.

## The home screen

No test can put a widget on a real home screen, so look at these by hand:

- All three sizes and resizing, large text of the phone, and the first picture
  after adding it. Amounts on, off, and *Hide amounts* in the app.
- The widget two places high: what you buy often, one tap, "added" with Undo, and back
  after some seconds. Two quick taps on the same one add one. Then open the app: each is
  there once, and none that was undone.
- The small sheet: keyboard at once, "petrol 500", a tap beside it, back, turning the
  phone, and the app open behind it. Without a lock, with one, and with *Add without the
  PIN*. Turn a lock on and tap a widget that was drawn before.
- The app after the sheet, in a process that Android has ended meanwhile. Open the app,
  go home, `adb shell am kill io.github.mvrk33.spendlight`, add something with the plus,
  and open the app: the month is there and not a blank page. Then the other way round:
  the sheet first, home, `am kill`, and the app alone.
- A widget from an older version after the update, in all of its sizes.
- Each of the eleven smaller widgets, small, large and one place high, by day and by night,
  and with large text of the phone. `CardViewsTest.kt` puts all of them together on a device.
- "Paid" and "Got it": the question, "No", "Yes", Undo, and a double tap, which must not
  answer it. Leave a question on the home screen for a minute and tap "Yes": it asks again.
  Then open the app: the bill is paid once.
- A widget for a festival or trip: added in the app and from the home screen, held to
  choose another one, and two of them with different ones.
- Each way to add an expense: the plus, the app icon and the quick settings. Try
  each with the app closed, in the background, locked, and with a file picker open.
- After the plus, and after a tap on a reminder: open a file picker in the app, press
  Home, and tap the icon. The picker comes back, and no second copy of the app. Try
  an old and a new Android version.
- With Hindi chosen in the app: the widget, the menu of the icon, the tile, and
  what TalkBack says on the plus. On a phone in Hindi without that choice, all of
  them stay English.

## Kept in view

No test can see a real status bar, so try these on Android 16 or later, and on an older
version as well:

- A trip with a budget and one without, and shopping: the text, the bar, the capsule,
  *Add expense* with Spendlight open, closed and locked, and a tap on the notification.
- *Show the last expenses* with a budget: on Android 16 they take the place of the bar.
- An expense from the widget while shopping, without opening Spendlight: all of "Without
  the new ones" can be read, folded and opened, and there is no bar.
- Folded on Android 12 to 15 with the text of the phone at its usual size and one step
  larger: the sum, what is left and the bar.
- The lock screen with the switch off and on, on a phone that shows all notifications
  there. *Hide amounts*.
- It ends and stays away after *End*, after a swipe, and at midnight with the app closed
  (set the clock). It is still there after a restart and after an update of the app.
- Live updates switched off for Spendlight in the settings of the phone, and all of its
  notifications blocked.

## Together with Event Counter

Needs both apps on one device, from the same computer or both as released:

- Each way to ask, with Spendlight closed, in the background, locked, side by side
  with Event Counter, and with an expense half typed.
- Sharing off, on, and with amounts. *Hide amounts*. Then *Delete everything*.
- The copy for checks (`checkApp`) is not asked, because it has another name.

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

## An update on an emulator

Shows that a real update installs over the app and keeps its data. It uses the
separate copy for checks, which is always signed with the debug key and looks for
updates only where `UPDATES_FROM` says. Build the newer one first, because both
get the same file name:

```
flutter build apk --release --split-per-abi -P checkApp=true --build-name=9.0.0 --build-number=999
cp build/app/outputs/flutter-apk/app-x86_64-release.apk build/newer.apk
flutter build apk --release --split-per-abi -P checkApp=true --dart-define=UPDATES_FROM=http://10.0.2.2:8000/releases
adb install -r build/app/outputs/flutter-apk/app-x86_64-release.apk
python tool/update_feed.py 9.0.0 build/newer.apk
```

Then open More, Updates, *Check now*. Try all of these:

- Say no in Android's question, and yes the next time. The data is still there.
- Do not allow the app to install, then allow it.
- Leave the app during the download and during the question.
- Lock the app during the download.
- Offer a file that is signed with another key, and one that is not newer. Both
  are refused before Android asks.

The newer copy has no feed, so it shows no page for updates. Android 7, 8 and 9
use older calls for the key and the version, so try one of them as well.

How to build something to give to people is in [release.md](release.md).

Use `android-arm64` for a phone. `checkApp` installs a separate app, because
these checks erase keys. They must never run against the app you really use.
