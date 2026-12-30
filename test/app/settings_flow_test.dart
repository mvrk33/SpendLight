import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendlight/data/db/app_database.dart';
import 'package:spendlight/data/db/database_home.dart';
import 'package:spendlight/data/stores/ledger_store.dart';
import 'package:spendlight/data/stores/settings_store.dart';
import 'package:spendlight/domain/calendar.dart';
import 'package:spendlight/domain/layout_prefs.dart';
import 'package:spendlight/domain/look.dart';
import 'package:spendlight/domain/reminder_plan.dart';
import 'package:spendlight/domain/suggestions.dart';
import 'package:spendlight/ui/cards.dart';
import 'package:spendlight/ui/hero_page.dart';
import 'package:spendlight/ui/icons.dart';
import 'package:spendlight/ui/list_row.dart';
import 'package:spendlight/ui/nav_bar.dart';

import '../ui/show.dart' show findIcon;
import 'pump_app.dart';

final calendar = MonthCalendar(const StartDay(1));
final april = calendar.containing(testToday);

/// A phone that shows its question until [answer] is given.
class _SlowReminders extends FakeReminders {
  final answer = Completer<void>();

  @override
  Future<void> ask() => answer.future;
}

void main() {
  late AppDatabase db;
  late SettingsStore settings;

  setUp(() {
    db = memoryDatabase();
    settings = SettingsStore(db);
  });

  Future<void> openSettings(
    WidgetTester tester, {
    double textScale = 1,
    Size size = const Size(1080, 2400),
    FakeReminders? reminders,
    DateTime Function()? clock,
  }) async {
    await pumpApp(
      tester,
      DatabaseOpened(db, isNew: false),
      textScale: textScale,
      size: size,
      reminders: reminders,
      clock: clock,
    );
    await openMore(tester);
  }

  Future<void> tapText(WidgetTester tester, String text) =>
      reachAndTap(tester, find.text(text));

  Future<SuggestionChoices> choices(WidgetTester tester) =>
      whilePumping(tester, settings.suggestions());

  testWidgets('what is not in the bar stands on tiles', (tester) async {
    await openSettings(tester);
    Finder tile(String name) => find.widgetWithText(SurfaceCard, name);
    for (final name in ['Activity', 'Split', 'Loans', 'Limits']) {
      expect(tile(name), findsOneWidget, reason: name);
    }
    expect(tile('Coming up'), findsNothing);

    await settings.changeTabs((_) => const TabLayout([]));
    await tester.pumpAndSettle();
    expect(tile('Plan'), findsOneWidget);
    await tapText(tester, 'Coming up');
    expect(find.byTooltip('Back'), findsOneWidget);
    expect(find.text('Add a bill'), findsOneWidget);
  });

  group('suggestions', () {
    Finder row(String title) =>
        find.ancestor(of: find.text(title), matching: find.byType(SwitchRow));

    testWidgets('each kind has a switch', (tester) async {
      await openSettings(tester, size: const Size(1080, 4000));
      expect(find.text('All on'), findsOneWidget);
      await tapText(tester, 'Suggestions');
      expect(
        find.byType(SwitchRow),
        findsNWidgets(SuggestionKind.values.length),
      );
      expect(
        tester
            .widgetList<SwitchRow>(find.byType(SwitchRow))
            .every((row) => row.isOn),
        isTrue,
      );
      await tapText(tester, 'Yearly costs');
      expect(tester.widget<SwitchRow>(row('Yearly costs')).isOn, isFalse);
      expect((await choices(tester)).off, {SuggestionKind.yearly});
      await tapText(tester, 'Bill amounts');
      await tapText(tester, 'Yearly costs');
      expect((await choices(tester)).off, {SuggestionKind.amounts});
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('9 on'), findsOneWidget);

      for (final kind in SuggestionKind.values) {
        await settings.changeSuggestions(
          testToday,
          (now) => now.turned(kind, on: false),
        );
      }
      await tester.pumpAndSettle();
      expect(find.text('All off'), findsOneWidget);
    });

    testWidgets('can be asked again, once there was a No', (tester) async {
      const again = 'Ask again about everything I said No to';
      await openSettings(tester, size: const Size(1080, 4000));
      await tapText(tester, 'Suggestions');
      expect(find.text(again), findsNothing);
      await settings.changeSuggestions(
        testToday,
        (now) => now
            .turned(SuggestionKind.range, on: false)
            .sayingNo(SuggestionKind.monthly, 'groceries', testToday),
      );
      await tester.pumpAndSettle();
      await tapText(tester, again);
      expect(
        find.text('Spendlight may ask about these again.'),
        findsOneWidget,
      );
      final now = await choices(tester);
      expect(now.no, isEmpty);
      // What was turned off stays off.
      expect(now.off, {SuggestionKind.range});
      expect(find.text(again), findsNothing);
    });
  });

  testWidgets('the theme is chosen by its picture', (tester) async {
    final handle = tester.ensureSemantics();
    await openSettings(tester);
    await tapText(tester, 'Theme and colours');
    expect(
      tester.getSemantics(find.bySemanticsLabel('Same as phone')),
      isSemantics(isChecked: true, isInMutuallyExclusiveGroup: true),
    );
    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    expect(
      (await whilePumping(tester, settings.watchLook().first)).mode,
      LookMode.dark,
    );
    expect(
      tester.getSemantics(find.bySemanticsLabel('Dark')),
      isSemantics(isChecked: true),
    );
    handle.dispose();
  });

  testWidgets('notifications have a place, and are allowed from there', (
    tester,
  ) async {
    final phone = FakeReminders()..allowed = false;
    await openSettings(tester, reminders: phone, size: const Size(1080, 6000));
    expect(find.text('Off on this phone. Tap to allow them.'), findsOneWidget);
    expect(find.text('Bill reminders'), findsOneWidget);
    await tapText(tester, 'Off on this phone. Tap to allow them.');
    expect(phone.asked, 1);
  });

  testWidgets('the bar on the Tabs page shows what is chosen', (tester) async {
    await openSettings(tester);
    await tapText(tester, 'Tabs');
    Finder shown(String name) =>
        find.descendant(of: find.byType(NavBar), matching: find.text(name));
    expect(shown('Coming up'), findsOneWidget);
    await tester.tap(find.byTooltip('Take Coming up out'));
    await tester.pumpAndSettle();
    expect(shown('Coming up'), findsNothing);
    await reachAndTap(tester, find.byTooltip('Add Activity'));
    expect(shown('Activity'), findsOneWidget);
  });

  testWidgets('rows can be dragged into another order', (tester) async {
    await openSettings(tester);
    await tapText(tester, 'Home page');
    final grips = findIcon(AppIcon.grip);
    final drag = await tester.startGesture(tester.getCenter(grips.first));
    await tester.pump(const Duration(milliseconds: 100));
    for (var i = 0; i < 10; i++) {
      await drag.moveBy(const Offset(0, 30));
      await tester.pump(const Duration(milliseconds: 50));
    }
    await drag.up();
    await tester.pumpAndSettle();
    final layout = await whilePumping(
      tester,
      settings.watchMonthLayout().first,
    );
    expect(layout.order.last, MonthSection.bills);
    expect(find.text('Coming up: now 5 of 5'), findsOneWidget);
  });

  testWidgets('a reminder is shown the way the phone will show it', (
    tester,
  ) async {
    await LedgerStore(db).addFixed(
      period: april,
      calendar: calendar,
      name: 'Rent',
      planned: 1800000,
      categoryId: 'builtin-home',
      dueDay: 20,
    );
    await settings.setReminders(const ReminderSettings(isOn: true));
    await openSettings(tester);
    await tapText(tester, 'Bill reminders');
    expect(find.text('1 bill due 20 Apr'), findsOneWidget);
    expect(find.textContaining('Rent'), findsNothing);
    await settings.setReminders(
      const ReminderSettings(isOn: true, detail: ReminderDetail.amounts),
    );
    await tester.pumpAndSettle();
    expect(find.text('Rent ₹18,000'), findsOneWidget);
    // Why the amounts are missing is said where they were chosen.
    final hidden = find.textContaining('reminders show only the names');
    expect(hidden, findsNothing);
    await settings.setHideAmounts(true);
    await tester.pumpAndSettle();
    expect(find.textContaining('18,000'), findsNothing);
    await tester.scrollUntilVisible(
      hidden,
      200,
      scrollable: find.byType(Scrollable).hitTestable().first,
    );
  });

  testWidgets('a reminder that has come today is not the next one', (
    tester,
  ) async {
    await LedgerStore(db).addFixed(
      period: april,
      calendar: calendar,
      name: 'Rent',
      planned: 1800000,
      categoryId: 'builtin-home',
      dueDay: 13,
    );
    await settings.setReminders(
      const ReminderSettings(isOn: true, newMonth: false),
    );
    var now = DateTime(2027, 4, 12, 8);
    await openSettings(tester, clock: () => now);
    await tapText(tester, 'Bill reminders');
    expect(find.textContaining('Next reminder: 12 Apr'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    now = DateTime(2027, 4, 12, 10);
    await tapText(tester, 'Bill reminders');
    expect(find.textContaining('Next reminder: 12 Apr'), findsNothing);
  });

  testWidgets('the phone is asked again even if the page was left meanwhile', (
    tester,
  ) async {
    final phone = _SlowReminders()..allowed = false;
    await openSettings(tester, reminders: phone);
    await tapText(tester, 'Bill reminders');
    await tapText(tester, 'Remind me of bills');
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('On, but blocked by your phone'), findsOneWidget);
    phone.allowed = true;
    phone.answer.complete();
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('On, but blocked by your phone'), findsNothing);
  });

  testWidgets('an own colour can be saved from above the keyboard', (
    tester,
  ) async {
    await openSettings(tester);
    await tapText(tester, 'Theme and colours');
    await reachAndTap(tester, find.text('Your own').first);
    await tester.showKeyboard(find.byType(TextField));
    tester.view.viewInsets = const FakeViewPadding(bottom: 270 * 2.625);
    await tester.enterText(find.byType(TextField), '#FF0000');
    await tester.pumpAndSettle();
    // What becomes of a colour that cannot be used is in sight as well.
    final said = find.textContaining('too close to the colour');
    expect(said.hitTestable(), findsOneWidget);
    final save = find.text('Save').hitTestable();
    await tester.tap(save);
    await tester.tap(save, warnIfMissed: false);
    tester.view.viewInsets = FakeViewPadding.zero;
    await tester.pumpAndSettle();
    // Only that one page has closed.
    expect(find.text('Theme and colours'), findsOneWidget);
    final look = await whilePumping(tester, settings.watchLook().first);
    expect(look.accent, isNotNull);
  });

  testWidgets('the button in the colour preview keeps its word on one line', (
    tester,
  ) async {
    await openSettings(tester, textScale: 2, size: const Size(840, 1680));
    await tapText(tester, 'Theme and colours');
    await reachAndTap(tester, find.text('Your own').first);
    final word = tester.getSize(find.text('Save').first);
    expect(word.width, greaterThan(word.height));
  });

  for (final (name, size, scale) in [
    ('a small phone with large text', const Size(840, 1680), 2.0),
    ('landscape', const Size(1680, 945), 1.0),
    ('a tablet', const Size(3360, 2100), 1.0),
  ]) {
    testWidgets('all pages fit on $name', (tester) async {
      await openSettings(tester, textScale: scale, size: size);
      for (final page in [
        'Categories',
        'Bill reminders',
        'Suggestions',
        'Theme and colours',
        'Home page',
        'Tabs',
        'About',
      ]) {
        await tapText(tester, page);
        expect(find.byType(HeroPage), findsOneWidget);
        for (final card in find.byType(SurfaceCard).evaluate()) {
          expect(card.size!.width, lessThanOrEqualTo(720));
        }
        await tester.drag(
          find.byType(Scrollable).hitTestable().first,
          const Offset(0, -900),
          warnIfMissed: false,
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        await tester.pageBack();
        await tester.pumpAndSettle();
      }
      await tapText(tester, 'Month starts on');
      expect(find.bySemanticsLabel('Day 1'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
