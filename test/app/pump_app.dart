import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendlight/features/entry/expense_slip.dart';
import 'package:spendlight/app/app.dart';
import 'package:spendlight/data/backup/cloud/cloud_config.dart';
import 'package:spendlight/data/backup/cloud/google_account.dart';
import 'package:spendlight/data/backup/sealed_box.dart';

import 'package:spendlight/data/db/app_database.dart';
import 'package:spendlight/data/db/database_home.dart';
import 'package:spendlight/data/event_counter/event_counter.dart';
import 'package:spendlight/data/files/file_exchange.dart';
import 'package:spendlight/data/home_widget/home_widget.dart';
import 'package:spendlight/data/language_store.dart';
import 'package:spendlight/data/live/live_spending.dart';
import 'package:spendlight/data/quick/quick_add.dart';
import 'package:spendlight/data/reminders/reminder_scheduler.dart';
import 'package:spendlight/data/security/app_lock.dart';
import 'package:spendlight/data/security/device_auth.dart';
import 'package:spendlight/data/security/key_vault.dart';
import 'package:spendlight/data/security/steady_clock.dart';
import 'package:spendlight/data/stores/settings_store.dart';
import 'package:spendlight/data/updates/installer.dart';
import 'package:spendlight/data/updates/update_download.dart';
import 'package:spendlight/data/updates/update_feed.dart';
import 'package:spendlight/domain/calendar.dart';
import 'package:spendlight/domain/quick_entry.dart';
import 'package:spendlight/domain/widget_cards.dart';
import 'package:spendlight/features/entry/category_grid.dart';
import 'package:spendlight/features/entry/amount_head.dart';
import 'package:spendlight/features/entry/entry_sheet.dart';
import 'package:spendlight/state/cloud.dart';
import 'package:spendlight/state/event_counter.dart';
import 'package:spendlight/state/files.dart';
import 'package:spendlight/state/home_widget.dart';
import 'package:spendlight/state/language.dart';
import 'package:spendlight/state/live_spending.dart';

import 'package:spendlight/state/lock.dart';
import 'package:spendlight/state/providers.dart';
import 'package:spendlight/state/quick_add.dart';
import 'package:spendlight/state/updates.dart';
import 'package:spendlight/ui/icons.dart';
import 'package:spendlight/ui/keypad.dart';
import 'package:spendlight/ui/big_amount.dart';
import 'package:spendlight/ui/lamp.dart';
import 'package:spendlight/ui/nav_bar.dart';

import '../data/memory_key_vault.dart';
import '../data/updates/fake_github.dart';
import 'readable_text.dart';

/// Day 12 of a 30-day month, as in the plan's example.
final testToday = Day(2027, 4, 12);

AppDatabase memoryDatabase() => AppDatabase(
  DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true),
);

class FakeOpen extends OpenResultNotifier {
  FakeOpen(this.result);

  OpenResult result;

  /// As when the app locks itself.
  void showLocked() => state = const AsyncData(DatabaseLocked());

  int freshStarts = 0;
  int erasures = 0;

  @override
  Future<OpenResult> build() async {
    final isLocked = await ref.watch(
      lockProvider.selectAsync((lock) => lock.isLocked),
    );
    return isLocked ? const DatabaseLocked() : result;
  }

  @override
  Future<void> startFresh() async {
    freshStarts++;
    result = await openedDatabase();
    state = AsyncData(result);
  }

  @override
  Future<void> eraseEverything() async {
    erasures++;
    result = DatabaseOpened(memoryDatabase(), isNew: true);
    await ref.read(keyVaultProvider).reset();
    ref
      ..invalidate(lockProvider)
      ..invalidateSelf();
  }
}

/// A database whose first-run questions are done, unless [isSetUp] is false.
Future<DatabaseOpened> openedDatabase({
  AppDatabase? database,
  bool isSetUp = true,
}) async {
  final db = database ?? memoryDatabase();
  if (isSetUp) await SettingsStore(db).markSetUp();
  return DatabaseOpened(db, isNew: false);
}

