<img src="docs/images/icon.png" alt="" width="96">

# Spendlight

A private, open-source monthly money planner for Android and iOS, made in India.
It starts in rupees and follows where your phone is, and other currencies work
too. Plan the month from your salary and fixed expenses, log what you spend, and
see what is left.

**[Download the first pre-release for Android](https://github.com/mvrk33/spendlight/releases/tag/v1.0.0).**
It is new, so keep a backup of anything you cannot lose.

| Platform | Status |
|---|---|
| Android 7 or later | Pre-release, tested on an emulator |
| iOS | Compiles, but not tested on a device. No download |

- Copy fixed expenses into the next month in one go.
- Rank goals such as trips, gifts and yearly costs, and see when each is ready.
- Optional limits for needs, wants and single categories.
- See where money went, without scores or advice.
- Bill reminders that work offline and hide names and amounts by default.
- Make it your own: colours that always stay readable, which tabs you see, what
  the Month screen shows and how you add expenses.
- Works offline, with no account.
- Optional Google backup, encrypted on the phone with a password only you know.

- Data is encrypted on the phone.
- Optional app lock with a PIN, fingerprint or face.
- Encrypted backup file, and CSV import and export.
- No ads, analytics or tracking.

## Screens

<table>
  <tr>
    <td align="center" width="33%">
      <picture>
        <source media="(prefers-color-scheme: dark)" srcset="docs/images/screens/month-dark.png">
        <img src="docs/images/screens/month-light.png" alt="The month: ₹23,410.50 left to spend, fixed expenses and spending" width="240">
      </picture>
      <br>See what is left
    </td>
    <td align="center" width="33%">
      <picture>
        <source media="(prefers-color-scheme: dark)" srcset="docs/images/screens/add-dark.png">
        <img src="docs/images/screens/add-light.png" alt="Adding an expense: an amount and a category" width="240">
      </picture>
      <br>Add an expense in seconds
    </td>
    <td align="center" width="33%">
      <picture>
        <source media="(prefers-color-scheme: dark)" srcset="docs/images/screens/new-month-dark.png">
        <img src="docs/images/screens/new-month-light.png" alt="Setting up May with the fixed expenses of April" width="240">
      </picture>
      <br>Copy the bills to a new month
    </td>
  </tr>
  <tr>
    <td align="center" width="33%">
      <picture>
        <source media="(prefers-color-scheme: dark)" srcset="docs/images/screens/plan-dark.png">
        <img src="docs/images/screens/plan-light.png" alt="Goals such as a trip and a gift, with when each is ready" width="240">
      </picture>
      <br>Plan goals in order
    </td>
    <td align="center" width="33%">
      <picture>
        <source media="(prefers-color-scheme: dark)" srcset="docs/images/screens/insights-dark.png">
        <img src="docs/images/screens/insights-light.png" alt="Where the money went, by category" width="240">
      </picture>
      <br>See where it went
    </td>
    <td align="center" width="33%">
      <picture>
        <source media="(prefers-color-scheme: dark)" srcset="docs/images/screens/six-months-dark.png">
        <img src="docs/images/screens/six-months-light.png" alt="Needs, wants and savings over six months" width="240">
      </picture>
      <br>Follow needs, wants, savings
    </td>
  </tr>
</table>

The data is made up. The app has a light, a dark and a true black theme.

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
