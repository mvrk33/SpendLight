<img src="docs/images/icon.png" alt="" width="96">

# Spendlight

A private, open-source monthly money planner for Android and iOS, made in India.
It starts in rupees and follows where your phone is, and other currencies work
too. Plan the month from your salary and bills, log what you spend, and
see what is left.

Version 1.6 works together with [Event Counter](https://github.com/mvrk33/EventCounter),
an app for dates and reminders of the same maker. Version 1.5 brought a new look, with
cards like those in a wallet, pictures for every category, and fewer taps for what you
do most. Spendlight speaks English and nine Indian languages, and has a home screen
widget, bills that are not monthly, and a whole year on one page.
Since version 1.2.0 it can update itself: if you say yes, it looks at GitHub once
a day, shows what is new, and installs it once you agree.

**[Download Spendlight for Android](https://github.com/mvrk33/spendlight/releases/latest).**
It is new, so keep a backup of anything you cannot lose.

<table>
  <tr>
    <td align="center" width="25%">
      <picture>
        <source media="(prefers-color-scheme: dark)" srcset="docs/images/screens/month-dark.png">
        <img src="docs/images/screens/month-light.png" alt="The month: ₹23,410.50 left to spend, a suggestion, bills and spending" width="190">
      </picture>
      <br>See what is left
    </td>
    <td align="center" width="25%">
      <picture>
        <source media="(prefers-color-scheme: dark)" srcset="docs/images/screens/add-dark.png">
        <img src="docs/images/screens/add-light.png" alt="Adding an expense: ₹180 for petrol, what it leaves, and the suggested category" width="190">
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
        <img src="docs/images/screens/insights-light.png" alt="Where the money went, by category and over six months" width="190">
      </picture>
      <br>See where it went
    </td>
    <td align="center" width="25%">
      <picture>
        <source media="(prefers-color-scheme: dark)" srcset="docs/images/screens/plan-dark.png">
        <img src="docs/images/screens/plan-light.png" alt="Goals such as a trip and a gift, with when each is ready" width="190">
      </picture>
      <br>Plan goals in order
    </td>
  </tr>
</table>

The data is made up. The app has a light, a dark and a true black theme.

| Platform | Status |
|---|---|
| Android 7 or later | Released, tested on an emulator and not yet on many real phones |
| iOS | Compiles, but not tested on a device. No download |

## What it does

- Copy bills into the next month in one go. They can come every month, every few
  weeks or months, or once a year.
- Loans and EMIs: about how much is still owed, when a loan ends, and what paying
  extra would save.
- Lent and borrowed: who owes you and whom you owe. Split a bill with friends, so
  that only your share counts as spending.
- Plan a festival, a wedding or a trip with one budget and its own list of costs.
- Rank goals such as trips, gifts and yearly costs, and see when each is ready.
- Optional limits for needs, wants and single categories.
- See where money went, without scores or advice, and a whole year on one page,
  saved as a PDF if you like.
- On Android, a home screen widget and quick ways to add an expense. The widget
  hides amounts until you turn them on.
- On Android, works together with Event Counter:
  plan a budget from an event, and see bills there if you switch that on. See
  [how](docs/how-it-works.md#together-with-event-counter).
- Bill reminders that work offline and hide names and amounts by default.
- Make it your own: colours that always stay readable, which tabs you see, what
  the Month screen shows and how you add expenses.
- Speaks English, and if you choose it Hindi, Marathi, Bengali, Tamil, Telugu,
  Gujarati, Kannada, Malayalam or Punjabi. These translations are new, and no
  native speaker has checked them yet.
- Works offline, with no account.
- Updates from GitHub, only if you want them.
- Optional Google backup, encrypted on the phone with a password only you know.

- Data is encrypted on the phone.
- Optional app lock with a PIN, fingerprint or face.
- Encrypted backup file, and CSV import and export.
- No ads, analytics or tracking.

## How it works

What is left to spend is one sum, and the whole app uses the same one:

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/images/diagrams/money-dark.svg">
  <img src="docs/images/diagrams/money-light.svg" alt="Money in of 60,000 rupees, less 32,000 for bills, 10,000 for goals and 9,500 already spent, leaves 8,500. With 19 days to go that is 447 a day." width="760">
</picture>

An expense goes down into the encrypted database, and the new amount comes back up:

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/images/diagrams/architecture-dark.svg">
  <img src="docs/images/diagrams/architecture-light.svg" alt="An expense goes from the screens through state and stores into the encrypted database. The stores read the month again, the money rules add it up, and the new amount goes back up to the screens. The internet is only used for a backup and for updates, and only after a yes." width="760">
</picture>

[How it works, in pictures](docs/how-it-works.md) also shows a whole month, how your
data is protected, the Google backup, and updates.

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