class FakeHome implements DatabaseHome {
  @override
  Future<bool> hasDatabase() async => true;

  @override
  Object? noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// Opens [first], and after it was erased, which takes a while, an empty one.
class ErasingHome extends FakeHome {
  ErasingHome(this.first);

  final AppDatabase first;
  var isErased = false;

  @override
  Future<OpenResult> open() async => isErased
      ? DatabaseOpened(memoryDatabase(), isNew: true)
      : DatabaseOpened(first, isNew: false);

  @override
  Future<void> eraseEverything() async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    isErased = true;
  }
}

class FakeDevice implements DeviceAuth {
  bool biometrics = false;
  bool screenLock = true;
  DeviceAuthResult answer = DeviceAuthResult.cancelled;
  final asked = <bool>[];

  @override
  Future<bool> hasBiometrics() async => biometrics;

  @override
  Future<bool> hasScreenLock() async => screenLock;

  @override
  Future<DeviceAuthResult> ask(
    String reason, {
    required bool biometricOnly,
    required DeviceAuthWords words,
    bool staysOnLeaving = true,
  }) async {
    asked.add(biometricOnly);
    return answer;
  }
}

/// Keeps saved files in memory and offers [next] when one is chosen.
class FakeFiles implements FileExchange {
  final saved = <String, Uint8List>{};
  ({String name, Uint8List bytes})? next;

  @override
  Future<bool> save(String name, Uint8List bytes, String mimeType) async {
    saved[name] = bytes;
    return true;
  }

  @override
  Future<({String name, Uint8List bytes})?> pick() async => next;

  int cleaned = 0;

  @override
  Future<void> clean() async => cleaned++;
}

/// Google's page, on which [next] is chosen.
class FakeGoogleAccount implements GoogleAccount {
  FakeGoogleAccount([this.next = 'anu']);

  String? next;
  int forgotten = 0;

  /// Runs while the page is open.
  Future<void> Function()? whileOpen;

  @override
  Future<String?> choose() async {
    await whileOpen?.call();
    return next;
  }

  @override
  Future<void> forget() async => forgotten++;
}

/// A phone that remembers what it was asked to remind of.
class FakeReminders implements ReminderScheduler {
  bool allowed = true;
  bool stopped = false;

  /// Null until something was planned, or after it was cleared.
  List<ReminderNote>? notes;
  int? minuteOfDay;
  int replaced = 0;
  int cleared = 0;
  int asked = 0;
  int tested = 0;
  String? tap;
  void Function()? _onTap;

  void tapNow(String open) {
    tap = open;
    _onTap?.call();
  }

  @override
  set onTap(void Function()? callback) => _onTap = callback;

  @override
  Future<ReminderStatus> status() async => (allowed: allowed, stopped: stopped);

  @override
  Future<void> ask() async => asked++;

  @override
  Future<void> replace(
    List<ReminderNote> notes, {
    required int minuteOfDay,
    required String channel,
    required String hidden,
  }) async {
    this.notes = notes;
    this.minuteOfDay = minuteOfDay;
    replaced++;
  }

  @override
  Future<void> clear() async {
    notes = null;
    cleared++;
  }

  @override
  Future<void> test({
    required String title,
    required String text,
    required String channel,
  }) async => tested++;

  @override
  Future<void> openSettings({bool ofApp = false}) async {}

  @override
  Future<String?> takeTap() async {
    final result = tap;
    tap = null;
    return result;
  }
}

/// A phone that remembers what its widget may say.
class FakeHomeWidget implements HomeWidget {
  bool isUsed = false;
  bool canAdd = true;
  AskedPage? asked;

  /// Null until something was handed over, or after it was taken back.
  List<HomeWidgetNote>? notes;
  List<HomeWidgetUsual> usual = const [];
  String? later;
  int replaced = 0;
  int cleared = 0;
  int added = 0;

