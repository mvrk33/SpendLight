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
