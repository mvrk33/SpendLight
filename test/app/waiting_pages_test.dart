import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendlight/data/db/app_database.dart';
import 'package:spendlight/data/db/database_home.dart';
import 'package:spendlight/data/stores/ledger_store.dart';
import 'package:spendlight/domain/calendar.dart';
import 'package:spendlight/features/month/month_screen.dart';
import 'package:spendlight/state/providers.dart';
import 'package:spendlight/domain/models.dart';
import 'package:spendlight/features/bills/bills_screen.dart';
import 'package:spendlight/features/entry/entry_sheet.dart';
import 'package:spendlight/features/insights/category_month_sheet.dart';
import 'package:spendlight/features/month/months_sheet.dart';
import 'package:spendlight/ui/keypad.dart';
import 'package:spendlight/ui/buttons.dart';

import 'pump_app.dart';

final calendar = MonthCalendar(const StartDay(1));
final april = calendar.containing(testToday);
final may = calendar.after(april);

/// What happens on one page while another one waits below it, or while a month
/// ends.
void main() {
  late AppDatabase db;
  late LedgerStore store;
  setUp(() async {
    db = memoryDatabase();
    store = LedgerStore(db);
    // These type amounts. The one line has its own tests.
    await numberKeys(db);
  });
  final month = find.byType(MonthScreen, skipOffstage: false);
  ProviderContainer box(WidgetTester t) =>
      ProviderScope.containerOf(t.element(month));
  void day(WidgetTester t, Day d) =>
      (box(t).read(todayProvider.notifier) as FixedToday).day = d;
  Future<void> push(WidgetTester t, String path) async {
    unawaited(GoRouter.of(t.element(month)).push(path));
    await t.pumpAndSettle();
  }

  Future<void> bill(Period p, String name, int amount) => store.addFixed(
    period: p,
    calendar: calendar,
    name: name,
    planned: amount,
    categoryId: 'builtin-home',
    dueDay: 20,
  );

  for (final offset in [1, -1]) {
    testWidgets('long month ends, looking at $offset', (t) async {
      await store.changeStartDay(
        const StartDay(25),
        calendar: calendar,
        today: testToday,
      );
      await pumpApp(t, DatabaseOpened(db, isNew: false));
      final now = box(t).read(shownPeriodProvider);
      await t.tap(find.byTooltip(offset > 0 ? 'Next month' : 'Previous month'));
      await t.pumpAndSettle();
      final before = box(t).read(shownPeriodProvider);
      day(t, now.lastDay);
      await t.pumpAndSettle();
      expect(box(t).read(shownPeriodProvider), before);
      day(t, now.end);
      await t.pumpAndSettle();
      expect(box(t).read(shownPeriodProvider), before);
    });
  }

  testWidgets('reminder over a sheet of the page that sets up', (t) async {
    await store.setSalary(6000000, period: april, onlyThisMonth: false);
    await bill(april, 'Rent', 1800000);
    final phone = FakeReminders();
    await pumpApp(t, DatabaseOpened(db, isNew: false), reminders: phone);
    box(t).read(monthOffsetProvider.notifier).show(1);
    await t.pumpAndSettle();
    await reachAndTap(t, find.text('Set up May'));
    Future<void> add(String name) async {
      await reachAndTap(t, find.text('Add a bill').hitTestable());
      await t.enterText(find.byType(TextFormField).at(0), name);
      await t.enterText(find.byType(TextFormField).at(1), '1000');
    }

    await add('Gym');
    await t.tap(find.text('Save'));
    await t.pumpAndSettle();
    await add('Milk');
    phone.tapNow('bills/2027-05');
    await t.pumpAndSettle();
    // It waits below, with what was typed.
    expect(find.text('Milk').hitTestable(), findsOneWidget);
    await t.tap(find.text('Save').hitTestable());
    await t.pumpAndSettle();
    final go = find
        .textContaining(RegExp(r'^(Start May|Add \d)'))
        .hitTestable();
    await t.tap(go.last);
    await t.pumpAndSettle();
    final names = [
      for (final i in (await store.month(may, calendar)).fixed) i.name,
    ]..sort();
    expect(names, ['Gym', 'Milk', 'Rent']);
  });

  testWidgets('months sheet after a long month', (t) async {
    await store.changeStartDay(
      const StartDay(25),
      calendar: calendar,
      today: testToday,
    );
    await pumpApp(t, DatabaseOpened(db, isNew: false));
    day(t, Day(2027, 7, 1));
    await t.pumpAndSettle();
    await push(t, '/months');
    // April goes on until 24 May, so there is no May.
    expect([
      for (final text in t.widgetList<Text>(
        find.descendant(
          of: find.byType(MonthsSheet),
          matching: find.byType(Text),
        ),
      ))
        if (RegExp(r'^[A-Z][a-z]{2,3}(?<!Now)$').hasMatch(text.data ?? ''))
          text.data,
    ], hasLength(11));
  });

  Future<FakeReminders> openBill(WidgetTester t) async {
    await store.setSalary(6000000, period: april, onlyThisMonth: false);
    await bill(april, 'Rent', 1800000);
    final phone = FakeReminders();
    await pumpApp(t, DatabaseOpened(db, isNew: false), reminders: phone);
    final item = (await store.month(april, calendar)).fixed.single;
    await push(t, '/bills/item/${item.id}');
    await t.enterText(find.byType(TextFormField).at(1), '19000');
    phone.tapNow('bills/2027-04');
    await t.pumpAndSettle();
    expect(find.byType(BillsScreen), findsOneWidget);
    return phone;
  }

  testWidgets('a bill paid from a reminder while it is edited', (t) async {
    await openBill(t);
    await t.tap(find.byType(CheckCircle).hitTestable().first);
    await t.pumpAndSettle();
    expect(
      (await store.month(april, calendar)).fixed.single.status,
      FixedStatus.paid,
    );
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    await t.tap(find.text('Save').hitTestable());
    await t.pumpAndSettle();
    final now = (await store.month(april, calendar)).fixed.single;
    expect(now.status, FixedStatus.paid);
  });

  testWidgets('only a note was typed before midnight', (t) async {
    await pumpApp(t, DatabaseOpened(db, isNew: false));
    await push(t, '/entry/new');
    final note = find.descendant(
      of: find.byType(EntrySheet),
      matching: find.byType(EditableText),
    );
    await t.enterText(note.first, 'Dinner');
    await t.pumpAndSettle();
    day(t, testToday.addDays(1));
    await t.pumpAndSettle();
    await showKeys(t);
    await t.tap(
      find.descendant(of: find.byType(Keypad), matching: find.text('5')),
    );
    await t.pumpAndSettle();
    await saveAs(t, 'Groceries');
    expect((await db.select(db.entries).getSingle()).day, testToday);
  });

  testWidgets('expenses of a category are corrected one after the other', (
    t,
  ) async {
    final ids = [
      for (final note in ['Cinema', 'Games'])
        await store.addEntry(
          amount: 50000,
          day: testToday,
          calendar: calendar,
          categoryId: 'builtin-fun',
          note: note,
        ),
    ];
    await pumpApp(t, DatabaseOpened(db, isNew: false));
    await push(t, '/insights');
    await push(t, '/insights/category/builtin-fun');
    await reachAndTap(t, find.text('Cinema').hitTestable());
    expect(find.byType(EntrySheet), findsOneWidget);
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    expect(find.byType(CategoryMonthSheet), findsOneWidget);
    await reachAndTap(t, find.text('Games').hitTestable());
    // Deleted there. The list would cover the way back.
    await store.deleteEntry(ids.last);
    await t.pumpAndSettle();
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    expect(find.byType(CategoryMonthSheet), findsNothing);
  });
}