  /// What Android writes by itself, once it was told.
  ({String add, String hidden})? words;
  String? addedWhat;

  /// As on a full phone. What the home screen shows then stays as it was.
  bool isFull = false;
  void Function()? _onAsked;
  void Function()? _onChanged;

  /// As with a tap on the plus, or on a button of the live notification.
  void askNow([AskedPage page = AskedPage.add]) {
    asked = page;
    _onAsked?.call();
  }

  /// The first widget was added, or the last one removed.
  void change({required bool isUsed}) {
    this.isUsed = isUsed;
    if (!isUsed) notes = null;
    _onChanged?.call();
  }

  @override
  void listen({
    required void Function() onAsked,
    required void Function() onChanged,
  }) {
    _onAsked = onAsked;
    _onChanged = onChanged;
  }

  @override
  Future<HomeWidgetStatus> status() async => (
    isUsed: isUsed,
    canAdd: canAdd,
    kinds: {...kinds},
    occasions: {...occasions},
  );

  /// The smaller widgets that are there, and which occasion each one for an
  /// occasion shows.
  Set<WidgetKind> kinds = {};
  Map<int, String> occasions = {};

  /// What they may say, or null.
  Map<String, Object?>? cards;
  int cardsReplaced = 0;
  int cardsCleared = 0;
  Map<String, String> cardWords = const {};
  final addedCards = <(WidgetKind, String?)>[];
  AskedCard? askedCard;

  /// Some were added or removed.
  void changeCards(
    Set<WidgetKind> kinds, {
    Map<int, String> occasions = const {},
  }) {
    this.kinds = kinds;
    this.occasions = occasions;
    if (kinds.isEmpty) cards = null;
    _onChanged?.call();
  }

  /// What the widget [key] says on [day], or null for "Open Spendlight".
  Map<String, Object?>? cardOn(String key, String day) {
    final spans = (cards?['cards'] as Map<String, Object?>?)?[key];
    for (final span in (spans as List<Object?>? ?? const [])) {
      if (span
          case {
            'from': final String from,
            'until': final String until,
            'card': final Map<String, Object?> card,
          }
          when from.compareTo(day) <= 0 && until.compareTo(day) >= 0) {
        return card;
      }
    }
    return null;
  }

  @override
  Future<void> replaceCards(String cards) async {
    cardsReplaced++;
    if (isFull) throw StateError('The phone is full');
    if (kinds.isNotEmpty) {
      this.cards = jsonDecode(cards) as Map<String, Object?>;
    }
  }

  @override
  Future<void> clearCards() async {
    cards = null;
    cardsCleared++;
  }

  @override
  Future<void> speakCards(Map<String, String> words) async => cardWords = words;

  @override
  Future<void> addCard(WidgetKind kind, {String? occasion}) async =>
      addedCards.add((kind, occasion));

  @override
  Future<void> chooseOccasion(int widget, String? occasion) async =>
      occasions = {...occasions, widget: occasion ?? ''};

  @override
  Future<AskedCard?> takeCard() async => askedCard;

  /// As with a tap on one of them.
  void openCard(WidgetKind kind, [String? about]) {
    askedCard = (kind: kind, about: about);
    askNow(AskedPage.openCard);
  }

  @override
  Future<void> replace(
    List<HomeWidgetNote> notes, {
    required String later,
    List<HomeWidgetUsual> usual = const [],
  }) async {
    replaced++;
    if (!isUsed) return;
    if (isFull) throw StateError('The phone is full');
    this.notes = notes;
    this.usual = usual;
    this.later = later;
  }

  @override
  Future<void> clear() async {
    notes = null;
    usual = const [];
    cleared++;
  }

  @override
  Future<void> speak({
    required String add,
    required String hidden,
    required String open,
    required String undo,
    required String added,
    required String addedWhat,
    required String waiting,
  }) async {
    words = (add: add, hidden: hidden);
    this.addedWhat = addedWhat;
  }

