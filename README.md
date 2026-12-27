# Spendlight

A private, open-source monthly money planner for Android and iOS. Plan the month
from your salary and fixed expenses, log what you spend, and see what is left.

**Early development. Do not rely on it for real records yet.**

| Platform | Status |
|---|---|
| Android | In development, tested on an emulator |
| iOS | Not tested on a device |

- Works offline, with no account.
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

After changing database tables, run `dart run build_runner build`.
See [docs/testing.md](docs/testing.md) for the checks and
[docs/architecture.md](docs/architecture.md) for how the code is arranged.

## License

[MIT](LICENSE)
