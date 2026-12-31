/// Whom the money is spent for.
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendlight/data/db/app_database.dart';
import 'package:spendlight/data/db/database_home.dart';
import 'package:spendlight/data/stores/ledger_store.dart';
import 'package:spendlight/data/stores/member_store.dart';
import 'package:spendlight/domain/calendar.dart';
import 'package:spendlight/domain/quick_entry.dart';
import 'package:spendlight/features/entry/entry_sheet.dart';
import 'package:spendlight/ui/member_face.dart';

import 'pump_app.dart';

final calendar = MonthCalendar(const StartDay(1));
final april = calendar.containing(testToday);

void main() {
  late AppDatabase db;
  late LedgerStore store;
  late MemberStore members;
  late FakeQuickAdd quick;

  setUp(() async {
    db = memoryDatabase();
    store = LedgerStore(db);
    members = MemberStore(db);
    quick = FakeQuickAdd();
    await store.setSalary(6000000, period: april, onlyThisMonth: false);
  });

  Future<void> open(WidgetTester tester, {double textScale = 1}) => pumpApp(
    tester,
    DatabaseOpened(db, isNew: false),
    quick: quick,
    textScale: textScale,
    clock: () => DateTime(2027, 4, 12, 9, 10),
  );

  Future<EntryRow> entry() async => (await db.select(db.entries).get()).last;

  Finder face(String name) =>
      find.descendant(of: find.byType(FamilyFaces), matching: find.text(name));

  Future<void> add(WidgetTester tester, String line) async {
    await tester.tap(find.byTooltip('Add expense'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.descendant(
        of: find.byType(EntrySheet),
        matching: find.byType(TextField),
      ),
      line,
    );
    await tester.pumpAndSettle();
  }

  Future<void> save(WidgetTester tester) async {
    await tester.tap(
      find.descendant(of: find.byType(EntrySheet), matching: find.text('Save')),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('without a family nobody is asked', (tester) async {
    await open(tester);
    await add(tester, 'petrol 500');
    expect(find.byType(FamilyFaces), findsNothing);
    await save(tester);
    expect((await entry()).memberId, isNull);
    await openInsights(tester);
    expect(find.text('For whom'), findsNothing);
  });

  testWidgets('somebody is added in the settings, renamed and removed', (
    tester,
  ) async {
    await open(tester);
    await openMore(tester);
    await reachAndTap(tester, find.text('Family'));
    expect(find.text('Who is in your family?'), findsOneWidget);
    await tester.tap(find.text('Add somebody'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), 'Papa');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    final papa = (await members.all()).single;
    await store.addEntry(
      amount: 1000,
      day: testToday,
      calendar: calendar,
      memberId: papa.id,
    );
    await tester.tap(find.text('Papa'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), 'Dad');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect((await members.all()).single.name, 'Dad');
    await tester.tap(find.text('Dad'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(await members.all(), isEmpty);
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect((await members.all()).single.id, papa.id);
    expect((await entry()).memberId, papa.id);
  });

  test('bills with a name in them are for whoever is added', () async {
    final series = <String>[];
    for (final name in ['Papa insurance', 'Milk']) {
      final id = await store.addFixed(
        period: april,
        calendar: calendar,
        name: name,
        planned: 1000,
        categoryId: 'builtin-home',
      );
      series.add((await store.fixedItem(id))!.seriesId);
    }
    final papa = await members.add('Papa');
    expect(await store.billMember(series.first), papa);
    expect(await store.billMember(series.last), isNull);
  });

  testWidgets('the words choose somebody, and a tap somebody else', (
    tester,
  ) async {
    final papa = await members.add('Papa');
    final diya = await members.add('Diya');
    await open(tester);
    await add(tester, 'medicine papa 640');
    await save(tester);
    expect((await entry()).memberId, papa);

    await add(tester, 'medicine papa 300');
    await tester.tap(face('Diya'));
    await tester.pumpAndSettle();
    await save(tester);
    expect((await entry()).memberId, diya);

    // Changed later, with Undo.
    final id = (await entry()).id;
    await reachAndTap(tester, find.text('medicine papa').first);
    await tapFact(tester, 'For');
    await tester.tap(face('Everyone'));
    await tester.pumpAndSettle();
    expect((await store.entry(id))!.memberId, isNull);
    await tester.tap(find.text('Undo').last);
    await tester.pumpAndSettle();
    expect((await store.entry(id))!.memberId, diya);
  });

  testWidgets('the same thing is for the same person again', (tester) async {
    final papa = await members.add('Papa');
    await store.addEntry(
      amount: 100000,
      day: testToday.addDays(-6),
      calendar: calendar,
      categoryId: 'builtin-health',
      note: 'BP tablets',
      memberId: papa,
    );
    quick.inbox['a'] = QuickEntry(
      id: 'a',
      amount: 50000,
      note: 'bp tablets',
      categoryId: 'builtin-health',
      day: testToday,
      at: 5000,
    );
    await open(tester);
    expect((await store.entry('a'))!.memberId, papa);
    await add(tester, 'bp tablets 900');
    await save(tester);
    expect((await entry()).memberId, papa);
  });

  testWidgets('spending shows for whom, and what each costs', (tester) async {
    final papa = await members.add('Papa');
    final diya = await members.add('Diya');
    final school = await store.addFixed(
      period: april,
      calendar: calendar,
      name: 'School fees',
      planned: 1500000,
      categoryId: 'builtin-family',
    );
    await store.setBillMember((await store.fixedItem(school))!.seriesId, diya);
    for (final (amount, who) in [
      (64000, papa),
      (150000, papa),
      (420000, null),
    ]) {
      await store.addEntry(
        amount: amount,
        day: testToday,
        calendar: calendar,
        categoryId: 'builtin-health',
        note: 'n',
        memberId: who,
      );
    }
    final summary = (await store.month(april, calendar)).summary(testToday);
    expect(summary.byMember, {diya: 1500000, papa: 214000, null: 420000});
    expect(
      summary.byMember.values.fold(0, (a, b) => a + b),
      summary.billsAndSpending,
    );
    await open(tester);
    await openInsights(tester);
    await tester.tap(find.text('For whom'));
    await tester.pumpAndSettle();
    expect(find.text('₹15,000'), findsWidgets);
    expect(find.text('₹2,140'), findsOneWidget);
    expect(find.text('₹4,200'), findsOneWidget);
    await tester.tap(find.text('Papa'));
    await tester.pumpAndSettle();
    expect(find.text('For Papa in April'), findsOneWidget);
    expect(find.text('₹2,140'), findsWidgets);
    expect(find.text('₹640'), findsOneWidget);
    expect(find.text('₹4,200'), findsNothing);
  });

  for (final scale in [1.0, 2.0]) {
    testWidgets('its pages are accessible at $scale', (tester) async {
      final papa = await members.add('Papa');
      for (final name in ['Maa', 'Aarav', 'Diya', 'Priya', 'Ravi Kumar']) {
        await members.add(name);
      }
      await store.addEntry(
        amount: 64000,
        day: testToday,
        calendar: calendar,
        categoryId: 'builtin-health',
        note: 'Medicine',
        memberId: papa,
      );
      await open(tester, textScale: scale);
      await add(tester, 'medicine papa 640');
      expect(tester.takeException(), isNull);
      await expectAccessible(tester);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await openInsights(tester);
      await reachAndTap(tester, find.text('For whom'));
      await expectAccessible(tester);
      await reachAndTap(tester, find.text('Papa'));
      await expectAccessible(tester);
      expect(tester.takeException(), isNull);
    });
  }
}
