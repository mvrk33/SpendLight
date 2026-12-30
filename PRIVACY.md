# Privacy policy

Spendlight keeps track of your money on your phone. It has no ads, no analytics,
no tracking and no crash reporting. You do not need an account.

*Last changed: 30 December 2026. Applies to the Spendlight app
(`io.github.mvrk33.spendlight`), published by mvrk33 on GitHub.*

## What stays on your phone

Everything you enter: amounts, names, notes, dates, goals, limits, loans, events,
who owes you or whom you owe, and settings.
What you delete is hidden at once, and removed for good about 30 days later. Until
then it is part of backups. When you restore a backup, what was on the phone
before is kept there, encrypted, for 30 days, so that you can undo it. The name of
a person stays as long as money lent to them or borrowed from them is still
recorded.
It is kept in an encrypted database. Its key is protected by the security of your
phone (Android Keystore or iOS Keychain).

Nobody else gets this data, including the people who make Spendlight. The one
exception is what you choose to share with Event Counter, another app on the same
phone. See below.

- **PIN:** only a scrambled form is kept, from which the PIN cannot be read.
- **Fingerprint and face:** your phone checks them. Spendlight only learns
  whether it was you.
- **Reminders:** their text is kept outside the encrypted database, because it
  has to appear while the app is closed. It holds only how many bills are due and
  when, unless you choose to show names or amounts.
- **People:** you type the names of those you lend to or borrow from, and of your
  family if you want to see whom money is spent for. Spendlight
  never reads your contacts. A message about what somebody owes you is copied only
  when you tap for it. It has the amount in it, and other apps can read what was
  copied.
- **Home screen widget (Android):** it shows no amounts unless you turn them on.
  Then what is left for each day until the month ends is kept in a small file
  outside the encrypted database. Anybody who sees your home screen sees the
  amount, also while Spendlight is locked, and so does the app that draws your home
  screen. The widget asks Android to keep it off the lock screen. The file is
  deleted when you turn amounts off, hide amounts in the app, remove the last
  widget or delete everything. With *Show what you buy often* that file also has the
  names and prices of up to three such things, and the widget shows them.
- **Smaller widgets (Android):** the same switch counts for all of them. Without it they
  show dots and no names. With it a second file holds what the widgets that you have added
  show on the coming days, such as the name of your next bill, of a goal or of somebody who
  owes you. It goes with the last of them, or when you switch amounts off. "Paid" and "Got
  it" wait encrypted, like an expense that you add there.
- **Adding on the home screen (Android):** what you add with the widget waits, encrypted,
  outside the database until you open Spendlight, and is deleted there once it is saved.
  A small file with your currency, language, colours and the built-in categories lets it
  do that. With an app lock your PIN comes first, unless you turn on *Add without the
  PIN*. Nothing you have saved is shown there.
- **Receipts you share (Android):** a picture that you share with Spendlight is read on
  the phone, by a reader that is part of the app and needs no internet. No copy of the
  picture is kept. The amount, who was paid, the day and the number of the payment
  wait encrypted, like an expense from the widget, until they are in the database. A
  notification says what was added. While the app is locked it only says that a receipt has
  arrived.
- **Keep it in view (Android):** while a trip or a festival is going on, or while you
  shop with a limit just for now, you can start a notification that shows its name, the
  budget and what is spent, also while Spendlight is locked. It never starts by itself.
  Anybody who sees your screen can read it. It is not on the lock screen unless you
  allow that when you start it. *Hide amounts* takes the amounts out of it, and the name
  of the event stays. What it
  shows is kept in a small file outside the encrypted database. The file is deleted when
  you tap *End* or swipe the notification away, with the last day of the event or at
  midnight for shopping, and when you delete the event or everything.
- **Event Counter (Android):** an app for dates by the same maker. If it is on your
  phone, it can open a form here that is filled in with the name and the day of an
  event. Nothing is saved until you tap Save, and it is not told what you did.
  It sees nothing of your data unless you turn on *Share dates* in Settings, Event
  Counter. Then it sees the name and the next day of each bill, the name of each
  loan and when it should end, the name and the date of your goals, and the names of
  budgets you made and of gifts you save for with its events. With *With amounts* it also sees what a bill
  costs, what a goal needs, what was planned and spent for those events, and for gifts
  how much is saved and still to be put aside this month. It can
  show all this without the PIN of Spendlight. It is kept in a small file outside
  the encrypted database, which is deleted when you turn sharing off, remove Event
  Counter and open Spendlight again, or delete everything. The file
  holds the next few days of each bill, so that the right one can be told while
  Spendlight is closed. If Event Counter comes back later, sharing
  is off. Turning sharing off does not
  delete what Event Counter has kept for itself. No other app gets an answer, and
  nothing is sent over the internet for it.