  @override
  Future<void> add() async => added++;

  @override
  Future<AskedPage?> takeAsked() async {
    final result = asked;
    asked = null;
    return result;
  }
}

/// A phone whose widget can add by itself, and what waits in its inbox.
class FakeQuickAdd implements QuickAdd {
  /// Null while everything goes through the app.
  QuickSettings? settings;
  int allowed = 0;

  /// In the inbox, by ID. Null for one that cannot be read.
  final inbox = <String, FromHome?>{};
  QuickEntry? held;

  /// As when the phone stops the app right after something was saved.
  bool forgetsDone = false;

  @override
  Future<void> allow(QuickSettings settings) async {
    this.settings = settings;
    allowed++;
  }

  @override
  Future<void> forbid() async => settings = null;

  @override
  Future<void> erase() async {
    settings = null;
    inbox.clear();
  }

  @override
  Future<List<Waiting>> take() async => [
    for (final MapEntry(:key, :value) in inbox.entries) (id: key, entry: value),
  ];

  /// Those that the app had before.
  final knownIds = <String>[];

  /// The IDs of some that cannot be finished.
  final failing = <String>{};

  @override
  Future<void> done(List<String> ids, {bool known = false}) async {
    if (known) knownIds.addAll(ids);
    if (ids.any(failing.contains)) throw StateError('No storage');
    if (!forgetsDone) ids.forEach(inbox.remove);
  }

  /// Undone on the widget after the app had taken them.
  final undoneIds = <String>[];
  void Function()? _onUndone;

  /// The phone says that something came in, as after a shared receipt.
  void tell() => _onUndone?.call();

  /// As with a late tap on Undo.
  void undoLate(String id) {
    undoneIds.add(id);
    _onUndone?.call();
  }

  @override
  Future<List<String>> undone() async => [...undoneIds];

  @override
  Future<void> forgetUndone(List<String> ids) async =>
      undoneIds.removeWhere(ids.contains);

  @override
  void listen(void Function() onUndone) => _onUndone = onUndone;

  @override
  Future<QuickEntry?> takeHeld() async {
    final entry = held;
    held = null;
    return entry;
  }
}

/// A phone with a place for what is kept in view.
class FakeLiveSpending implements LiveSpending {
  /// False while its notifications are blocked.
  bool isAllowed = true;

  /// As on a full phone.
  bool isFull = false;

  /// Null while there is nothing on the screen.
  LiveNote? note;
  int started = 0;
  int updated = 0;
  int ended = 0;
  void Function()? _onEnded;

  /// As with a swipe or "End". The app hears of it only while it runs.
  void endOutside({bool isHeard = true}) {
    note = null;
    if (isHeard) _onEnded?.call();
  }

  @override
  void listen(void Function() onEnded) => _onEnded = onEnded;

  @override
  Future<bool> start(LiveNote note) async {
    if (!isAllowed) return false;
    started++;
    this.note = note;
    return true;
  }

  @override
  Future<bool> update(LiveNote note) async {
    if (this.note?.id != note.id) return false;
    if (isFull) throw StateError('The phone is full');
    updated++;
    this.note = note;
    return true;
  }

  @override
  Future<void> end() async {
    ended++;
    note = null;
  }
}

/// Event Counter on the same phone, and what it may see.
class FakeEventCounter implements EventCounter {
  FakeEventCounter({this.isThere = true});

  bool isThere;

  /// As when Android gives no answer.
  bool isUnsure = false;

  /// Null while nothing is shared.
  Map<String, Object?>? file;
  int shared = 0;
  int cleared = 0;

  /// As on a full phone.
  bool isFull = false;
  Map<String, String>? _wish;
  void Function()? _onAsked;

  /// Asks before the app has started, or [now] while it is running.
  void ask(Map<String, String> wish, {bool now = true}) {
    _wish = wish;
    if (now) _onAsked?.call();
  }

