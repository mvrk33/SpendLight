<img src="docs/images/icon.png" alt="" width="96">

# Spendlight

A private, open-source monthly money planner for Android and iOS, made in India.
It starts in rupees and follows where your phone is, and other currencies work
too. Plan the month from your salary and bills, log what you spend, and
see what is left.

Version 1.9 starts with one number and a line that says how the month is going, shows
what comes in the next two weeks, and reads the receipts you share from payment apps.
Version 1.6 works together with [Event Counter](https://github.com/mvrk33/EventCounter),
an app for dates and reminders of the same maker. Version 1.5 brought a new look, with
cards like those in a wallet, pictures for every category, and fewer taps for what you
do most. Spendlight speaks English and nine Indian languages, and has a home screen
widget, bills that are not monthly, and a whole year on one page.
Since version 1.2.0 it can update itself: if you say yes, it looks at GitHub once
a day, shows what is new, and installs it once you agree.

<a href="https://github.com/mvrk33/SpendLight/releases/download/v1.10.2/spendlight-1.10.2-arm64.apk"><img src="docs/images/download.svg" width="250" alt="Download Spendlight for most phones"></a>
<a href="https://github.com/mvrk33/SpendLight/releases/download/v1.10.2/spendlight-1.10.2-older-phones.apk"><img src="docs/images/download-older.svg" width="250" alt="Download Spendlight: Older phones, 32-bit"></a>
<a href="https://github.com/mvrk33/SpendLight/releases/download/v1.10.2/spendlight-1.10.2-emulator.apk"><img src="docs/images/download-x86.svg" width="250" alt="Download Spendlight: Emulator, or Chromebook (x86)"></a>

They need Android 7 or newer. The download starts right away (about 35 MB). Then open the file and allow the installation.
Not sure which one? Take the first. If the phone says that the app does not fit, take the second.
[All versions](https://github.com/mvrk33/SpendLight/releases)

It is new, so keep a backup of anything you cannot lose.

<table>
  <tr>
    <td align="center" width="25%">
      <picture>
        <source media="(prefers-color-scheme: dark)" srcset="docs/images/screens/month-dark.png">
        <img src="docs/images/screens/month-light.png" alt="Home: ₹23,410.50 left to spend, a line that is below the plan, and what is coming up" width="190">
      </picture>
      <br>See what is left
    </td>
    <td align="center" width="25%">
      <picture>
        <source media="(prefers-color-scheme: dark)" srcset="docs/images/screens/add-dark.png">
        <img src="docs/images/screens/add-light.png" alt="Adding an expense in one line: petrol 500, what it leaves, and the category it found" width="190">
      </picture>
      <br>Add an expense in seconds
    </td>
    <td align="center" width="25%">
      <picture>
        <source media="(prefers-color-scheme: dark)" srcset="docs/images/screens/people-dark.png">
        <img src="docs/images/screens/people-light.png" alt="Three friends who owe money, and one to pay back" width="190">
      </picture>
      <br>Lent and borrowed
    </td>
    <td align="center" width="25%">
      <picture>
        <source media="(prefers-color-scheme: dark)" srcset="docs/images/screens/loan-dark.png">
        <img src="docs/images/screens/loan-light.png" alt="A car loan: about how much is still owed, and when it ends" width="190">
      </picture>
      <br>Loans and EMIs
    </td>
  </tr>
  <tr>
    <td align="center" width="25%">
      <picture>
        <source media="(prefers-color-scheme: dark)" srcset="docs/images/screens/event-dark.png">
        <img src="docs/images/screens/event-light.png" alt="A budget for Diwali with its own list of costs" width="190">
      </picture>
      <br>Festivals and weddings
    </td>
    <td align="center" width="25%">
      <picture>
        <source media="(prefers-color-scheme: dark)" srcset="docs/images/screens/year-dark.png">
        <img src="docs/images/screens/year-light.png" alt="A whole year: money in, bills, spending and what was left, month by month" width="190">
      </picture>
      <br>A year on one page
    </td>
    <td align="center" width="25%">
      <picture>
        <source media="(prefers-color-scheme: dark)" srcset="docs/images/screens/insights-dark.png">
        <img src="docs/images/screens/insights-light.png" alt="Six months as bars, and where the money went as a ring with its categories" width="190">
      </picture>
      <br>See where it went
    </td>
    <td align="center" width="25%">
      <picture>
        <source media="(prefers-color-scheme: dark)" srcset="docs/images/screens/plan-dark.png">
        <img src="docs/images/screens/plan-light.png" alt="The whole pay in four parts: payments, needs, wants and for later" width="190">
      </picture>
      <br>Give your pay a place
    </td>
  </tr>
</table>

<table>
  <tr>
    <td align="center" width="33%">
      <picture>
        <source media="(prefers-color-scheme: dark)" srcset="docs/images/screens/welcome-dark.png">
        <img src="docs/images/screens/welcome-light.png" alt="The first page: continue with Google, start without an account, or open a backup file" width="190">
      </picture>
      <br>Start with Google or without
    </td>
    <td align="center" width="33%">
      <picture>
        <source media="(prefers-color-scheme: dark)" srcset="docs/images/screens/lock-dark.png">
        <img src="docs/images/screens/lock-light.png" alt="The lock page with a PIN and a finger" width="190">
      </picture>
      <br>Locked with a PIN or a finger
    </td>
    <td align="center" width="33%">
      <picture>
        <source media="(prefers-color-scheme: dark)" srcset="docs/images/screens/settings-dark.png">
        <img src="docs/images/screens/settings-light.png" alt="The settings, with the backup on top" width="190">
      </picture>
      <br>Everything in its place
    </td>
  </tr>
</table>

The data is made up. The app has a light, a dark and a true black theme.

## From your home screen

Android only. The widget shows what is left, and adds an expense without opening the app.

<table>
  <tr>
    <td align="center" width="33%">
      <img src="docs/images/screens/widget.png" alt="Widget: 59,464 rupees left to spend, a plus, and milk, auto and chai to add with one tap" width="270">
      <br>What you buy often, in one tap
    </td>
    <td align="center" width="33%">
      <img src="docs/images/screens/widget-undo.png" alt="Widget: Chai 20 rupees added, with Undo" width="270">
      <br>A wrong tap is undone
    </td>
    <td align="center" width="33%">
      <img src="docs/images/screens/widget-sheet.png" alt="A small sheet: petrol 500 is 500 rupees for transport, today" width="270">
      <br>Or type it in one line
    </td>
  </tr>
</table>

Eleven smaller ones are there as well, under *Settings*, *Widgets*:

<img src="docs/images/screens/widgets.png" alt="Eleven widgets: today, the next bill with Paid, quick add with four categories, goals, a festival with the days left, this week as bars, festivals this month, where it went, a split with Got it, a loan, and a slim bar" width="810">

Amounts and names are only on them if you switch that on. With an app lock your PIN comes first,
unless you allow adding without it.

| Platform | Status |
|---|---|
| Android 7 or later | Released, tested on an emulator and not yet on many real phones |
| iOS | Compiles, but not tested on a device. No download |

## What it does

- Add an expense in one line, such as "chai 20": it finds the amount and the category,
  and learns new words from you. What you buy often is one tap.
- Share a screenshot of a payment from PhonePe, Google Pay, Amazon Pay or CRED (Android).
  Spendlight reads it on the phone, adds the expense, and says so with Undo. While it is
  locked it says that the receipt has arrived, and adds it once you open the app.
- Link who you pay to a bill, an EMI or something planned, and the next receipt ticks it
  off by itself.
- Plan what you will pay, once or a number of times: the bike service, gold, an insurance.
- See the next two weeks with every payment, and what comes in the months after.
- Copy bills into the next month in one go. They can come every month, every few
  weeks or months, or once a year.
- Loans and EMIs: about how much is still owed, when a loan ends, and what paying
  extra would save.
- Say whom something is for, if you like: "medicine papa 640" is for Papa. See what each
  person in the family costs a month.
- Months start by themselves with the bills, and one card on Home holds what is left to do.
- Lent and borrowed: who owes you and whom you owe. Split a bill with friends, so
  that only your share counts as spending.
- Plan a festival, a wedding or a trip with one budget and its own list of costs.
- See the days of festivals up to 2040, for those you keep. What nobody has announced yet says so.
- Plan a festival again from what you really paid the last time, line by line, and keep
  money aside for it before the month has used it up. The app never makes up an amount.
- Rank goals such as trips, gifts and yearly costs, and see when each is ready.
- Optional limits for needs, wants and single categories.
- See where money went, without scores or advice, and a whole year on one page,
  saved as a PDF if you like.
- On Android, a home screen widget that adds expenses without opening the app: type
  "petrol 500", or tap what you buy often. It hides amounts until you turn them on.
- Eleven smaller widgets: what today still has, the next bill, goals, a festival or trip,
  this week, where it went, who owes whom, and more. Tick off a bill right there.
- On Android, [keep a trip or your shopping in view](#keep-it-in-view): what is spent, as a
  notification, while it is going on.
- On Android, works [together with Event Counter](#together-with-event-counter):
  plan a budget from an event, and see bills there if you switch that on.
- Bill reminders that work offline and hide names and amounts by default.
- Make it your own: colours that always stay readable, which tabs you see, what
  Home shows and how you add expenses.
- Speaks English, and if you choose it Hindi, Marathi, Bengali, Tamil, Telugu,
  Gujarati, Kannada, Malayalam or Punjabi. These translations are new, and no
  native speaker has checked them yet.
- Works offline, with no account.
- Updates from GitHub, only if you want them.
- Optional Google backup, encrypted on the phone. It opens with a short PIN, or with a
  password that nobody but you knows.

- Data is encrypted on the phone.
- An app lock with a PIN, fingerprint or face, recommended at the start.
- Encrypted backup file, and CSV import and export.
- No ads, analytics or tracking.

## Together with Event Counter

[Event Counter](https://github.com/mvrk33/EventCounter) counts the days to what is
coming. With both apps on one Android phone, it knows when something happens and
Spendlight what it costs.

<table>
  <tr>
    <td align="center" width="25%">
      <picture>
        <source media="(prefers-color-scheme: dark)" srcset="docs/images/screens/link-event-dark.png">
        <img src="docs/images/screens/link-event-light.png" alt="The page of a trip in Event Counter, with the button Plan the money" width="190">
      </picture>
      <br>1. Plan the money of a trip
    </td>
    <td align="center" width="25%">
      <picture>
        <source media="(prefers-color-scheme: dark)" srcset="docs/images/screens/link-form-dark.png">
        <img src="docs/images/screens/link-form-light.png" alt="The form for a new event in Spendlight, with the name, the day and the kind filled in" width="190">
      </picture>
      <br>2. Name and day are there already
    </td>
    <td align="center" width="25%">
      <picture>
        <source media="(prefers-color-scheme: dark)" srcset="docs/images/screens/link-sharing-dark.png">
        <img src="docs/images/screens/link-sharing-light.png" alt="The page Event Counter in Spendlight, with a switch for dates and one for amounts" width="190">
      </picture>
      <br>3. Share dates, if you want
    </td>
    <td align="center" width="25%">
      <picture>
        <source media="(prefers-color-scheme: dark)" srcset="docs/images/screens/link-list-dark.png">
        <img src="docs/images/screens/link-list-light.png" alt="The list of Event Counter with the rent between a birthday and a trip" width="190">
      </picture>
      <br>4. See the rent among your dates
    </td>
  </tr>
</table>

You can also save for a gift from a birthday, and add the expense after a reminder such
as the vet. This needs Spendlight 1.6.0 and Event Counter 1.8.0, or later ones.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/images/diagrams/link-dark.svg">
  <img src="docs/images/diagrams/link-light.svg" alt="A tap on Plan the money for a trip in Event Counter hands over its name and day through one door that checks who is asking. Spendlight asks for its PIN and opens a form that is filled in, and nothing is saved until you tap Save. The other way, Event Counter sees the dates of bills, loans and goals only if you switch that on, such as the rent in 3 days, and amounts only with a second switch. Both apps are on your phone, without a server." width="760">
</picture>

Both switches are off until you turn them on.

<details>
<summary><b>What is shared, and where it is kept</b></summary>
<br>

Event Counter hands over a name and a day, or asks to open something it knows about. It
is never told what you did with the form.

The other way is off until you switch it on in *Settings*, *Event Counter*. The app then
writes a small file outside the encrypted database, because Event Counter can ask while
Spendlight is locked. It holds the next few days of each bill, and Event Counter gets
the first that has not passed. The file goes when you switch it off or delete everything.
[PRIVACY.md](PRIVACY.md) says exactly what is in it.

</details>

## Keep it in view

Android only. On the page of a trip, a festival or another event that is going on, tap
*Keep it in view*. A quiet notification then shows "₹1,250 of ₹3,000 spent" with a bar,
and a button to add the next expense. On Android 16 and later it can also be a small
capsule at the top of the screen, with the amount in it. For the shops, tap *Limits*,
then *Shopping*, and set a limit just for now.

<img src="docs/images/screens/in-view.png" alt="Notification: 1,250 of 3,000 rupees spent, shopping, today, with the buttons Add expense and End" width="380">

It starts only when you tap, and ends when you tap *End*, swipe it away, or the day is
over. The lock screen shows none of it unless you allow that, and *Hide amounts* hides the
amounts here too.

## How it works

What is left to spend is one sum, and the whole app uses the same one. The pictures
move on their own, and stand still if your device is set to show less movement.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/images/diagrams/money-dark.svg">
  <img src="docs/images/diagrams/money-light.svg" alt="Money in of 60,000 rupees, less 32,000 for bills, 10,000 for goals and 9,500 already spent, leaves 8,500. With 19 days to go that is 447 a day." width="760">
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

Tap a line to open it:

<details>
<summary><b>A month from start to end</b></summary>
<br>

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/images/diagrams/month-dark.svg">
  <img src="docs/images/diagrams/month-light.svg" alt="Copy the bills, log what you spend, check your balance when you like, and when the month ends decide what happens to what is left. Then the next month starts." width="760">
</picture>

A new month starts by itself with the bills of the last one, and with other pay that
comes every month. You can undo that, or turn it off. What is left over is never brought
over by itself: you decide each time. Bills can also
come every few weeks or months, or once a year, and show up in the month they are due.
If you correct an older month later, the app asks again about what it left.

</details>

<details>
<summary><b>How the app is built</b></summary>
<br>

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/images/diagrams/architecture-dark.svg">
  <img src="docs/images/diagrams/architecture-light.svg" alt="An expense goes from the screens through state and stores into the encrypted database. The stores read the month again, the money rules add it up, and the new amount goes back up to the screens. The internet is only used for a backup and for updates, and only after a yes." width="760">
</picture>

Screens never add up money and never touch the database. They watch the state, and
the state gets everything from the stores. When something is saved, the stores read
the month again, the money rules add it up, and every page that shows it changes.
The rules are plain Dart without a phone or a network, so they can be tested
thoroughly. [docs/architecture.md](docs/architecture.md) has the details.

</details>

<details>
<summary><b>How your data is protected on the phone</b></summary>
<br>

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/images/diagrams/phone-dark.svg">
  <img src="docs/images/diagrams/phone-light.svg" alt="The app lock checks who you are. The database stays encrypted all the time, and its key is protected by Android Keystore or the iOS Keychain. When the app locks, the database closes." width="760">
</picture>

The app lock and the encryption are two separate things. The lock is optional and
checks who you are. The encryption is always on, also without a lock.
[SECURITY.md](SECURITY.md) also says what is not protected.

</details>

<details>
<summary><b>The Google backup</b></summary>
<br>

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/images/diagrams/backup-dark.svg">
  <img src="docs/images/diagrams/backup-light.svg" alt="With a password: your data is packed and encrypted on the phone with a random key. Your backup password locks that key. Only the encrypted copies and the locked key go to Google. The password never leaves the phone." width="760">
</picture>

It is off until you turn it on, and then you choose how a new phone opens it:

| | PIN | Password |
|---|---|---|
| On a new phone | Your Google account and 4 or 6 digits | Your Google account and the password |
| Forgotten | A new one, on a phone with the backup or after 3 days | Lost, unless a phone still has the backup |
| Who runs the backup | Could open it | Cannot |

The picture shows the way with a password, which opens the locked key. With a PIN the
key lies at Google, and the rules of the database hand it out only for the right one.
Ten wrong ones shut it for a day. Google does see your account, when a backup is made and
roughly how large it is. More in [docs/cloud.md](docs/cloud.md).

</details>

<details>
<summary><b>Updates</b></summary>
<br>

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/images/diagrams/updates-dark.svg">
  <img src="docs/images/diagrams/updates-light.svg" alt="After your yes the app reads the list of versions at GitHub once a day. It downloads only when you tap, checks size and SHA-256, then the name, version and signing key, and Android asks you before anything is installed. A file that fails a check is thrown away." width="760">
</picture>

A copy from Google Play would get its updates there and has none of this.

</details>

## Run it

Needs Flutter 3.50.4. No other setup or keys.

```
flutter pub get
flutter run
```

The Google backup needs a Firebase project of your own. Without one the app says
that it is not set up in this build. See [docs/cloud.md](docs/cloud.md).

After changing database tables, run `dart run build_runner build`.
See [docs/testing.md](docs/testing.md) for the checks and
[docs/architecture.md](docs/architecture.md) for how the code is arranged.

## Privacy, security and helping

- [Privacy policy](PRIVACY.md)
- [Security, and how to report a problem privately](SECURITY.md)
- [Contributing](CONTRIBUTING.md)

## License

[MIT](LICENSE)