- **Language:** the one you choose is kept outside the encrypted database, so that
  the lock screen and the widget can use it. It is not part of a backup.
- **Suggestions:** the app works them out on your phone, from what you entered.
  Nothing is sent anywhere for them. Each kind can be turned off in More,
  Suggestions. If you say No to one, the app keeps a note of that without the
  words you typed.
- **Country:** to suggest a currency, the app reads the time zone and the country
  of your phone network. This stays on the phone. It never asks for your location.

## Google backup, only if you turn it on

This is off until you sign in with Google on the backup page. Spendlight then
uses Google Firebase to keep a copy.

**What is stored**

- **Your backup, encrypted on your phone.** You choose how it opens. With a password
  that only you know, neither Google nor the people who run Spendlight can read what
  is in it. With a PIN the key is stored as well, and is only given out for the right
  PIN, but the people who run the backup could get at it.
- **With a PIN:** something made from it to compare it with, how often wrong ones were
  entered and when, and whether somebody asked for a new one.
- **Your Google name, picture and email address**, an account number, and when
  you signed in. This comes with signing in and is used only to find your backup.
- **When a backup was made and how large it is.**

As with any connection, Google also sees the internet address of your phone.

**What it is used for:** giving you your data back. It is not sold, not shared
with anyone else and not used for ads.

**Where:** on servers of Google. Your account entry is in the United States, and
the backup is where the database of the project was set up. See
[Privacy and Security in Firebase](https://firebase.google.com/support/privacy).

**How long:** until you delete it. Up to four backups are kept: the two
latest and two older ones.

### Deleting it

- **In the app:** More, Backup and files, Google backup, *Delete the cloud
  backup*. This removes every backup and the account at Firebase at once. Google
  removes it from its own systems within 180 days, and keeps the internet address
  of a sign-in for a few weeks.
- **Without the app:** see [how to ask for deletion](docs/delete-account.md).

*Turn off on this phone* and removing the app do not delete the backup. It is
there for exactly that case.

## Updates, only if you want them

Spendlight asks once whether it may look for updates. Until you say Yes, or tap
*Check now* in More, Updates, it does not contact anybody for them.

- **Looking:** about once a day, while the app is open, it asks GitHub for the
  list of versions. The app does not send which version or phone you have, who
  you are, or anything you entered.
- **Downloading:** only when you tap *Update now*. The file comes from
  GitHub too, so GitHub can see which one your phone fetched.

As with any visit, GitHub sees the internet address of your phone, and that it is
Spendlight that asks. See the
[privacy statement of GitHub](https://docs.github.com/en/site-policy/privacy-policies/github-general-privacy-statement).
The people who make Spendlight do not learn who looked. GitHub only shows them how
often the list and each file were downloaded, by everybody together.

You can turn this off at any time in More, Updates. Your answer on this phone
stays when you restore a backup. A copy from Google Play
gets its updates there and has no such page.

## Files you make

Backup files are encrypted with your password. CSV files and the PDF of a year are
not, and anyone who gets one can read it. The app says so before it saves one. A
CSV file also holds the names of people, your loans and your events. The PDF has
the notes of your biggest expenses and the names of bills and goals. Both are made
on your phone. Where you keep a file is up to you and the app or service you save
it to.

## Deleting what is on the phone

More, *Delete everything*, or remove the app.

## Permissions

| Permission | Why |
|---|---|
| Notifications | Bill reminders and what you keep in view, if you turn them on, and what became of a receipt you share |
| Work in the foreground | So that Android does not stop the app while it reads a receipt you share. It ends with the last one |
| Live updates | Android 16 can show what you keep in view as a small capsule at the top |
| Run after a restart | So that reminders still come, the widget is right, and what you keep in view ends in time |
| Fingerprint or face | Opening the app, if you turn it on |
| Internet | Google backup and updates, each only if you use it |
| Install apps | Updates of Spendlight itself. You allow this in the settings of your phone, and it asks you again before each update. A copy from Google Play does not have this permission |

## Children

Spendlight is not made for children and does not knowingly collect data about
them.

## Changes and questions

Every change to this page can be seen in its
[history](https://github.com/mvrk33/spendlight/commits/main/PRIVACY.md).

For questions about your data, write to
[mvrk33@gmail.com](mailto:mvrk33@gmail.com). Never send your backup PIN or password, or your
real amounts. Everything else fits in the
[issues](https://github.com/mvrk33/spendlight/issues), which everyone can read.

Copies of Spendlight that others build and publish can have a backup of their
own. This policy does not cover those.
