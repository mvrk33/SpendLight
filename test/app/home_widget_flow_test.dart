import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendlight/data/backup/backup_store.dart';
import 'package:spendlight/data/db/app_database.dart';
import 'package:spendlight/data/db/database_home.dart';
import 'package:spendlight/data/home_widget/home_widget.dart';
import 'package:spendlight/data/security/app_lock.dart';
import 'package:spendlight/data/stores/ledger_store.dart';
import 'package:spendlight/data/stores/settings_store.dart';
import 'package:spendlight/domain/calendar.dart';
import 'package:spendlight/domain/reminder_plan.dart';
import 'package:spendlight/features/entry/entry_sheet.dart';
import 'package:spendlight/features/lock/lock_screen.dart';
import 'package:spendlight/features/month/month_screen.dart';
import 'package:spendlight/features/setup/setup_screen.dart';
import 'package:spendlight/l10n/app_localizations.dart';
import 'package:spendlight/state/language.dart';
import 'package:spendlight/state/providers.dart';
import 'package:spendlight/ui/keypad.dart';

import '../data/memory_key_vault.dart';
import 'pump_app.dart';

final calendar = MonthCalendar(const StartDay(1));
final april = calendar.containing(testToday);

/// Tells the app at once when it has changed, as Android does.
class ReportedLanguage extends FakeLanguage {
  ReportedLanguage(super.chosen);

  void Function()? onWrite;

  @override
  Future<void> write(String? language) async {
    await super.write(language);
    onWrite?.call();
  }
}

/// Takes its time to clean up, as a phone may.
class SlowFiles extends FakeFiles {
  @override
  Future<void> clean() async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    await super.clean();
  }
}

