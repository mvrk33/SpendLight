# Google backup

Optional. It is a backup, not live sync: two phones are never merged.

## How it protects data

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="images/diagrams/backup-dark.svg">
  <img src="images/diagrams/backup-light.svg" alt="Your data is packed and encrypted on the phone with a random key. Your backup password locks that key. Only the encrypted copies and the locked key go to Google. The password never leaves the phone." width="760">
</picture>

- Everything is encrypted on the phone with a random key (XChaCha20-Poly1305)
  before it is sent. The name, amount and note of every entry are inside.
- That key is stored next to the backups, locked with the user's backup password
  through Argon2id (64 MiB, 3 passes). The password never leaves the phone.
- What is in a backup, and when it was made, cannot be changed or mixed with
  another one unnoticed.
- The rules in `firebase/firestore.rules` let people reach only their own backup.

**Whoever runs the Firebase project can see** a user's Google name, picture and
email address, when they sign in and back up, and roughly how large a backup is. They hold the encrypted data
and could try passwords for as long as they like, which is why short ones and
plain numbers are refused.

**What it does not protect against:** a weak password that is guessed, a phone
that is unlocked or taken over, or somebody who deletes the backup after getting
into the Google account. They cannot read it. Whoever runs the project can also
withhold newer backups or bring back an older one, which then shows its true
date.

**A new backup password locks the same key.** Somebody who knew the old one and
kept a copy of the locked key can still open the backups. In that case, delete
the cloud backup and start a new one, which makes a new key.

**A forgotten backup password cannot be recovered.** A phone on which the backup
is still turned on can set a new one.

## How it avoids losing data

- Four backups are kept: the two latest and two older ones.
- A backup is written in one step, completely or not at all, and never over the
  latest one.
- It stops and asks when most records are gone, when the latest backup is from
  another phone, or when the backup was deleted.
- What is on the phone is kept for 30 days when a backup is restored over it.

## Set up your own

1. Create a Firebase project. The free Spark plan is enough.
2. Add an Android app with the package `io.github.mvrk33.spendlight` and the
   SHA-1 of every key you sign with, also those of Google Play. The test copy,
   `io.github.mvrk33.spendlight.check`, is best kept in a project of its own.
3. Under Authentication, turn on Google. Under Firestore, create a database.
4. Publish the rules: `cd firebase`, then
   `firebase deploy --only firestore --project YOUR_PROJECT`.
5. Download `google-services.json` and run
   `python tool/cloud_config.py path/to/google-services.json`. For iOS, add the
   app there as well and give `GoogleService-Info.plist` as the second file.
6. Build with `--dart-define-from-file=config/backup.json`.

Anybody with a Google account can sign in to your project and use up its free
quota. Watch the usage in the console. The app does not send App Check tokens, so
do not enforce that.

None of these values is secret, but they point at your project, so git ignores
them.
