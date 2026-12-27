# Making a release

## The key

Every release has to be signed with the same key. Whoever has it can publish an
update of Spendlight, and without it nobody can. Keep the file and its password
in two safe places, and never in this folder's git history.

`android/key.properties`, which git ignores, says where it is:

```
storeFile=C:/path/to/spendlight-release.jks
storePassword=...
keyAlias=spendlight
keyPassword=...
```

Without that file a build is signed with the debug key. That is fine for trying
things out and must never be given to anybody.

Android refuses an update that is signed with another key. A phone with a
debug build has to remove it first, which **erases its data**: save a backup file
before.

## Before

1. Raise the version in `pubspec.yaml` and `lib/domain/about.dart`. The number
   after the `+` has to go up every time.
2. Bring what the app is built with up to date, all at once, and look at the
   security alerts of the repository.
3. All checks on GitHub are green, and the tests in [testing.md](testing.md) that
   need a device have passed.
4. If `firebase/firestore.rules` changed, publish it.
5. On a phone with the last release: update, open, and compare a month. Then back
   up, remove the app, install it, and restore.

## Build

For Google Play:

```
flutter build appbundle --release --split-debug-info=build/symbols --dart-define-from-file=config/backup.json
```

For GitHub, one file for each kind of phone:

```
flutter build apk --release --split-per-abi --split-debug-info=build/symbols --dart-define-from-file=config/backup.json
python tool/check_apk.py --release build/app/outputs/flutter-apk/app-arm64-v8a-release.apk
```

Keep `build/symbols` of every release. It is needed to read a crash report.

## Google sign-in

Google only lets an app sign in that it knows by its name and the fingerprint of
its key. Add the SHA-1 of **every** key that signs a published copy to the
Firebase project. Google Play signs with keys of its own: copy all fingerprints
from *Play app signing*. A missing one shows as "Signing in was not finished".

## Google Play, first time

- [ ] An organisation account is needed for banks, loans and investments. Ask Play
      support in writing whether a budget planner may use a personal one.
- [ ] A phone with Android 10 or later to verify the account.
- [ ] Icon (`docs/images/icon-512.png`), feature graphic, screenshots, texts and a
      contact address. Leave out words such as advice, invest and loan.
- [ ] Privacy policy: the address of `PRIVACY.md`. Deletion: the address of
      `docs/delete-account.md`.
- [ ] Data safety: name, email address and user ID, optional, for app functions
      and account management. Not shared, encrypted on the way, can be deleted.
- [ ] Financial features: none.
- [ ] For the reviewers: a Google account made for them, with a backup and its
      password.
- [ ] A closed test with at least 12 people for 14 days in a row, then apply for
      production.
- [ ] A separate Firebase project for the public app, with *In production* as its
      audience, and its brand checked. That needs a website on a domain of your
      own.

## When somebody asks for deletion

The request has to come from the Google address itself. If in doubt, answer to
that address and wait for a reply.

1. Firebase console, *Authentication*: find the address and copy its user ID.
2. *Firestore Database*, `users`: delete the document with that ID **and
   everything under it**. Deleting only the document leaves the backups.
3. *Authentication*: delete the user.
4. Answer that it is done, within 30 days.

## Later

- April 2027: Google Play wants apps with a sign-in to bring it back by itself on
  a new phone. Spendlight cannot do that yet.
- During 2027: apps from outside Google Play need a developer who has registered,
  also in India.
- iPhone: answer Apple's question about encryption. The app brings its own.
