# Contributing

Thank you for helping. Ideas, reports, texts and code are all welcome.

## Before you start

- **A problem:** open an issue with what you did, what you expected and what
  happened. Leave out your real amounts and names.
- **A security problem:** never in public. See [SECURITY.md](SECURITY.md).
- **A new feature:** open an issue first, so that no work is wasted.

Spendlight will never have ads, tracking, bank logins, SMS reading, spending
scores or investment advice.

## Set up

Install Flutter 3.50.4, then:

```
flutter pub get
flutter run
```

No keys or accounts are needed. The Google backup then says that it is not set up
in this build. [docs/cloud.md](docs/cloud.md) explains how to use your own.

## Before you open a pull request

```
dart format lib test tool
dart analyze --fatal-infos lib test tool
flutter test
```

- Read [docs/architecture.md](docs/architecture.md). A test enforces the layers.
- Money is always a whole number of the smallest unit, and every total comes from
  `MonthSummary`.
- Add a test that fails without your change.
- Texts live in `lib/l10n/app_en.arb`. Keep them short and plain. A new
  text is needed in the nine other languages too. Run `flutter gen-l10n` after a
  change.
- After a change to the tables, follow the steps in the architecture page.
- Say how you checked it, and add a picture when a screen changes.

By contributing you agree that your work is under the [MIT licence](LICENSE).
