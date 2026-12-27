# Architecture

| Folder | Holds | May import |
|---|---|---|
| `lib/domain` | Money, calendar and month rules, in plain Dart | Nothing else |
| `lib/data` | Encrypted database, key storage, stores | `domain` |
| `lib/state` | Providers that join stores to screens | `domain`, `data`, `ui` |
| `lib/ui` | Colours, theme, shared widgets | `domain` |
| `lib/features` | One folder per screen or flow. Never import each other | `domain`, `data`, `state`, `ui` |
| `lib/app` | Startup, routing and the gate in front of every page | Everything |

`test/architecture_test.dart` enforces this.

## Rules that protect people's money and data

- Amounts are whole numbers of the smallest currency unit. Never use decimals.
- Every total comes from `MonthSummary`. Screens never add up money themselves.
- A database that cannot be opened is never deleted or replaced automatically.
- The Keystore key is never recreated while a stored secret exists.
- Dates are calendar days without times, so travel cannot move an expense.
