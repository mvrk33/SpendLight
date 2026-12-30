# Security

## Report a problem

Please report it **privately**, through
[a private report on GitHub](https://github.com/mvrk33/spendlight/security/advisories/new),
not as a public issue. Without a GitHub account, write to
[mvrk33@gmail.com](mailto:mvrk33@gmail.com). Say what you did, what happened, and which version and
phone you used. Never send real financial data or your passwords.

You should get an answer within a week. Only the latest version gets fixes.

## What is protected, and how

- **Database:** always encrypted (SQLite3 Multiple Ciphers), with a random key
  that Android Keystore or iOS Keychain protects. The app refuses to open a
  database when encryption is not active.
- **App lock:** optional. The PIN is stored as an Argon2id hash, and wrong tries
  have growing waits. Locking closes the database. It controls who gets in and is
  separate from the encryption.
- **App switcher:** amounts are hidden there.
- **Adding from outside the app:** the widget, the app icon, the quick settings and the
  live notification go through a part of the app that no other app can start, and the PIN still comes
  first. Links to pages hold only IDs, never names or amounts.
- **Adding on the home screen:** with an app lock it needs the PIN, unless the user allows
  it without, which takes the PIN once and ends when the lock is turned off. New
  expenses wait encrypted (AES-GCM, with a key in Android Keystore that is only for them).
  The sheet for them cannot open the database, and no other app can start it.
- **Event Counter:** another app can only reach one small part of Spendlight. Each
  call checks that it comes from the package of Event Counter, signed with its key or
  with the same key as this copy. It can leave a wish for a form, which waits for the
  PIN, and read what the user chose to share. It cannot read the database.
- **Backup files and Google backup:** encrypted on the phone with
  XChaCha20-Poly1305. See [docs/cloud.md](docs/cloud.md) for what whoever runs
  the cloud can see.
- **Updates:** off until the user agrees. They come only from this project's
  releases on GitHub, over HTTPS, and every address on the way is checked. A file
  counts only with the size and SHA-256 checksum in the list of versions there. Before
  Android gets it, the app checks that it is Spendlight, newer, and signed with
  the same key as the copy that is installed, and hashes once more exactly what it
  hands over. Android then asks the user, and refuses another key by itself.
- **Phone backups:** left out of Android's own backup and device transfer, and of
  iCloud and computer backups of an iPhone.

## What is not protected

- A phone that is rooted, jailbroken or infected.
- Someone who knows your PIN, or the passcode of the phone. The passcode can
  reset a forgotten PIN.
- CSV files and the PDF of a year, which are not encrypted. The app warns before
  it makes one, and makes no PDF while amounts are hidden.
- Amounts and usual expenses on the home screen widget, if you turn them on. They are kept in a small
  file outside the encrypted database, which only Spendlight can read, and anybody
  who sees the home screen sees them.
- What you choose to keep in view: the name of an event and what is spent on it. It is
  kept the same way while the notification is there, and whoever sees the screen can
  read it. The lock screen shows it only if you allow that.
- If you allow adding without the PIN: whoever has the unlocked phone can add expenses
  on the home screen. They cannot read or change any.
- Dates that you share with Event Counter, and amounts if you share those too. They
  are kept the same way, and Event Counter can show them without the PIN of
  Spendlight.
- Reminders with names or amounts, if you choose those. They are kept the same way.
- Text that you copy, such as a message about what somebody owes you.
- A weak or forgotten backup password. Nobody can recover one.
- A backup that opens with a PIN, from whoever runs the Firebase project. Somebody with
  your Google account has 30 guesses, or gets in after 3 days if no phone of yours stops
  that. See [docs/cloud.md](docs/cloud.md#with-a-pin).
- Whoever has the release key and this project's account on GitHub could publish
  a harmful update. With the account alone, installed apps would refuse it.
- A changed version of the app from somewhere else. Only install it from places
  this project links to.

Nobody outside the project has audited Spendlight yet.
