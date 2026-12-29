# How Spendlight works, in pictures

The pictures move on their own. They stand still, with everything on them, if your
computer or phone is set to show less movement. All amounts are made up.

- [What is left to spend](#what-is-left-to-spend)
- [A month from start to end](#a-month-from-start-to-end)
- [How the app is built](#how-the-app-is-built)
- [How your data is protected on the phone](#how-your-data-is-protected-on-the-phone)
- [The Google backup](#the-google-backup)
- [Updates](#updates)
- [Together with Event Counter](#together-with-event-counter)

## What is left to spend

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="images/diagrams/money-dark.svg">
  <img src="images/diagrams/money-light.svg" alt="Money in of 60,000 rupees, less 32,000 for bills, 10,000 for goals and 9,500 already spent, leaves 8,500. With 19 days to go that is 447 a day." width="760">
</picture>

- **Money in** is the salary, other income and what you brought over from the month
  before.
- **Bills** count with their planned amount until they are paid, and then with what
  you really paid. A bill you skip counts nothing.
- **Goals** count once, when you set the money aside. What a goal pays for later
  takes nothing more from the month.
- **Spent** is everything else, less money that came back.
- Money you lend or borrow is neither spending nor income. It changes what is left
  as a line of its own, which the picture leaves out.

## A month from start to end

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="images/diagrams/month-dark.svg">
  <img src="images/diagrams/month-light.svg" alt="Copy the bills, log what you spend, check your balance when you like, and when the month ends decide what happens to what is left. Then the next month starts." width="760">
</picture>

Nothing is copied or brought over by itself: you decide each time. Bills can also
come every few weeks or months, or once a year, and show up in the month they are due.
If you correct an older month later, the app asks again about what it left.

## How the app is built

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="images/diagrams/architecture-dark.svg">
  <img src="images/diagrams/architecture-light.svg" alt="An expense goes from the screens through state and stores into the encrypted database. The stores read the month again, the money rules add it up, and the new amount goes back up to the screens. The internet is only used for a backup and for updates, and only after a yes." width="760">
</picture>

Screens never add up money and never touch the database. They watch the state, and
the state gets everything from the stores. When something is saved, the stores read
the month again, the money rules add it up, and every page that shows it changes.
The rules are plain Dart without a phone or a network, so they can be tested
thoroughly. [architecture.md](architecture.md) has the details.

## How your data is protected on the phone

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="images/diagrams/phone-dark.svg">
  <img src="images/diagrams/phone-light.svg" alt="The app lock checks who you are. The database stays encrypted all the time, and its key is protected by Android Keystore or the iOS Keychain. When the app locks, the database closes." width="760">
</picture>

The app lock and the encryption are two separate things. The lock is optional and
checks who you are. The encryption is always on, also without a lock.
[SECURITY.md](../SECURITY.md) also says what is not protected.

## The Google backup

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="images/diagrams/backup-dark.svg">
  <img src="images/diagrams/backup-light.svg" alt="Your data is packed and encrypted on the phone with a random key. Your backup password locks that key. Only the encrypted copies and the locked key go to Google. The password never leaves the phone." width="760">
</picture>

It is off until you turn it on. To restore on a new phone, you sign in and type the
backup password, which opens the locked key, and the key opens the backup. Nobody can
recover a forgotten password. Google does see your account, when a backup is made and
roughly how large it is. More in [cloud.md](cloud.md).

## Updates

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="images/diagrams/updates-dark.svg">
  <img src="images/diagrams/updates-light.svg" alt="After your yes the app reads the list of versions at GitHub once a day. It downloads only when you tap, checks size and SHA-256, then the name, version and signing key, and Android asks you before anything is installed. A file that fails a check is thrown away." width="760">
</picture>

A copy from Google Play would get its updates there and has none of this.

## Together with Event Counter

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="images/diagrams/link-dark.svg">
  <img src="images/diagrams/link-light.svg" alt="Event Counter hands over a name and a day through one door that checks who is asking. Spendlight asks for its PIN and opens a form that is filled in, and nothing is saved until you tap Save. The other way, Event Counter sees the dates of bills, loans and goals only if you switch that on, and amounts only with a second switch. Both apps are on your phone, without a server." width="760">
</picture>

[Event Counter](https://github.com/mvrk33/EventCounter) is an app for dates and reminders of the same maker, for Android. From
an event there you can plan a budget, save for a gift or add an expense here. It hands
over the name and the day, and may ask to open something it knows about. It is never
told what you did with the form.

The other way is off until you switch it on in More, Event Counter. The app then
writes a small file outside the encrypted database, because Event Counter can ask while
Spendlight is locked. It holds the next few days of each bill, and Event Counter gets
the first that has not passed. The file goes when you switch it off or delete everything.
[PRIVACY.md](../PRIVACY.md) says exactly what is in it.

## Changing a picture

They are drawn by `python tool/draw_diagrams.py`, in light and dark, with the colours
of the app. Change them there and never in the SVG files.