  @override
  void listen(void Function() onAsked) => _onAsked = onAsked;

  @override
  Future<bool> isInstalled() async =>
      isUnsure ? throw StateError('Nobody knows') : isThere;

  @override
  Future<void> share(Map<String, Object?> file) async {
    if (isFull) throw StateError('The phone is full');
    shared++;
    this.file = file;
  }

  @override
  Future<void> clear() async {
    cleared++;
    file = null;
  }

  @override
  Future<Map<String, String>?> takeWish() async {
    final wish = _wish;
    _wish = null;
    return wish;
  }
}

/// Remembers the language, as a phone does.
class FakeLanguage implements LanguageStore {
  FakeLanguage([this.chosen]);

  String? chosen;

  @override
  Future<String?> read() async => chosen;

  @override
  Future<void> write(String? language) async => chosen = language;
}

/// The real rules with a hash that is quick enough for tests.
AppLock quickLock(KeyVault vault) => AppLock(
  vault,
  hasher: (pin, salt) async => utf8.encode('$pin$salt'),
  clock: () async =>
      (elapsed: DateTime.now().millisecondsSinceEpoch, boot: 'test'),
);

class FixedToday extends TodayNotifier {
  @override
  Day build() => testToday;

  /// As when midnight has passed.
  set day(Day day) => state = day;
}

Future<FakeOpen> pumpApp(
  WidgetTester tester,
  OpenResult result, {
  double textScale = 1,
  Brightness brightness = Brightness.light,
  Locale locale = const Locale('en', 'IN'),
  LanguageStore? language,
  List<Locale>? phoneLocales,
  KeyVault? vault,
  FakeDevice? device,
  bool isSetUp = true,
  FileExchange? files,
  Directory? safetyFolder,
  FakeReminders? reminders,
  FakeHomeWidget? homeWidget,
  FakeEventCounter? eventCounter,
  FakeLiveSpending? live,
  FakeQuickAdd? quick,
  CloudConfig? cloud,
  FakeGoogleAccount? account,
  SteadyClock? steadyClock,
  DateTime Function()? clock,
  UpdateInstaller? installer,
  UpdateFeed? updateFeed,
  UpdateDownload? updateDownload,
  DatabaseHome? home,
  Size size = const Size(1080, 2400),
  bool startsMonths = false,
}) async {
  tester.platformDispatcher
    ..textScaleFactorTestValue = textScale
    ..platformBrightnessTestValue = brightness;
  addTearDown(tester.platformDispatcher.clearAllTestValues);
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 2.625;
  addTearDown(tester.view.reset);

  if (result is DatabaseOpened && isSetUp) {
    await SettingsStore(result.database).markSetUp();
  }
  if (!startsMonths) {
    // Most tests set up a month with the page for it.
    if (result is DatabaseOpened) {
      await SettingsStore(result.database).changeMonthStarts(
        (now) => (isAuto: false, begun: now.begun, undone: now.undone),
      );
    }
  }
  final secrets = vault ?? MemoryKeyVault();
  final open = FakeOpen(result);
  await tester.pumpWidget(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [
        // With a home of its own, a test opens and erases like the app does.
        if (home == null) openResultProvider.overrideWith(() => open),
        databaseHomeProvider.overrideWith((ref) async => home ?? FakeHome()),
        keyVaultProvider.overrideWithValue(secrets),
        appLockProvider.overrideWithValue(quickLock(secrets)),
        deviceAuthProvider.overrideWithValue(device ?? FakeDevice()),
        reminderSchedulerProvider.overrideWithValue(
          reminders ?? FakeReminders(),
        ),
        homeWidgetProvider.overrideWithValue(homeWidget),
        eventCounterProvider.overrideWithValue(eventCounter),
        liveSpendingProvider.overrideWithValue(live),
        quickAddProvider.overrideWithValue(quick),
        if (files != null) fileExchangeProvider.overrideWithValue(files),
        safetyFolderProvider.overrideWith(
          (ref) async => safetyFolder ?? Directory('build/no-such-folder'),
        ),
        passwordCostProvider.overrideWithValue(
          const PasswordCost(memoryKib: 64, passes: 1),
        ),
        if (steadyClock != null)
          steadyClockProvider.overrideWithValue(steadyClock),
        cloudConfigProvider.overrideWithValue(cloud),
        googleAccountProvider.overrideWithValue(
          cloud == null ? null : account ?? FakeGoogleAccount(),
        ),
        // No test of a page may ask anything of the internet.
        updateConnectionProvider.overrideWithValue(noConnection),
        updateInstallerProvider.overrideWithValue(installer),
        if (updateFeed != null)
          updateFeedProvider.overrideWithValue(updateFeed),
        if (updateDownload != null)
          updateDownloadProvider.overrideWithValue(updateDownload),
        todayProvider.overrideWith(FixedToday.new),
        if (clock != null) clockProvider.overrideWithValue(clock),
        deviceLocaleProvider.overrideWithValue(locale),
        phoneLocalesProvider.overrideWithValue(phoneLocales ?? [locale]),
        languageStoreProvider.overrideWithValue(language ?? FakeLanguage()),
      ],
      child: const SpendlightApp(),
    ),
  );
  await tester.pumpAndSettle();
  return open;
}

