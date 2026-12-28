import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendlight/data/db/app_database.dart';
import 'package:spendlight/data/db/database_home.dart';
import 'package:spendlight/data/stores/ledger_store.dart';
import 'package:spendlight/data/stores/settings_store.dart';
import 'package:spendlight/domain/calendar.dart';
import 'package:spendlight/domain/layout_prefs.dart';
import 'package:spendlight/domain/models.dart';
import 'package:spendlight/features/activity/activity_screen.dart';
import 'package:spendlight/state/search.dart';

import 'pump_app.dart';

final calendar = MonthCalendar(const StartDay(1));
final april = calendar.containing(testToday);

void main() {
  late AppDatabase db;
  late LedgerStore store;

  setUp(() async {
    db = memoryDatabase();
    store = LedgerStore(db);
    await SettingsStore(db)
        .changeTabs((_) => const TabLayout([AppTab.activity]));
  });

  Future<String> spend(
    int amount,
    String note, {
    Day? day,
    String category = 'transport',
  }) => store.addEntry(
    amount: amount,
    day: day ?? testToday,
    calendar: calendar,
    categoryId: 'builtin-$category',
    note: note,
  );

  /// Opens the tab, or with [path] a page on top of the Month screen.
  Future<void> open(
    WidgetTester tester, {
    String? path,
    double textScale = 1,
    Size size = const Size(1080, 2400),
  }) async {
    await pumpApp(
      tester,
      DatabaseOpened(db, isNew: false),
      textScale: textScale,
      size: size,
    );
    if (path == null) {
      await tester.tap(find.text('Activity'));
    } else {
      GoRouter.of(tester.element(find.byType(Scaffold).last)).push<void>(path);
    }
    await tester.pumpAndSettle();
  }

  Finder page() => find.byType(ActivityScreen);
  Finder field() =>
      find.descendant(of: page(), matching: find.byType(TextField));

  Future<void> type(WidgetTester tester, String text) async {
    await tester.enterText(field(), text);
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pumpAndSettle();
  }

  bool hasKeyboard(WidgetTester tester) =>
      tester.widget<TextField>(field()).focusNode!.hasFocus;

  testWidgets('with nothing saved there is nothing to search', (tester) async {
    await open(tester);
    expect(find.text('Nothing here yet'), findsOneWidget);
    expect(find.byType(TextField), findsNothing);
  });

  testWidgets('a search finds, counts, and clears again', (tester) async {
    await spend(10000, 'Petrol', day: Day(2027, 3, 3));
    await spend(150000, 'Petrol', day: Day(2027, 4, 9));
    await spend(4000, 'Chai', category: 'eatingOut');
    await open(tester);
    expect(find.text('Chai'), findsOneWidget);
    expect(hasKeyboard(tester), isFalse);

    // Not while the next letter is still being typed.
    await tester.enterText(field(), 'pet');
    await tester.pump(const Duration(milliseconds: 150));
    expect(find.text('Chai'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pumpAndSettle();
    expect(find.text('Chai'), findsNothing);
    expect(find.text('Petrol'), findsNWidgets(2));
    expect(find.text('2 found. Last time: 9\u00A0Apr, ₹1,500'), findsOneWidget);
    expect(find.text('March 2027'), findsOneWidget);

    await type(tester, 'petorl');
    expect(find.text('Nothing found for “petorl”'), findsOneWidget);
    expect(find.textContaining('Last time'), findsNothing);

    await tester.tap(find.byTooltip('Clear search'));
    await tester.pumpAndSettle();
    expect(find.text('Chai'), findsOneWidget);
    expect(find.textContaining('found'), findsNothing);
    expect(find.byTooltip('Clear search'), findsNothing);
  });

  testWidgets('the last one is added again with one tap', (tester) async {
    final id = await spend(10000, 'Petrol', day: Day(2027, 4, 9));
    await open(tester);
    await type(tester, 'petrol');
    await tester.tap(find.text('Add again today'));
    await tester.pumpAndSettle();
    expect(
      GoRouter.of(
        // The page for the expense covers it.
        tester.element(find.byType(ActivityScreen, skipOffstage: false)),
      ).state.uri.toString(),
      '/entry/new?like=$id',
    );
  });

  testWidgets('more of what was found is read only near its end', (
    tester,
  ) async {
    // Fifteen in each of sixty months.
    await db.batch((batch) {
      for (var ago = 0; ago < 60; ago++) {
        final month = calendar.step(april, -ago);
        batch.customStatement(
          'INSERT INTO budget_months (id, start_day, end_day, created_at, '
          'updated_at) VALUES (?, ?, ?, 1, 1)',
          [month.id, '${month.start}', '${month.end}'],
        );
        for (var i = 0; i < 15; i++) {
          batch.customStatement(
            'INSERT INTO entries (id, month_id, kind, amount, day, note, '
            "created_at, updated_at) VALUES (?, ?, 'expense', 5, ?, ?, 1, 1)",
            ['$ago-$i', month.id, '${month.start.addDays(i)}', 'Petrol'],
          );
        }
      }
    });
    await open(tester);
    await type(tester, 'petrol');
    final container = ProviderScope.containerOf(tester.element(page()));
    bool isRead(int limit) => container.read(
      activitySearchProvider((text: 'petrol', limit: limit)).exists,
    );
    expect(find.textContaining('900 found'), findsOneWidget);
    expect(isRead(100), isTrue);
    expect(isRead(300), isFalse);

    // The last one is still reached by scrolling.
    final last = find.byKey(const ValueKey('59-0'));
    for (var i = 0; i < 200 && last.evaluate().isEmpty; i++) {
      await tester.drag(page(), const Offset(0, -700));
      await tester.pumpAndSettle();
    }
    expect(last, findsWidgets);
  });

  testWidgets('a bill was paid last, and cannot be added as an expense', (
    tester,
  ) async {
    final id = await store.addFixed(
      period: april,
      calendar: calendar,
      name: 'Internet',
      planned: 100000,
      categoryId: 'builtin-utilities',
    );
    await store.markPaid(
      id,
      paidAt: DateTime(2027, 4, 5, 12).millisecondsSinceEpoch,
    );
    await open(tester);
    await type(tester, 'inter');
    expect(find.text('1 found. Last time: 5\u00A0Apr, ₹1,000'), findsOneWidget);
    expect(find.text('Add again today'), findsNothing);
  });

  testWidgets('what is searched for often is one tap away', (tester) async {
    for (final day in [2, 5, 8]) {
      await spend(10000, 'Petrol', day: Day(2027, 4, day));
    }
    await spend(4000, 'Chai', category: 'eatingOut');
    await open(tester);
    expect(find.text('Often'), findsOneWidget);
    await tester.tap(find.widgetWithText(ActionChip, 'Petrol'));
    await tester.pumpAndSettle();
    expect(find.textContaining('3 found'), findsOneWidget);
    expect(find.text('Often'), findsNothing);
    // The keyboard would cover what was found.
    expect(hasKeyboard(tester), isFalse);
    expect(tester.widget<TextField>(field()).controller!.text, 'Petrol');
  });

  testWidgets('an expense without a category does not claim to be in Other', (
    tester,
  ) async {
    await store.addEntry(amount: 9000, day: testToday, calendar: calendar);
    await open(tester);
    expect(find.text('No category'), findsOneWidget);
    expect(find.text('Other'), findsNothing);
  });

  testWidgets('the hint is whole or a single word', (tester) async {
    await spend(4000, 'Chai');
    // Every letter of the test font is a wide square.
    await open(tester, size: const Size(1800, 2400));
    expect(find.text('Search notes, bills or amounts'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await open(tester, textScale: 1.3, size: const Size(840, 2400));
    expect(find.text('Search notes, bills or amounts'), findsNothing);
    expect(find.text('Search'), findsOneWidget);
  });

  testWidgets('from elsewhere it opens with the keyboard ready', (
    tester,
  ) async {
    for (var day = 1; day <= 12; day++) {
      await spend(4000, 'Chai $day', day: Day(2027, 4, day));
    }
    await open(tester, path: '/activity?search');
    expect(hasKeyboard(tester), isTrue);
    await tester.drag(find.text('Chai 12').last, const Offset(0, -40));
    await tester.pumpAndSettle();
    expect(hasKeyboard(tester), isFalse);
  });

  testWidgets('a search on one page leaves the other one alone', (
    tester,
  ) async {
    await spend(10000, 'Petrol');
    await spend(4000, 'Chai');
    await open(tester);
    GoRouter.of(tester.element(page())).push<void>('/activity');
    await tester.pumpAndSettle();
    await type(tester, 'chai');
    expect(find.text('Petrol'), findsNothing);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Petrol'), findsOneWidget);
    expect(tester.widget<TextField>(field()).controller!.text, isEmpty);
  });

  testWidgets('more is found while scrolling, and the field is a tap away', (
    tester,
  ) async {
    await db.batch((batch) {
      batch.insertAll(db.entries, [
        for (var i = 0; i < 250; i++)
          EntriesCompanion.insert(
            id: 'e$i',
            monthId: april.id,
            kind: EntryKind.expense,
            amount: 100,
            note: const Value('Bus'),
            day: april.start.addDays(i % 12),
          ),
      ]);
    });
    await open(tester);
    await type(tester, 'bus');
    expect(find.textContaining('250 found'), findsOneWidget);
    expect(find.byTooltip('Search'), findsNothing);
    final first = find.textContaining('1 Apr,');
    for (var i = 0; i < 60 && first.evaluate().isEmpty; i++) {
      await tester.drag(
        find.byType(CustomScrollView).hitTestable(),
        const Offset(0, -500),
      );
      await tester.pumpAndSettle();
    }
    expect(first, findsWidgets);
    await tester.tap(find.byTooltip('Search'));
    await tester.pumpAndSettle();
    expect(hasKeyboard(tester), isTrue);
    expect(find.textContaining('250 found'), findsOneWidget);
  });

  testWidgets('hidden amounts are hidden in the answer as well', (
    tester,
  ) async {
    await spend(150000, 'Petrol', day: Day(2027, 4, 9));
    await SettingsStore(db).setHideAmounts(true);
    await open(tester);
    await type(tester, 'petrol');
    expect(find.text('1 found. Last time: 9\u00A0Apr'), findsOneWidget);
    expect(find.textContaining('₹'), findsNothing);
  });

  for (final scale in [1.0, 2.0]) {
    testWidgets('Activity is accessible at text size $scale', (tester) async {
      final handle = tester.ensureSemantics();
      for (final day in [2, 5, 8]) {
        await spend(10000, 'Petrol', day: Day(2027, 4, day));
      }
      await spend(4000, 'A very long note about ${'something ' * 8}');
      await open(tester, textScale: scale, size: const Size(840, 6000));
      await expectAccessible(tester);
      await type(tester, 'petrol');
      await expectAccessible(tester);
      await type(tester, 'petorl');
      await expectAccessible(tester);
      handle.dispose();
    });
  }

  testWidgets('no name is wrong while the categories are read', (tester) async {
    final id = await spend(10000, '');
    // Neither page has them yet when it opens.
    for (final path in ['/activity', '/entry/$id/back']) {
      await tester.pumpWidget(const SizedBox());
      await pumpApp(tester, DatabaseOpened(db, isNew: false));
      GoRouter.of(tester.element(find.byType(Scaffold).last)).push<void>(path);
      for (var frame = 0; frame < 40; frame++) {
        await tester.pump(const Duration(milliseconds: 10));
        expect(find.text('No category'), findsNothing, reason: path);
      }
      await tester.pumpAndSettle();
      expect(find.text('Transport'), findsWidgets, reason: path);
    }
  });

  testWidgets('a keyboard learns nothing from what is searched', (
    tester,
  ) async {
    await spend(10000, 'Petrol');
    await open(tester);
    final search = tester.widget<TextField>(field());
    expect(search.enableSuggestions, isFalse);
    expect(search.autocorrect, isFalse);
    expect(search.enableIMEPersonalizedLearning, isFalse);
  });
}
