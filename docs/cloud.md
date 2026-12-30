# Google backup

Optional. It is a backup, not live sync: two phones are never merged.

## How it protects data

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="images/diagrams/backup-dark.svg">
  <img src="images/diagrams/backup-light.svg" alt="With a password: your data is packed and encrypted on the phone with a random key. Your backup password locks that key. Only the encrypted copies and the locked key go to Google. The password never leaves the phone." width="760">
</picture>

- Everything is encrypted on the phone with a random key (XChaCha20-Poly1305)
  before it is sent. The name, amount and note of every entry are inside.
- That key is stored next to the backups. The user chooses what opens it. A password
  locks it through Argon2id (64 MiB, 3 passes) and never leaves the phone. A PIN is
  weaker, see [With a PIN](#with-a-pin).
- What is in a backup, and when it was made, cannot be changed or mixed with
  another one unnoticed.
- The rules in `firebase/firestore.rules` let people reach only their own backup.

**Whoever runs the Firebase project can see** a user's Google name, picture and
email address, when they sign in and back up, and roughly how large a backup is. With a password they hold the encrypted data
and could try passwords for as long as they like, which is why short ones and
plain numbers are refused.

**What a password does not protect against:** a weak password that is guessed, a phone
that is unlocked or taken over, or somebody who deletes the backup after getting
into the Google account. They cannot read it. Whoever runs the project can also
withhold newer backups or bring back an older one, which then shows its true
date.

**A new backup password locks the same key.** Somebody who knew the old one and
kept a copy of the locked key can still open the backups. In that case, delete
the cloud backup and start a new one, which makes a new key.

**A forgotten backup password cannot be recovered.** A phone on which the backup
is still turned on can set a new one.

## With a PIN

The rules are `firebase/firestore.rules`, and the app's side is
`lib/data/backup/cloud/cloud_pin.dart`.

Instead of the password, the backup can open with a PIN of 4 or 6 digits. It is
easier to remember and can be replaced when it is forgotten. It protects less:

| | Password | PIN |
|---|---|---|
| Who runs the Firebase project | Cannot open it without the password | **Could open it** |
| Somebody with only the Google account | Can try passwords for as long as they like | Has 30 guesses, or 3 days if nobody stops them |
| Forgotten, with a phone that has the backup on | Set a new one there | Set a new one there |
| Forgotten, without such a phone | Lost | A new one after 3 days |

A PIN can be guessed in minutes by whoever has something to try it on. So nobody
gets that: the rules of the database hold the key of the backups and hand it out
only for the right PIN. That is also why it is no protection against those who
can go around the rules: whoever runs the project, and Google.

**With the Google account alone** somebody can still

- delete the backup, as with a password,
- use up the guesses, so that the PIN opens nothing until it is replaced,
- ask for a new PIN. After 3 days that opens the backup, unless a phone with the
  backup turned on has stopped it. Without such a phone nobody is there to do it,
  and then the backup is only as safe as the Google account. A phone with version
  1.7.0 neither sees nor stops it,
- put a lock of their own in place of a password, or delete the lock and make
  another. They get no key by that, but the backups cannot be opened on a new phone
  until a phone with the backup turned on has repaired it.

They can also try to be let in together with the owner. The key is only handed to
the sign-in that gave the PIN, but Google tells two of them apart only by the
second in which each signed in and got its token. Another sign-in would have to
match both, while the lock is open. **A copy of the sign-in of the phone itself**,
taken out of a phone that somebody has broken into, needs no such luck: it can
read along whenever that phone opens the lock. The rules cannot tell the two apart.

### Where it lies

Everything is below `users/{uid}`. A lock is one PIN. Another PIN is another
lock, with a new random name.

| Record | Holds | Can be read |
|---|---|---|
| `users/{uid}` | `format` 2, `key` (the name of the key), `lock` (the lock that counts), `salt`, `memory`, `passes`, `digits`, `savedAt`, and `left` when there was a lock before | By the owner |
| `locks/{lock}` | `check`: 32 bytes, Argon2id of the PIN with that salt. `proof`: 64 hex digits, HMAC-SHA256 of the text `spendlight backup proof` with the key of the backups | Never |
| `locks/{lock}/about/key` | `key`: 40 bytes, the name of the key and the key | While the lock is open |
| `locks/{lock}/about/tries` | `n`: goes up with every write. `count`: answers since the last right one. `at` | By the owner |
| `locks/{lock}/answers/{n}` | `kind` (`pin` or `reset`), `given`, and `signIn` and `token`, which are `auth_time` and `iat` of the ID token | Never |
| `locks/{lock}/about/reset` | The wish for a new PIN: `id`, `seal`, `askedAt`, and `stop` when it was stopped | By the owner |

With a password the account has `format` 1 and nothing below `locks`.

### Each step

Every step is one commit, so it happens completely or not at all. Each one that
writes the account or `reset` says what it was made for (`currentDocument`): the
`updateTime` that was read, or that there is none yet. Without that, a step that
arrives late could put a PIN in place of a password that was set in the meantime.

- **Set a PIN**, for a new account or instead of a password: the account with
  `lock`, and in that lock its record, `key` and `tries` with `n` and `count` 0.
- **Another PIN, or a password again**: the new account, the new lock if there is
  one, and the old lock deleted. `left` in the account is SHA-256 of `left `, the
  name of the old lock and `proof`, put together as text. It shows that the phone
  has the key, which it then needs no PIN for. The key of the backups stays the
  same, so all of them can be read all the time. Is it refused although nobody has
  changed the account, see "A lock that is not ours" below.
- **Open it on a new phone**: get a fresh ID token. Then write `answers/{n+1}`,
  raise `n` and `count` by one, and delete `answers/{n}`. Read `key` with the same
  token, then close it: raise `n`, set `count` to 0, and delete the answer. It also
  shuts by itself after 2 minutes. Until it is closed or shut, answers are only
  taken from the sign-in and token that opened it. If reading is refused, see "When
  it goes wrong".
- **Ask for a new PIN**: make a random ticket of 32 bytes and a random `id`, keep
  both on the phone, and only then write `reset` with the `id`, and SHA-256 of the
  ticket as `seal`. After 3 days answer with `kind` `reset` and the ticket, which does not raise `count`,
  read the key and set the new PIN.
- **Stop that**: add `stop` to `reset`, which is SHA-256 of `stop `, the name of the
  lock, the `id` and `proof`. The phone that asked sees it. A new PIN ends it too.
- **Delete everything**: as before, and the lock with all it holds.

An answer can only be deleted when the number has moved on, or the lock is gone.
Whoever takes away `tries` has to take away `answers/{n}` with it. If another phone
gave an answer in between, the step is refused: read `tries` and do it again.

### When it goes wrong

- **Reading the key was refused.** The PIN was wrong only if all of this is true:
  this phone got the reply that its answer was taken, the account still names this
  lock, `n` is still the number this phone wrote, less than 2 minutes have passed
  since then, and the token is the same. Otherwise nobody knows, and the app says
  that it did not work and asks to try again. If the reply got lost, the number in
  `tries` proves nothing: another phone may have taken it.
- **The connection broke after the answer.** Repeat only the reading, with the same
  token, as long as the 2 minutes last. The token must not be renewed between the
  answer and the end, also not after a 401.
- **A right answer was never closed.** It does not count as a guess. After its 2
  minutes, the next answer may set `count` to 1, also during the wait and after 30.
  The app cannot see whether that is so. When `count` is not 0 it sends the answer
  with 1 first, and if that is refused with one more than before. What is refused is
  not counted.
- **An answer is refused both ways.** If `n` has moved, another phone answered in
  between. If it has not, and `at` is less than 2 minutes old, the lock is probably
  open for another phone, or for this one before it was started again: wait until
  the 2 minutes are over. Each time say that another phone is trying to open the
  backup, and stop after three times instead of asking for the PIN again and again.
- **The reply to a step got lost.** Read the account and compare `lock`, or `box`,
  before saying which PIN or password counts. If it is the new one, all is well. If
  it is still the old one, that says nothing yet, because the step can be on its way
  and arrive later. Send exactly the same step again, with the same names and the
  same `currentDocument`: it can only be taken once. After a definite reply, also a
  403, read the account once more, and that counts. Without one say that it is not
  sure, and keep the note on the phone.
- **A new PIN is to be checked.** First read the account. If it does not name the
  lock in the note, another phone has decided since: drop the note and change
  nothing. The same before any repair, which is sent with the `updateTime` of a read
  that still named that lock. `left` is made from the lock in the note, never from
  whatever the account names now.
- **It could not be checked.** No connection is no failed check, and neither is an
  answer that was refused, because somebody used up the guesses or was quicker: try
  again later and change nothing. Only a lock that took the answer and then hands
  out the wrong key or none has failed. Then it depends on what was there before. A
  password: put the old account back, with `left`. A PIN: there is no way back, since
  the old lock is gone and nobody could read it. So the phone sets the chosen PIN
  again as another new lock and checks that, **once and no more**. If that fails as
  well, stop and tell the user. Until it worked, say that the new PIN is not sure yet.
- **The same PIN in a new lock** gives somebody who guesses thirty more tries at it.
  If there were answers in the old lock that are not this phone's own, or its
  guesses were used up, ask for a different PIN.
- **A lock that is not ours.** The account names a lock that this phone does not
  know. Another phone of the user may have set it, or somebody with the Google
  account. Tell the user. If `left` is refused although the account did not change,
  the proof in there is not that of the key, and a wish there cannot be stopped
  either. The phone with the key repairs it in two steps, with a note kept on the
  phone from before the first until after the second:
  1. Delete the account and all of the lock, but no backup.
  2. Make the account again, with the same key and a new PIN or password, and
     `currentDocument` saying that there is none yet.

  In between there is no account, and signing in then makes the phone forget its
  key. While the note is there it must keep it. If the second step finds an account,
  another phone was quicker: read it and begin from the start.
- **There is a wish already.** Read `reset` before asking. Is `seal` that of the
  ticket on this phone, it is the own one, and nothing is sent again. Otherwise say
  since when another phone waits, and ask before replacing it: its three days are
  lost, also when they are over. The phone that asked compares `seal` each time the
  app opens, and says so when another one has replaced its wish.

### What the rules see to

- An answer counts in the same write or is not taken. After 10 since the last
  right one nothing is taken for 24 hours, after 20 again, and after 30 never:
  ten a day without an end would find one PIN in three within a year.
- An answer is a new record each time. A write can leave out fields, and the rules
  then see what was there before, so an old right answer could be used again
  without knowing it. For the same reason `left` and `stop` are different for each
  lock and each wish.
- While a lock is open, nobody else can answer, and nobody can delete the answer.
  Otherwise somebody with the Google account could make a right PIN look wrong, and
  get new guesses each time the owner tries.
- `n` and `count` are whole numbers. A 1.0 equals a 1 in the rules, but the answer
  to it has another name, which no phone would look for.
- The key goes with its lock. As long as it is there, the account names that lock,
  and a lock can only be named together with a key that is new. So nobody can put a
  PIN of their own in front of the key, whatever is deleted first.
- The key must begin with the name that the account gives it. That finds a mix-up,
  but not a wrong key behind the right name. Somebody with the Google account can
  write that as long as there is a password, as they can write a useless `box`, or
  delete the backup. A phone with the backup turned on can repair it, see "A lock
  that is not ours".
- The three days are counted by Google's clock, and start again with every change.

A lock needs at most 9 looks at other records for one write or read, and about 13
in the largest step. Firestore allows 10 and 20.

### Together with version 1.7.0

- With a PIN it goes on making and restoring backups on a phone that has the key.
- On a new phone it says that the backup was made by a newer version.
- It can neither set a password over the PIN nor delete the backup. It says that
  Google does not accept this version of the app, and nothing changes.
- An account with a password stays as it is until it is changed on a phone that
  has the key.
- It does not know about wishes for a new PIN, and goes on making backups without a
  word while the three days pass. Only phones with the new version warn and can stop
  one.
- If somebody with the Google account puts a lock over the password, it cannot
  repair that, and goes on making backups that no new phone can open. It needs the
  update.

### What the app has to do

All of this is in `cloud_pin.dart` and `lib/features/files`, except a fresh sign-in for
the check. The app only gets a fresh token for that, so that Google is not opened a
second time.

- **Find out which rules are in force** before it offers a PIN: read
  `users/{uid}/locks/0000000000000000/about/tries` by itself. The new rules say that
  there is none, the old ones refuse. With the old ones only the password is
  offered. If a PIN is sent all the same, all of it is refused.
- **Open the lock once right after setting it**, as a new phone would, and compare
  the key. Best with a fresh sign-in, so that an older copy of it cannot read along,
  and close it at once.
- **Keep on the phone what the check needs, before anything is sent**, in the key
  vault: the key of the backups, the name of the new lock, its `check`, the
  `updateTime` it was made for, and the old account if that had a password. The check
  is then made at the next start if the app is closed in between. After a good check
  only the key and the name of the lock stay. The PIN can be worked out from `check`,
  so it must never stay longer or go anywhere else. After a forgotten PIN this
  matters most: until then no other phone may have the key.
- Refuse the PINs that people choose most, such as 1234, 0000, and years. Thirty
  guesses are few for any other and enough for those.
- Look at `reset` and `count` when it is opened and with every backup, on a phone
  with the key, and tell the user about a wish or wrong answers. Ask for the finger
  or the PIN of the app before stopping a wish or setting a new PIN.
- Compare the name of the key with that in the account, also after opening, and
  `lock` with the one this phone last knew.
- **After a forgotten PIN, do not trust the key by its name.** Somebody with the
  Google account can put their own key under it. Keep it only if it opens the `about`
  of a backup that is there. If it opens none, never make backups with it, but offer
  to start anew with a new key. They could also have replaced the backups, which
  nobody can find out on a new phone. So show what was found and when it was made,
  and turn the backup on only after the user has said that it is theirs.
- After an answer that got lost, read `tries` before the next one.
- Say before the choice that whoever runs the backup could open it with a PIN, and
  not with a password, and that other phones have to be updated first to warn about
  a wish for a new PIN.
- **Ask for a new token once after making an account**, before saying that the
  backup is on. A phone that leaves the page without a backup removes the account at
  Firebase, and the old token goes on working for a while. The app does this for a
  password already.

### What the user sees

- A new backup asks "How should it open?" first, with what each way protects from. With
  the old rules it goes straight to the password.
- On a new phone, the digits. After wrong ones it says how many are left, or in how many
  hours to try again. While another phone has the lock open it counts the time down, and
  after three times it stops.
- "Forgot PIN?" shows both ways: a phone that has the backup, or three days. When they
  are over it shows the backups, and asks for a new PIN only after "Yes, it is mine".
- On a phone with the backup, the Month screen and the page of the backup say when
  somebody asked for a new PIN, with a button that stops it, when the way in was changed
  on another phone, when there were wrong PINs, and when a new PIN is not checked yet.
  The app looks some seconds after it is opened, at most once an hour.

**Publish the rules before the app**, and never older ones again once somebody has
a PIN: they would not hand out the key, and let version 1.7.0 write over the lock.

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
4. Publish the rules, and again whenever they change: `cd firebase`, then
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