/// The amount under the lamp of the Month screen. The short form of the lamp has
/// it too, and other parts of the page may show the same amount.
Finder findLeft(String amount) => find.descendant(
  of: find.descendant(of: find.byType(Lamp), matching: find.byType(BigAmount)),
  matching: find.text(amount),
);

/// Taps a button on a tile of "Coming up", which may first have to be scrolled
/// into sight sideways.
Future<void> tapTile(WidgetTester tester, Finder button) async {
  // In the middle, clear of the title above and the bar below.
  await Scrollable.ensureVisible(tester.element(button), alignment: 0.5);
  await tester.pumpAndSettle();
  await tester.tap(button);
}

/// Saves what was typed on the page for an expense as the app does by default:
/// a tap chooses the [category], and the button saves.
Future<void> saveAs(WidgetTester tester, String category) async {
  final choice = find.descendant(
    of: find.byType(CategoryGrid),
    matching: find.text(category),
  );
  await tester.ensureVisible(choice);
  await tester.pumpAndSettle();
  await tester.tap(choice);
  await tester.pumpAndSettle();
  await tester.tap(
    find.descendant(of: find.byType(EntrySheet), matching: find.text('Save')),
  );
  await tester.pumpAndSettle();
}

/// Turns the button off, so that a tap on a category saves.
Future<void> saveWithOneTap(AppDatabase db) =>
    SettingsStore(db)
        .changeQuickEntry((now) => now.change(hasSaveButton: false));

/// Number keys instead of one line, for a new expense.
Future<void> numberKeys(AppDatabase db) =>
    SettingsStore(db).changeQuickEntry((now) => now.change(hasKeys: true));

/// Brings the keys back on the page for an expense, by a tap on the amount.
/// Gives the expense on the page another amount, which is saved at once.
Future<void> changeAmount(WidgetTester tester, String amount) async {
  await tester.tap(
    find.descendant(
      of: find.byType(ExpenseSlip),
      matching: find.byType(BigAmount),
    ),
  );
  await tester.pumpAndSettle();
  await tester.enterText(find.byType(TextFormField).last, amount);
  await tester.tap(find.text('Save').last);
  await tester.pumpAndSettle();
}

/// Taps a fact of the expense on the page, such as its category.
Future<void> tapFact(WidgetTester tester, String label) async {
  await tester.tap(
    find.descendant(of: find.byType(ExpenseSlip), matching: find.text(label)),
  );
  await tester.pumpAndSettle();
}

