# Architecture

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="images/diagrams/architecture-dark.svg">
  <img src="images/diagrams/architecture-light.svg" alt="An expense goes from the screens through state and stores into the encrypted database. The stores read the month again, the money rules add it up, and the new amount goes back up to the screens. The internet is only used for a backup and for updates, and only after a yes." width="760">
</picture>

The [README](../README.md#how-it-works) explains the rest of the app in pictures.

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
- What is missing after a balance check is worked out from the records each
  time and never stored, so later corrections cannot count anything twice.
- Money for a goal counts once, when it is set aside. What the goal then pays for
  takes nothing more from the month. A goal never pays more than it holds, and
  every store method that could break this checks it in its own transaction.
- What was settled for a later month before a balance check counts in that check
  (`MonthInput.ahead`), so a salary or a bill that comes early is never counted twice.
- Whatever is entered for the day of a balance check asks whether it was before the
  check, when the check found money missing, or too much for money that came in.
  Money for goals is asked about as well, but not when it only changes goals.
  Without that it would count twice. A bill that was paid after the check of the
  month after its own stays a bill, because only a bill tells that check that its
  money was still in hand.
- Money lent or borrowed is neither spending nor income. It changes what is left
  through `MonthSummary.lent`, and only when the move counts in that month. Moves
  with `countsInMonth` false say what is owed and change no month. Wherever a sum
  of a month or a year is shown, it has a line of its own, or the lines would not
  add up.
- Of a split bill only the user's own share is an expense. The parts of others are
  debt moves with its `entryId`. `LedgerStore` saves, moves, deletes and restores
  them in the same transaction, and they change only through the expense. A person
  is known by ID wherever there is a page of them, and by name only when typed: a
  file can bring in two with the same one. Whoever was taken out of the list comes
  back as soon as something is open with them.
- A shared receipt is read by `PictureReader` with ONNX Runtime and the small models of
  PP-OCRv6 in `android/app/src/main/assets/reader`. `readReceipt` in
  `lib/domain/payment_receipt.dart` finds out what the lines say, and is tested without a
  phone. Only a payment that is said to have gone through is added. What was paid with a
  credit card is offered and not added, because the bill of the card counts already. The
  number of the payment keeps the same receipt from being added twice.
- `SettingsStore.payeeBills` remembers which bill somebody who is paid belongs to. The next
  receipt then ticks that bill off, and is no expense beside it.
- An occasion or a loan only groups expenses and never changes what is left. What
  was spent on an occasion is worked out each time, after money back, and the link
  stands only on the expense. Its goal pays for a new expense by itself only until
  somebody chose who pays.
- The days of festivals are in `assets/festivals/festivals.json`, made by
  `python tool/festivals.py folder-of-event-counter` from the checked list of that app
  and never fetched. Run it again when that list has changed: it says what is new. Each
  date is official, expected, or only a month or a year, and `festivalDay` says so
  everywhere. `matchFestival` finds the festival of an occasion by its name in any
  language, or by `festivalLinks` in the settings when it was planned from the list, so
  that none is there twice. By its name alone it has to be near the festival, and words such as
  "Dev" or "Eve" make another day of it. `betterDate` only offers another day, and `nextOccasion`
  takes the right one for the next time.
- "Plan the same again" shows what was really paid (`lastTimeOf`). Without a last time no
  amount is suggested, ever.
- "Kept aside" is only said of money in the goal of an occasion (`keptForProvider`), and
  what one goal holds is shared out, never counted twice. "Keep aside" really sets it aside, so
  it counts like any other money for goals. Saving early ends with the month before the
  occasion (`savedBy`), and the amount a month comes from its budget, also when its goal
  is for more or for less.
- What is owed on a loan is worked out each time from the last figure of the bank,
  the EMI bills due since then, and extra payments (expenses with a `loanId`).
  `balanceAt` says when that figure was entered: something extra of the same day
  that was noted before is in it already. The bill of a loan comes every month, and
  `LedgerStore` refuses another rhythm as long as the loan is there. An extra
  payment never becomes a bill, because it would no longer lower the loan.
  `loan_plan.dart` only estimates.
- Dates of bills that are not monthly come from `BillRhythm`, always counted from
  the first due day. When a month is set up, such a bill is looked for in every
  series, not only in the month before.
- While a bill with a rhythm is not due, a row in `fixed_items` with `occurrence` 0
  keeps its name, amount and category. It is skipped and counts nowhere, so queries
  leave it out. It can also stand beside payments, when something was changed after
  the last one was settled, and then says how the bill goes on. Another rhythm
  changes only open payments. `RhythmChange` decides which.
- A bill that ended and goes on again gets its payments back, wherever its new end
  was chosen, but never in a month that is over.
- The planner in `goal_plan.dart` only suggests. A goal with a date can also have
  a monthly amount, which makes it ready early and never late. Limits only warn.
  Neither ever changes what is left to spend.
- Suggestions are worked out on the phone from what was entered, and never change
  an amount before a tap. `firstSuggestion` allows one question at a time on the
  Month screen, and the next one waits until the app is opened again. Past
  expenses are only in memory while a page needs them, so they go with the pages
  when the app is locked. A No is stored without any words of a note.
- A new expense is one line, such as "chai 20". `parseQuickLine` reads it, and it
  finds no amount rather than a wrong one: with two numbers that could both be it, the
  page asks. `lineCategoryProvider` gives the category, for which having chosen it once
  is enough, because it is shown before anything is saved. A new word is saved by the
  tap on its category. Without an amount nothing is ever saved.
- Number keys are the other way to add, and the only one to edit. The choice is
  `QuickEntry.hasKeys`. A note that a line would read as something else
  (`quickLineOf` gives null) gets them for this once.
- With number keys, the page for an expense only draws its amount again for a key. What it offers
  meanwhile stands in one row that never changes its height, comes 300 ms after
  the last key, and ignores taps for as long again.
- Reminders are shown while the app is locked, so their text is kept outside the
  encrypted database: in `reminders.json` on Android, and by iOS itself. By
  default it holds only how many bills are due and when. Anything more is the
  user's choice. While the data is not open, nothing about reminders changes.
- `home_widget.json` is there only while a widget shows amounts. What is bought often is in
  it only if the user wants that as well. `planHomeWidget`
  works out each day until the month ends, and an amount is shown only on its own
  date. When new ones cannot be kept, the old ones are taken back. While the data
  is not open, no amount on the widget changes. The choice to show amounts is left
  out of backups and outlives a restore.
- What is kept in view (`LiveSpending`) is started only by a tap, one at a time, on an
  occasion that is going on or up to two days ahead (`mayKeepInView`), or while
  shopping with a limit for now. `LiveKeeper` only changes or ends what is there, so a
  notification that was swiped away never comes back. The choice is in the settings
  (`live`), out of backups, and ends with a restore. Both have the time it was
  started as an ID, and `update` answers false once that one has ended.
- `live_spending.json` is there exactly as long as that notification. `LiveSpending.kt`
  ends both with the last day, also with the app closed, and puts the notification
  back only after a restart or an update of the app, when Android has taken it away.
  "Hide amounts" takes the amounts out of it at once. Unless the user allows more it is
  `VISIBILITY_SECRET`: many phones show what is only private on the lock screen.
- The last three expenses and the next cost of an occasion are in it, and in the file,
  only if the user turned that on for this one (`LiveChoice.hasDetails`). A choice that
  was stored before there was such a question counts as no. While amounts are hidden
  they are not read at all, and the picture and the colour are the same for everything.
- It has two looks. Where Android 16 may show it at the top of the screen, Android draws
  it: a `ProgressStyle` with our words, pictures and colours, because a view of our own or
  a coloured ground would keep it from there. Everywhere else it is the card of
  `LiveCard.kt`. Up to Android 11 that is a custom view without a style, and fills the
  whole notification. From Android 12 on the system puts a frame in its own colour around
  every custom view, with the sign of the app and its own buttons, so there it is a
  `DecoratedCustomViewStyle` and only the card within is coloured. `setColorized` would
  change that only for calls, media and services.
- Android 16 has no room for the last expenses beside a bar. Where the user wants them it
  gets a `BigTextStyle` with them and no bar, so nothing is in the file that is not shown.
- `LiveFit` measures every word of the card with the letters of the phone. A name may be
  cut, an amount never, nor that something from the widget is not counted yet
  (`waitingRest`, in place of what is left and of the bar): the words get smaller, and
  before that the bar goes. The bar is
  what is spent. When more was spent than planned, the one of Android 16 also shows where
  the budget ended.
- Its amounts come from `OccasionStore`, or for shopping from
  `LedgerStore.watchSpentSince`: expenses of today that were added since it began, less
  what came back. Its buttons go the way of `AddExpense` and say only what is wanted,
  and which occasion that is, the app looks up after the PIN.
- The widget adds expenses by itself (`QuickAdd.kt`): a usual one with one tap, or a line
  such as "petrol 500" in a small sheet, `quickAdd` in `main.dart`. That sheet runs apart
  from the app and never opens the database. It gets only the currency, the region, the
  look and the built-in categories, from `quick_add.json`, and knows only the words of
  `starter_words.dart`.
- What was added there waits in an inbox. Each one is a file of its own, encrypted with
  a Keystore key that is for nothing else, and its ID becomes the ID of the expense.
  The file only goes once the expense is saved, and `LedgerStore.addOnce` knows the ID
  if it comes again, so each counts exactly once. Each drawing of the widget brings the
  ID for the next tap, so two taps on the same drawing are one expense, however late
  Android delivers the second. An Undo that comes after the app has taken the expense
  leaves its ID behind, and the app takes the expense back. A key that does not come out
  is never replaced: new expenses get another one, and the old ones are only given up when
  they cannot be read in a second start of the app. Until then the widget says that its amount is without the new
  ones: it never works out an amount itself.
- The eleven smaller widgets (`WidgetKind`, `CardKind` on Android) follow the same rules.
  `widget_cards.dart` in `domain` works out what each says on each day, `state` puts it
  into words, and `widget_cards.json` keeps those words by day. It holds only what the
  widgets that are there need, and only while amounts are allowed. A day that is not in it
  says "Open Spendlight". Without the file they show dots and "Tap to see it". What
  "Quick add" offers is in `quick_add.json`: built-in categories, and which of them are used
  most only where amounts are allowed.
- "Paid" and "Got it" on a widget go through the same inbox. The first tap only asks
  (`Asking`), and an old "Yes" on the home screen asks again. The ID of a tick is worked out
  from what it is about and from the last one that was saved, so the same thing has the same
  ID however often it is tapped. `TickStore` saves it with the code of the pages, and
  remembers its ID in the same transaction. After a late Undo the latest answer holds:
  a new "Yes" with the same ID takes the Undo back. Where a page would ask on which side
  of a balance check it was (`isPaidAsked`, `isMoveAsked`), the button opens the app.
- What does not change with the month, such as a debt or a bill that is late, stays on its
  widget for 45 days. The next bill can be one of the month before.
- `CardViews` tells Android 12 and later what to draw for each size that the home screen
  names. Given more to choose from, Android takes the nearest in size and not the one that
  shows the most.
- A widget for a festival or trip shows the one that was chosen for it, or the next one.
  Its names are encrypted, so Android's page to choose is the app itself, after the PIN.
- Android's list of widgets speaks the language of the phone, so their names are in
  `widget_names.xml` as well, written by `tool/widget_names.py`. The pictures there come
  from `tool/widget_previews_test.dart` and `tool/widget_previews.py`.
- `MainActivity` never hands on the state that Android kept from an ended process.
  Flutter's view would be put back by a number that each process counts anew, and it is
  another one where the sheet was there first. The app then ran without any view.
- With an app lock, all of this goes through the app and its PIN unless the user allowed
  it. `QuickAdd.mayAdd` looks up the lock itself each time, so that a new one counts at
  once, and the permission ends with the lock that it was given for.
- Event Counter, another app of the same maker, always starts the conversation, and
  only on Android. `LinkProvider` is open to every app, so each call checks the
  package and the signing certificate of the caller, which Android names. A wish
  ("ask") is kept in memory for a minute, like that to add an expense, and followed
  after the PIN by `EventCounterKeeper`. Going out of sight does not end it, because
  the phone may show a page of its own to unlock with (`WaitingWish`). It only fills in a form, and the form gets
  the name from `askedFormsProvider`, not from its address. A half-typed
  expense it asked for is kept apart from the ordinary draft, which may wait below it,
  and is saved only with the button, whatever was chosen for adding expenses.
- `event_counter.json` is there only while dates are shared. `linkFile` decides what
  is in it, and without the second switch it has no amount and no part of a budget.
  "Hide amounts" takes the amounts away as well. A bill is kept
  with its next few days, so that it does not vanish when the app is not opened for
  a while. Whoever asks gets the first of them that has not passed. The choice to share stays out of backups and outlives a
  restore. It ends when Event Counter is certainly gone, so that sharing does not
  begin again by itself. Which occasion belongs to which event is in the settings (`eventLinks`)
  and in backups.
- The language is not in the database. `LanguageStore` keeps it in the phone's own
  setting for the app, or in a small file before Android 13. The app speaks English
  until another one is chosen, whatever the phone speaks, and only
  `appLocaleProvider` decides. The region comes from `deviceLocaleProvider`, never
  from the language. Android's own words are in English only, and the app hands
  over the others with `HomeWidget.speak`.
- Whom something is for is kept in `Members`, and an entry or a bill holds only the id.
  Null is everyone. Without members no page asks (`FamilyFaces` is not there). A tap
  counts more than the words, the words more than what the same note was for before
  (`memberFor`). What was for somebody who is removed is for everyone again.
- An expense that exists is an `ExpenseSlip`. Each change is saved by `_saveNow` and the page
  stays, also after Undo. Only a new expense has a Save button.
- The rows of Plan make up the whole pay. Whatever counts in `MonthSummary` needs one.
- Everything there is to do when a month starts is on one card, `StartCard`. The other
  questions about money wait until it is gone, unless only the due of a card is missing.
- Insights compares equal numbers of finished days and says nothing when a
  comparison would not be fair. It shows amounts, never scores.
- `year_review.dart` puts months together, and every amount still comes from
  `MonthSummary`. What one month carried to the next counts once. When a
  month of the last half year is corrected later, the Month screen asks again about
  what it left, month after month, until the current one is right. Years are compared
  only by months that are complete in both and have the bills of every month in both
  or in neither. A month with a yearly bill is left out when that bill came in
  another month of the other year that is not compared. A price that went up needs
  to be seen twice, unless the bill comes once a year.
- `OffScreen` draws widgets for paper, apart from the page and without providers, in
  light colours and at the usual text size. `PdfWriter` puts one picture on each A4
  page, with its words as alternative text.
- Colours that are chosen have no lightness. `paletteFor` works it out, so that
  no choice can make anything unreadable. Yellow only ever means money that is
  available. An accent marks what can be pressed or is chosen, and the header
  takes its hue.
- On the page for an expense, what it is for, who pays and who shares it stand below
  each other only while there is one of them. Two or three stand in one row that
  scrolls to the side, or the categories would be pushed out of sight.
- About money the Month screen asks one thing at a time: what the last month left,
  then a balance check, then covering what was overspent, then a missing backup.
- The look is that of a wallet: coloured cards with fine lines (`MoneyCard`), white
  cards with a soft shadow, and Poppins as the font. Icons for things people know, such
  as a category or a bill, are pictures from Fluent Emoji in `assets/icons3d`, shown by
  `IconPicture` and `IconTile`. Arrows and other signs are outlines from Phosphor in
  `lib/ui/icons.dart`. Never draw one by hand.
- Whatever stands on a coloured card is in `HeroColours` and takes its colours from
  there, never from the page. `MoneyCard` does that by itself, and `HeroPage` puts the
  first card of every page into one. The accent is only ever the ground of a button.
  Words in its colour take `Palette.link`.
- The bar has Month first and More last, and up to two pages between them. What has no
  place there stands on a tile on More, above the settings.
- The settings are arranged as in Event Counter: the backup, tiles, what belongs to this
  app, then "Privacy and data", and last "Updates" and "About". What means the same has
  the same words in both.
- What is opened from the sum behind "Left to spend" lies on top of it, so that it is
  there again afterwards. A question with a few short answers is answered where it
  stands, without a sheet of its own.
- On the page for an expense the keys fold away once somebody looks for a category, and
  a tap on the amount brings them back.
- The reminder of a missing Google backup comes once, a week after the start, and any
  answer ends it for good. It is only there in a build that has the backup.
- `MonthScreen` keeps the last month on the page while the next one is read, but
  nothing on it can be pressed meanwhile. A suggestion never appears under a
  finger, and ignores taps for a moment after it came.
- What a shared widget looks like is drawn by `flutter test tool/gallery_test.dart`
  to `build/gallery`, in dark and light, and every page by
  `flutter test tool/preview_test.dart` to `build/previews`. Look there after a
  change in the look. See [testing.md](testing.md).
- Sentences are wrapped in `Balanced`, so that no word is left alone on the last
  line. Names and amounts are not. Icons beside words grow with large text by
  `iconSizeBeside`.
- How the app is arranged is read forgivingly: what is unknown or damaged is left
  out. What money is counted by, such as the calendar, is read strictly.
- Dates and times are only written in `lib/ui/dates.dart`. They follow the region
  of the phone, with the day before the month wherever a region is not listed.
- Digits are always 0 to 9. Lines are higher in languages other than English
  (`TextStyles.isTall`), so sizes are changed with `TextStyles.sized`.
- What stands before the app itself is a `LampPage`: the lock, and
  data that cannot be opened. It is coloured, with fine waves (`WaveGround`), like a
  card as large as the page. The welcome and the question about the lock are a
  `RoomSheet`: the same ground, and below it a sheet. `OpeningLight` keeps
  that room in front until a page is ready, and `PrivacyCover` shows it while
  something else is in front of the app. The bar of its sign is the only yellow
  that is not money.
- Pages, and what they hold, only go when a frame is drawn, and a phone asks for
  none while the app is out of sight. So the app draws one itself when it locks
  there. The database is closed at once in any case.
- Pages scroll on beneath the bar, so each one ends with `roomBelow(context)`
  free. Pages open as an `AppPage` and sheets as a `SheetPage`, which only fade
  when the phone asks for less movement.
- Pages of the bar live under `/tab/`. Only the bar opens those. Everything else
  links to the plain path, which has a back button.
- A backup is rebuilt in full, in memory, before anything on the phone changes. What
  a restore can be undone with is read in the same transaction that replaces it, or
  something added while the page was open would be lost.
- What was read before everything is erased stays in memory until the new database is
  open. `mayTellPhoneProvider` keeps it away from reminders, the widget and what is
  kept in view, which are outside the encrypted database.
- What a page of money needs is watched with `reloading`. When a read fails, it
  waits for the next change or for "Try again", and what was read before stays on
  the page.
- The path of a page outlives the page while the app is locked, and is told to the
  phone. So it holds IDs, never names or amounts.
- A bill that is typed while a month is set up waits in `typedBillsProvider` and is
  saved with the month. Saved at once, it would stop the app from asking for the
  other bills. When the app goes away the page keeps these bills in the settings,
  encrypted, because a lock closes it. The first questions do the same with
  everything but the PIN, until they are done.
- "Continue with Google" on the welcome gets a backup back. Where there is none yet, the
  page for the backup opens after the questions (`backupWishProvider`), because only
  then is there something to keep. The lock is the last question, with fingerprint and
  PIN switched on. There is no lock without a PIN.
- A backup opens with a PIN or a password. Every step that changes that is in
  `cloud_pin.dart` and follows [cloud.md](cloud.md#when-it-goes-wrong): a PIN is only
  called wrong when that is certain, and what is needed to check a new one waits in the
  key vault, also when the app is closed. `CloudGuard` holds what others did about it,
  and the Month screen says so.
- Why a sheet could not save stands in the `problem` of `SheetBody`, right above
  its button, and `isComplete` brings the first wrong field into sight.
- Only `lib/data/backup/cloud` and `lib/data/updates` may use the internet. See
  [cloud.md](cloud.md) for the first.
- Nothing is asked about updates before the user said yes or tapped "Check now".
  `UpdateFeed` first reads `updates.json`, which lies beside the updates, and only
  without it GitHub's own list. That one answers 60 times an hour for one internet
  address, which is too little where a mobile network shares it among many phones.
  Every address is checked by `UpdateSource` before it is connected to, also
  after a redirect. `UpdatesNotifier` outlives a lock, so it holds only what
  everybody can read at GitHub. A file is offered to Android only when its size
  and checksum are right, and Android's side checks its key and hash once more.
  A yes to Android's question ends the app with whatever is being typed elsewhere.
- Restoring a backup never replaces an answer about updates that was given on this
  phone. See `BackupStore`.
- Android's question before an update comes up only over the large card about it or
  the page about updates. The large card comes by itself once for each version,
  right after the app was opened on the Month page and before anything was touched
  (`UpdateMoment`, `updateGreetingProvider`). A question about money holds it back,
  a suggestion does not. After an update it tells once what is new, from the notes
  that were remembered, without a connection.
- The small card about updates stands where decisions about money do, and only while
  there are none. `SuggestionPlace` keeps it away from fingers as well.
- Notes of a release come from outside. `ReleaseNotes` takes only plain words from
  them, and the one link beside them is made by the app.
- An update replaces only the app. Nothing closes or touches the database for it.

## Together with Event Counter

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="images/diagrams/link-dark.svg">
  <img src="images/diagrams/link-light.svg" alt="A tap on Plan the money for a trip in Event Counter hands over its name and day through one door that checks who is asking. Spendlight asks for its PIN and opens a form that is filled in, and nothing is saved until you tap Save. The other way, Event Counter sees the dates of bills, loans and goals only if you switch that on, such as the rent in 3 days, and amounts only with a second switch. Both apps are on your phone, without a server." width="760">
</picture>

| Asked | Answer |
|---|---|
| `hello` | The version of the link, and whether dates and amounts are shared |
| `ask` | Whether the wish was understood. It is only remembered |
| `dates` | What is shared, from the file. Nothing when sharing is off |

`EventCounterLink.kt` holds Android's side, `lib/domain/event_link.dart` the rules and
`lib/state/event_counter.dart` what joins them. Both apps have to agree on a change.
Readers leave out what they do not know, so a new field breaks nothing.

## Changing the tables

1. Change `lib/data/db/tables.dart` and add an upgrade step in
   `app_database.dart`, with the new version number.
2. Run `dart run build_runner build`.
3. Run `flutter test tool/dump_schema_test.dart`. It keeps the new layout for
   backups and for upgrade tests. Never edit the layout of a published version.
4. Add the column to the CSV file in `csv_store.dart` as well, unless its page says
   that it is left out. The test with a household that has everything compares all
   columns.

## Adding a language

Add `app_xx.arb` and run `python tool/list_languages.py`, which tells Android and
iOS. Its name goes in `languageNames`, its region in `dateRegions` and its script in
`lib/ui/scripts.dart`. Fonts are cut with `tool/cut_indian.py`, which also compares
the texts with the full font (`--compare`). Only the font of the chosen language is
named in a style, because the text engine reads every font that a style names. In Hindi and most Indian
languages zero counts like one, so every plural needs its own `=0`. A typed name
stands after a colon or in quotes, because nouns change before the words that
follow them. Word lists are written without the dot below and looked up with
`plainLetters`.