void main() {
  late AppDatabase db;
  late LedgerStore store;
  late SettingsStore settings;
  late FakeHomeWidget phone;

  setUp(() async {
    db = memoryDatabase();
    store = LedgerStore(db);
    settings = SettingsStore(db);
    phone = FakeHomeWidget();
    // These type amounts. The one line has its own tests.
    await numberKeys(db);
  });

  Future<void> open(
    WidgetTester tester, {
    double textScale = 1,
    MemoryKeyVault? vault,
    bool isSetUp = true,
    FakeLanguage? language,
    List<Locale>? phoneLocales,
    DateTime Function()? clock,
  }) => pumpApp(
    tester,
    DatabaseOpened(db, isNew: false),
    homeWidget: phone,
    textScale: textScale,
    vault: vault,
    isSetUp: isSetUp,
    language: language,
    phoneLocales: phoneLocales,
    clock: clock,
  );

  Future<void> salary() =>
      store.setSalary(6000000, period: april, onlyThisMonth: false);

  Future<MemoryKeyVault> locked() async {
    final vault = MemoryKeyVault();
    await quickLock(vault).setPin(
      '135790',
      const LockSettings(useBiometrics: false, delay: Duration.zero),
    );
    return vault;
  }

  Future<void> openPage(WidgetTester tester) async {
    await openMore(tester);
    await reachAndTap(tester, find.text('Widgets'));
  }

  testWidgets('nothing leaves the app before the user wants it', (
    tester,
  ) async {
    phone.isUsed = true;
    await salary();
    await open(tester);
    expect(phone.replaced, 0);
    await openPage(tester);
    expect(find.text('Amounts are hidden'), findsOneWidget);
    // Said before the switch is touched.
    await reach(tester, find.textContaining('anybody who sees your home'));
    expect(phone.notes, isNull);

    await reachAndTap(tester, find.text('Show amounts'));
    expect(phone.notes!.length, 19);
    final first = phone.notes!.first;
    expect(first.day, '2027-04-12');
    expect(first.label, 'Left to spend');
    expect(first.amount, '₹60,000');
    expect(first.line, '₹3,157 a day for 19 days');
    expect(first.lit, 1000);
    expect(phone.notes!.last.day, '2027-04-30');
    expect(phone.notes!.last.line, 'Today is the last day of this month');
    expect(phone.later, 'Open Spendlight');
    // The page shows the same as the home screen.
    await reach(tester, find.text('₹60,000'));
    expect(find.text('₹60,000'), findsOneWidget);

    await reachAndTap(tester, find.text('Show amounts'));
    expect(phone.notes, isNull);
  });

  testWidgets('it speaks English until another language is chosen', (
    tester,
  ) async {
    phone.isUsed = true;
    await salary();
    await settings.setHomeAmounts(true);
    await open(
      tester,
      phoneLocales: const [Locale('hi', 'IN'), Locale('en', 'IN')],
    );
    expect(phone.words, (add: 'Add expense', hidden: 'Amounts are hidden'));
    expect(phone.notes!.first.label, 'Left to spend');
    await openMore(tester);
    await reachAndTap(tester, find.text('Language'));
    await reachAndTap(tester, find.text('हिन्दी'));
    final hindi = lookupTexts(const Locale('hi'));
    expect(phone.words, (add: hindi.add, hidden: hindi.homeWidgetHidden));
    expect(phone.words!.add, 'खर्च जोड़ें');
    // Everything else it shows as well.
    expect(phone.later, hindi.homeWidgetLater);
    expect(phone.notes!.first.label, hindi.leftToSpend);
    expect(phone.notes!.first.label, isNot('Left to spend'));
    expect(phone.notes!.last.line, hindi.perDayLast);
  });

  testWidgets('its words change also while the app is locked', (tester) async {
    phone.isUsed = true;
    await open(tester, vault: await locked(), language: FakeLanguage('hi'));
    expect(find.byType(LockScreen), findsOneWidget);
    expect(phone.words!.add, 'खर्च जोड़ें');
    expect((phone.replaced, phone.cleared), (0, 0));
  });

  testWidgets('without a widget nothing is written down', (tester) async {
    await salary();
    await settings.setHomeAmounts(true);
    await open(tester);
    expect(phone.replaced, 0);
    // It is put there while the app is open.
    phone.change(isUsed: true);
    await tester.pumpAndSettle();
    expect(phone.notes, isNotNull);
    // The phone throws it away with the last one.
    phone.change(isUsed: false);
    await tester.pumpAndSettle();
    expect(phone.notes, isNull);
    // One that is removed and added again starts with nothing.
    phone.change(isUsed: true);
    await tester.pumpAndSettle();
    phone.notes = null;
    phone.change(isUsed: true);
    await tester.pumpAndSettle();
    expect(phone.notes, isNotNull);
  });

  testWidgets('hiding amounts in the app hides them there', (tester) async {
    phone.isUsed = true;
    await salary();
    await settings.setHomeAmounts(true);
    await open(tester);
    expect(phone.notes, isNotNull);
    await settings.setHideAmounts(true);
    await tester.pumpAndSettle();
    expect(phone.notes, isNull);
    await openPage(tester);
    expect(find.text('Amounts are hidden'), findsOneWidget);
    await reach(tester, find.textContaining('is on under Settings'));
    // The row that leads here does not say otherwise.
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Amounts hidden'), findsOneWidget);
    expect(find.text('Shows amounts'), findsNothing);
  });

  testWidgets('every change of the month is told, and nothing else', (
    tester,
  ) async {
    phone.isUsed = true;
    await salary();
    await settings.setHomeAmounts(true);
    await open(tester);
    final before = phone.replaced;
    await settings.setInsightTables(true);
    await tester.pumpAndSettle();
    expect(phone.replaced, before);
    await store.addEntry(
      amount: 6100000,
      day: testToday,
      calendar: calendar,
      categoryId: 'builtin-fun',
    );
    await tester.pumpAndSettle();
    final first = phone.notes!.first;
    expect(first.label, 'Over your plan');
    expect((first.amount, first.line, first.lit), ('₹1,000', '', 0));
    expect(first.isOver, isTrue);
  });

  testWidgets('old amounts do not stay when new ones cannot be kept', (
    tester,
  ) async {
    phone.isUsed = true;
    await salary();
    await settings.setHomeAmounts(true);
    await open(tester);
    expect(phone.notes!.first.amount, '₹60,000');
    Future<void> spend() async {
      await store.addEntry(
        amount: 1000000,
        day: testToday,
        calendar: calendar,
        categoryId: 'builtin-fun',
      );
      await tester.pumpAndSettle();
    }

    phone.isFull = true;
    await spend();
    expect(phone.notes, isNull);
    // The next change tries again.
    phone.isFull = false;
    await spend();
    expect(phone.notes!.first.amount, '₹40,000');
  });

  testWidgets('another first day of the month is planned anew', (tester) async {
    phone.isUsed = true;
    await salary();
    await settings.setHomeAmounts(true);
    await open(tester);
    expect(phone.notes!.last.day, '2027-04-30');
    await store.changeStartDay(
      const StartDay(25),
      calendar: calendar,
      today: testToday,
    );
    await tester.pumpAndSettle();
    // The month in progress runs on until the first new one begins.
    expect(phone.notes!.last.day, '2027-05-24');
    expect(phone.notes!.length, 43);
    expect(phone.notes!.last.line, 'Today is the last day of this month');
  });

  testWidgets('a restored backup replaces what the widget says', (
    tester,
  ) async {
    phone.isUsed = true;
    await salary();
    final backup = await tester.runAsync(BackupStore(db).read);
    await store.addEntry(
      amount: 1000000,
      day: testToday,
      calendar: calendar,
      categoryId: 'builtin-fun',
    );
    await settings.setHomeAmounts(true);
    await open(tester);
    expect(phone.notes!.first.amount, '₹50,000');
    await tester.runAsync(() => BackupStore(db).replaceWith(backup!));
    await settings.markSetUp();
    await tester.pumpAndSettle();
    expect(phone.notes!.first.amount, '₹60,000');
  });

  testWidgets('nothing that was erased comes back', (tester) async {
    phone.isUsed = true;
    await salary();
    await settings.setHomeAmounts(true);
    // Not the usual one, which stands in as soon as the chosen one is gone.
    await settings.setCurrency('USD');
    await open(tester);
    final before = phone.replaced;
    expect(phone.notes, isNotNull);
    await phone.clear();
    await ProviderScope.containerOf(tester.element(find.byType(MonthScreen)))
        .read(openResultProvider.notifier)
        .eraseEverything();
    await tester.pumpAndSettle();
    expect(find.byType(SetupScreen), findsOneWidget);
    expect(phone.replaced, before);
    expect(phone.notes, isNull);
  });

  testWidgets('nor while it is erased, when the language goes with it', (
    tester,
  ) async {
    phone.isUsed = true;
    await salary();
    await store.addFixed(
      period: april,
      calendar: calendar,
      name: 'Private landlord',
      planned: 2000000,
      categoryId: 'builtin-home',
      dueDay: 20,
    );
    await settings.setHomeAmounts(true);
    await settings.setReminders(
      const ReminderSettings(isOn: true, detail: ReminderDetail.amounts),
    );
    final reminders = FakeReminders();
    final language = ReportedLanguage('hi');
    await pumpApp(
      tester,
      DatabaseOpened(db, isNew: false),
      home: ErasingHome(db),
      files: SlowFiles(),
      homeWidget: phone,
      reminders: reminders,
      language: language,
    );
    expect(phone.notes, isNotNull);
    expect(reminders.notes, isNotNull);
    final told = (phone.replaced, reminders.replaced);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(MonthScreen)),
    );
    // Android says at once that the language has changed.
    language.onWrite = () => container
      ..invalidate(phoneLocalesProvider)
      ..invalidate(chosenLanguageProvider);

    final erasing = container
        .read(openResultProvider.notifier)
        .eraseEverything();
    await tester.pump();
    expect((phone.notes, reminders.notes), (null, null));
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 50));
      expect((phone.notes, reminders.notes), (null, null));
    }
    await erasing;
    await tester.pumpAndSettle();
    expect(language.chosen, null);
    expect(find.byType(SetupScreen), findsOneWidget);
    expect((phone.replaced, reminders.replaced), told);
    expect((phone.notes, reminders.notes), (null, null));
  });

  testWidgets('a month without a salary has no amount to show', (tester) async {
    phone.isUsed = true;
    await settings.setHomeAmounts(true);
    await open(tester);
    expect(phone.notes, isEmpty);
    expect(phone.later, 'Open Spendlight');
    // That is all the widget says then, and the page draws it the same way.
    await openPage(tester);
    expect(find.text('Open Spendlight'), findsOneWidget);
    expect(find.text('Spendlight'), findsNothing);
  });

  testWidgets('a first widget is filled while the home screen covers the app', (
    tester,
  ) async {
    await salary();
    await settings.setHomeAmounts(true);
    await open(tester);
    expect(phone.notes, isNull);
    final before = phone.cleared;
    leaveApp(tester);
    await tester.pump();
    expect(tester.binding.framesEnabled, isFalse);
    phone.change(isUsed: true);
    for (var i = 0; i < 25; i++) {
      // Only what the app has asked for: a pump would draw in any case.
      await tester.binding.delayed(const Duration(milliseconds: 100));
      if (tester.binding.hasScheduledFrame) await tester.pump();
    }
    expect(phone.notes, isNotEmpty);
    // Never hidden for a moment first.
    expect(phone.cleared, before);
    returnToApp(tester);
    await tester.pumpAndSettle();
  });

  testWidgets('locking leaves the widget alone, and the PIN comes first', (
    tester,
  ) async {
    phone.isUsed = true;
    await salary();
    await settings.setHomeAmounts(true);
    await open(tester, vault: await locked());
    expect((phone.replaced, phone.cleared), (0, 0));
    phone.askNow();
    await tester.pumpAndSettle();
    expect(find.byType(LockScreen), findsOneWidget);
    expect(find.byType(EntrySheet), findsNothing);
    await typePin(tester, '135790');
    // The wish waited for the PIN, and the month is below the page.
    expect(find.byType(EntrySheet), findsOneWidget);
    expect(phone.replaced, 1);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(MonthScreen), findsOneWidget);

    leaveApp(tester);
    await tester.pump();
    returnToApp(tester);
    phone.askNow();
    await tester.pumpAndSettle();
    expect(find.byType(LockScreen), findsOneWidget);
    expect((phone.replaced, phone.cleared), (1, 0));
    await typePin(tester, '135790');
    expect(find.byType(EntrySheet), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(MonthScreen), findsOneWidget);
  });

  testWidgets('a wish outlives the page of the phone that unlocks, not more', (
    tester,
  ) async {
    var now = DateTime(2027, 4, 12, 9);
    await open(tester, vault: await locked(), clock: () => now);
    phone.askNow();
    await tester.pumpAndSettle();
    leaveApp(tester);
    await tester.pump();
    now = now.add(const Duration(seconds: 20));
    returnToApp(tester);
    await tester.pumpAndSettle();
    await typePin(tester, '135790');
    expect(find.byType(EntrySheet), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    leaveApp(tester);
    await tester.pump();
    returnToApp(tester);
    phone.askNow();
    await tester.pumpAndSettle();
    leaveApp(tester);
    await tester.pump();
    now = now.add(const Duration(minutes: 1));
    returnToApp(tester);
    await tester.pumpAndSettle();
    await typePin(tester, '135790');
    expect(find.byType(EntrySheet), findsNothing);
  });

  testWidgets('a start from the widget opens the page once', (tester) async {
    phone.asked = AskedPage.add;
    await open(tester);
    expect(find.byType(EntrySheet), findsOneWidget);
    // What is being typed is not covered by a second one.
    await tester.tap(
      find.descendant(of: find.byType(Keypad), matching: find.text('7')),
    );
    await tester.pumpAndSettle();
    phone.askNow();
    await tester.pumpAndSettle();
    expect(find.byType(EntrySheet, skipOffstage: false), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(EntrySheet), findsNothing);
    expect(find.byType(MonthScreen), findsOneWidget);
    // It also opens above any other page, which stays.
    await openPage(tester);
    phone.askNow();
    await tester.pumpAndSettle();
    expect(find.byType(EntrySheet), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Widgets'), findsOneWidget);
  });

  testWidgets('before the app is set up it only opens', (tester) async {
    phone
      ..asked = AskedPage.add
      ..isUsed = true;
    await open(tester, isSetUp: false);
    expect(find.byType(SetupScreen), findsOneWidget);
    expect(find.byType(EntrySheet), findsNothing);
    expect(phone.notes, isNull);
    // Nor does it come up after the last question.
    await salary();
    await settings.markSetUp();
    phone.change(isUsed: true);
    await tester.pumpAndSettle();
    expect(find.byType(EntrySheet), findsNothing);
  });

  testWidgets('offers to add it only where the phone can', (tester) async {
    await open(tester);
    await openPage(tester);
    await tester.tap(find.text('Add to home screen'));
    await tester.pumpAndSettle();
    expect(phone.added, 1);
    phone.change(isUsed: true);
    await tester.pumpAndSettle();
    expect(find.text('Add to home screen'), findsNothing);
    expect(find.textContaining('It is on your home screen'), findsOneWidget);
    phone
      ..canAdd = false
      ..change(isUsed: false);
    await tester.pumpAndSettle();
    expect(find.textContaining('choose Widgets'), findsOneWidget);
  });

  testWidgets('where there are no widgets, nothing speaks of them', (
    tester,
  ) async {
    await pumpApp(tester, DatabaseOpened(db, isNew: false));
    await openMore(tester);
    tester.view.physicalSize = const Size(1080, 7000);
    await tester.pumpAndSettle();
    expect(find.text('Adding expenses'), findsOneWidget);
    expect(find.text('Widgets'), findsNothing);
  });

  for (final scale in [1.0, 2.0]) {
    testWidgets('the page is accessible at $scale', (tester) async {
      final handle = tester.ensureSemantics();
      await salary();
      await open(tester, textScale: scale);
      await openPage(tester);
      tester.view.physicalSize = const Size(1080, 7000);
      await tester.pumpAndSettle();
      await expectAccessible(tester);
      await settings.setHomeAmounts(true);
      phone.change(isUsed: true);
      await tester.pumpAndSettle();
      await expectAccessible(tester);
      handle.dispose();
    });
  }
}
