import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendlight/data/db/app_database.dart';
import 'package:spendlight/data/db/database_home.dart';
import 'package:spendlight/data/security/app_lock.dart';
import 'package:spendlight/data/stores/ledger_store.dart';
import 'package:spendlight/data/stores/settings_store.dart';
import 'package:spendlight/domain/calendar.dart';
import 'package:spendlight/domain/models.dart';
import 'package:spendlight/domain/reminder_plan.dart';
import 'package:spendlight/features/bills/bills_screen.dart';
import 'package:spendlight/features/entry/entry_sheet.dart';
import 'package:spendlight/features/month/month_screen.dart';
import 'package:spendlight/ui/keypad.dart';

import '../data/memory_key_vault.dart';
import 'pump_app.dart';

final calendar = MonthCalendar(const StartDay(1));
final april = calendar.containing(testToday);

void main() {
  late AppDatabase db;
  late LedgerStore store;
  late SettingsStore settings;
  late FakeReminders phone;

  setUp(() async {
    db = memoryDatabase();
    store = LedgerStore(db);
    settings = SettingsStore(db);
    phone = FakeReminders();
    // These type amounts. The one line has its own tests.
    await numberKeys(db);
  });

  Future<void> open(WidgetTester tester, {double textScale = 1}) => pumpApp(
    tester,
    DatabaseOpened(db, isNew: false),
    reminders: phone,
    textScale: textScale,
  );

  Future<void> tapText(WidgetTester tester, String text) =>
      reachAndTap(tester, find.text(text));

  Future<String> bill(
    String name,
    int day, {
    BillReminder reminder = BillReminder.toPay,
  }) => store.addFixed(
    period: april,
    calendar: calendar,
    name: name,
    planned: 1800000,
    categoryId: 'builtin-home',
    dueDay: day,
    reminder: reminder,
  );

  Future<void> turnOn([ReminderDetail detail = ReminderDetail.count]) =>
      settings.setReminders(ReminderSettings(isOn: true, detail: detail));

  testWidgets('offered once among the bills, and planned when wanted', (
    tester,
  ) async {
    await bill('Rent', 20);
    await open(tester);
    expect(phone.notes, isNull);
    await reachAndTap(tester, find.text('All bills'));
    await tapText(tester, 'Choose reminders');
    // Looking at the page alone asks for nothing.
    expect(phone.asked, 0);
    await tapText(tester, 'Remind me of bills');
    expect(phone.asked, 1);
    expect(phone.minuteOfDay, 540);
    final note = phone.notes!.first;
    expect((note.day, note.until), ('2027-04-19', '2027-04-20'));
    expect(note.title, '1 bill due 20 Apr');
    expect(note.open, 'bills/2027-04');
    expect(find.textContaining('Next reminder: 19 Apr'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Choose reminders'), findsNothing);
  });

  testWidgets('a declined offer stays away', (tester) async {
    await bill('Rent', 20);
    await open(tester);
    await reachAndTap(tester, find.text('All bills'));
    await tapText(tester, 'No thanks');
    expect(find.text('Choose reminders'), findsNothing);
    expect(phone.notes, isNull);
  });

  testWidgets('names and amounts leave the app only when chosen', (
    tester,
  ) async {
    await bill('Rent', 20);
    await bill('Car EMI', 20, reminder: BillReminder.automatic);
    await turnOn();
    await open(tester);
    String all() => phone.notes!.map((n) => '${n.title} ${n.text}').join('|');
    expect(all(), isNot(contains('Rent')));
    expect(all(), isNot(contains('18,000')));
    expect(phone.notes!.first.title, '2 bills due 20 Apr');
    expect(phone.notes!.first.text, contains('1 is paid automatically.'));

    await turnOn(ReminderDetail.names);
    await tester.pumpAndSettle();
    expect(all(), contains('Car EMI, Rent'));
    expect(all(), isNot(contains('18,000')));
    await turnOn(ReminderDetail.amounts);
    await tester.pumpAndSettle();
    expect(all(), contains('Rent ₹18,000'));
    // Hiding amounts in the app hides them here too, at once.
    await settings.setHideAmounts(true);
    await tester.pumpAndSettle();
    expect(all(), isNot(contains('18,000')));
    expect(all(), contains('Rent'));
  });

  testWidgets('every change is planned again, and nothing for no change', (
    tester,
  ) async {
    final rent = await bill('Rent', 20);
    await turnOn();
    await open(tester);
    final before = phone.replaced;
    await store.addEntry(
      amount: 100,
      day: testToday,
      calendar: calendar,
      categoryId: 'builtin-fun',
    );
    await tester.pumpAndSettle();
    expect(phone.replaced, before);
    await store.markPaid(rent);
    await tester.pumpAndSettle();
    expect(phone.notes!.first.day, '2027-05-01');
    expect(phone.notes!.first.title, 'Set up May');
    await store.markOpen(rent);
    await tester.pumpAndSettle();
    expect(phone.notes!.first.day, '2027-04-19');
    await settings.setReminders(const ReminderSettings());
    await tester.pumpAndSettle();
    expect(phone.notes, isNull);
  });

  testWidgets('a phone that blocks them is told nothing', (tester) async {
    phone.allowed = false;
    await bill('Rent', 20);
    await turnOn(ReminderDetail.names);
    await open(tester);
    expect(phone.notes, isNull);
    await openMore(tester);
    await tapText(tester, 'Bill reminders');
    expect(find.textContaining('does not let Spendlight'), findsOneWidget);
    // Allowed in the phone's settings meanwhile.
    phone.allowed = true;
    leaveApp(tester);
    returnToApp(tester);
    await tester.pumpAndSettle();
    expect(phone.notes, isNotNull);
    expect(find.textContaining('does not let Spendlight'), findsNothing);
  });

  testWidgets('locking leaves the reminders alone', (tester) async {
    final vault = MemoryKeyVault();
    await quickLock(vault).setPin(
      '135790',
      const LockSettings(useBiometrics: false, delay: Duration.zero),
    );
    await bill('Rent', 20);
    await turnOn();
    await pumpApp(
      tester,
      DatabaseOpened(db, isNew: false),
      vault: vault,
      reminders: phone,
    );
    // Not known while locked, so nothing may change.
    expect((phone.replaced, phone.cleared), (0, 0));
    phone.tapNow('bills/2027-04');
    await tester.pumpAndSettle();
    expect(find.byType(BillsScreen), findsNothing);
    await typePin(tester, '135790');
    expect(phone.replaced, 1);
    // The tap waited for the PIN.
    expect(find.byType(BillsScreen), findsOneWidget);
    expect(find.text('Rent'), findsWidgets);
    // The month is below it.
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(MonthScreen), findsOneWidget);
    leaveApp(tester);
    await tester.pump();
    returnToApp(tester);
    await tester.pumpAndSettle();
    expect((phone.replaced, phone.cleared), (1, 0));
  });

  testWidgets('a tap opens the month it is about', (tester) async {
    await bill('Rent', 3);
    await turnOn();
    await open(tester);
    phone.tapNow('bills/2027-05');
    await tester.pumpAndSettle();
    // May is not set up yet, so its bills are offered for copying.
    expect(find.text('Start May'), findsOneWidget);
    for (final odd in ['bills/2099-01', '/erase', 'bills/../erase']) {
      phone.tapNow(odd);
      await tester.pumpAndSettle();
      expect(find.text('Start May'), findsOneWidget);
    }
  });

  testWidgets('a bill can be left out or paid automatically', (tester) async {
    await bill('Rent', 20);
    await turnOn();
    await open(tester);
    await reachAndTap(tester, find.text('All bills'));
    await tester.tap(find.text('Rent').first);
    await tester.pumpAndSettle();
    await tapText(tester, 'Remind me to pay');
    await tapText(tester, 'No reminder');
    await tapText(tester, 'Save');
    expect((await store.copySources(april)).single.reminder, BillReminder.off);
    expect(phone.notes!.first.title, 'Set up May');
  });

  for (final scale in [1.0, 2.0]) {
    testWidgets('the reminders page is accessible at $scale', (tester) async {
      final handle = tester.ensureSemantics();
      await bill('Rent', 20);
      await store.addFixed(
        period: april,
        calendar: calendar,
        name: 'Help',
        planned: 100,
        categoryId: 'builtin-home',
      );
      await open(tester, textScale: scale);
      await reachAndTap(tester, find.text('All bills'));
      await expectAccessible(tester);
      await turnOn();
      await tester.pageBack();
      await tester.pumpAndSettle();
      await openMore(tester);
      await tapText(tester, 'Bill reminders');
      // Every row at once, and none half below the title.
      tester.view.physicalSize = const Size(1080, 7000);
      await tester.pumpAndSettle();
      await expectAccessible(tester);
      await tapText(tester, 'Reminders not arriving?');
      await expectAccessible(tester);
      await tapText(tester, 'Send a test reminder');
      expect(phone.tested, 1);
      handle.dispose();
    });
  }

  testWidgets('a tap that starts the app knows when months begin', (
    tester,
  ) async {
    // The month in progress began on 25 March and is set up.
    final from25 = MonthCalendar(const StartDay(25));
    await settings.setCalendar(from25);
    final now = from25.containing(testToday);
    await store.addFixed(
      period: now,
      calendar: from25,
      name: 'Rent',
      planned: 1800000,
      categoryId: 'builtin-home',
      dueDay: 14,
    );
    await store.startMonth(period: now, copy: const []);
    await turnOn();
    phone.tap = 'bills/${now.id}';
    await open(tester);
    expect(find.text('Rent'), findsWidgets);
    expect(find.text('Add a bill'), findsOneWidget);
    // There is a way back, also right after the start.
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.byType(BillsScreen), findsNothing);
    expect(find.byType(MonthScreen), findsOneWidget);
  });

  testWidgets('a phone that blocks them says so where it is seen', (
    tester,
  ) async {
    // Such as after a backup was restored on a new phone.
    phone.allowed = false;
    await bill('Rent', 20);
    await turnOn();
    await open(tester);
    await reachAndTap(tester, find.text('All bills'));
    expect(find.textContaining('does not let Spendlight'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await openMore(tester);
    expect(find.text('On, but blocked by your phone'), findsOneWidget);
  });

  testWidgets('a tapped reminder keeps an expense that is being typed', (
    tester,
  ) async {
    await bill('Rent', 20);
    await turnOn();
    await open(tester);
    await tester.tap(find.byTooltip('Add expense'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(of: find.byType(Keypad), matching: find.text('7')),
    );
    phone.tapNow('bills/2027-04');
    await tester.pumpAndSettle();
    expect(find.byType(BillsScreen), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(EntrySheet), findsOneWidget);
    expect(find.textContaining('₹7', findRichText: true), findsWidgets);
  });
}