Future<void> showKeys(WidgetTester tester) async {
  if (find.byType(Keypad).hitTestable().evaluate().isNotEmpty) return;
  await tester.tap(find.byType(AmountHead));
  await tester.pumpAndSettle();
}

/// Opens the settings from a page of the bar, in any language. What has no place
/// in the bar is there as well.
Future<void> openMore(WidgetTester tester) async {
  await tester.tap(
    find
        .byWidgetPredicate(
          (widget) => widget is LineIcon && widget.icon == AppIcon.sliders,
        )
        .hitTestable()
        .first,
  );
  await tester.pumpAndSettle();
}

/// Back to the first page of the bar, also from the settings.
Future<void> openMonth(WidgetTester tester) async {
  while (_barPictures.hitTestable().evaluate().isEmpty) {
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
  }
  await tester.tap(_barPictures.first);
  await tester.pumpAndSettle();
}

Finder get _barPictures => find.descendant(
  of: find.byType(NavBar),
  matching: find.byType(IconPicture),
);

/// The third picture of the usual bar.
Future<void> openInsights(WidgetTester tester) async {
  await tester.tap(_barPictures.at(2));
  await tester.pumpAndSettle();
}

Future<void> expectAccessible(WidgetTester tester) async {
  await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
  await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
  await expectLater(tester, meetsGuideline(const ReadableText()));
}

/// Sends the app to the background.
void leaveApp(WidgetTester tester) {
  for (final state in [
    AppLifecycleState.inactive,
    AppLifecycleState.hidden,
    AppLifecycleState.paused,
  ]) {
    tester.binding.handleAppLifecycleStateChanged(state);
  }
}

void returnToApp(WidgetTester tester) {
  for (final state in [
    AppLifecycleState.hidden,
    AppLifecycleState.inactive,
    AppLifecycleState.resumed,
  ]) {
    tester.binding.handleAppLifecycleStateChanged(state);
  }
}

Future<void> typePin(WidgetTester tester, String pin) async {
  for (final digit in pin.split('')) {
    await tester.tap(find.widgetWithText(InkWell, digit));
    await tester.pump();
  }
  await tester.pumpAndSettle();
}

/// Scrolls until [finder] can be tapped, up or down, then taps it.
Future<void> reachAndTap(WidgetTester tester, Finder finder) async {
  await reach(tester, finder);
  await tester.tap(finder.hitTestable().last);
  await tester.pumpAndSettle();
}

/// Only scrolls there.
Future<void> reach(WidgetTester tester, Finder finder) async {
  final list = find.byType(Scrollable).hitTestable().first;
  bool isInSight() {
    try {
      return finder.hitTestable().evaluate().isNotEmpty;
    } on StateError {
      // The first of something a list has not built yet.
      return false;
    }
  }

  for (final step in [-200.0, 200.0]) {
    for (var i = 0; i < 30 && !isInSight(); i++) {
      await tester.drag(list, Offset(0, step), warnIfMissed: false);
      await tester.pumpAndSettle();
    }
  }
  // In a row that scrolls to the side.
  if (!isInSight()) {
    await tester.ensureVisible(finder.last);
    await tester.pumpAndSettle();
  }
}

/// Lets work on other isolates and real files finish, which a test otherwise
/// never waits for.
Future<void> settleForReal(WidgetTester tester, bool Function() isDone) async {
  for (var i = 0; i < 200 && !isDone(); i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump(const Duration(milliseconds: 20));
  }
  await tester.pumpAndSettle();
}

/// Waits for [work] while the test's clock keeps moving, which reading a stream
/// needs.
Future<T> whilePumping<T>(WidgetTester tester, Future<T> work) async {
  (T,)? result;
  Object? problem;
  unawaited(
    work.then((value) => result = (value,), onError: (Object e) => problem = e),
  );
  for (var i = 0; i < 2000 && result == null && problem == null; i++) {
    await tester.pump(const Duration(milliseconds: 5));
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
  }
  if (problem case final error?) throw error;
  return result!.$1;
}
