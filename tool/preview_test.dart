/// Draws the main screens to `build/previews`, with sample data and real fonts,
/// so a design can be looked at without a phone.
///
/// Run with: flutter test tool/preview_test.dart
///
/// Add --dart-define=README=true to renew the pictures in the README as well.
library;

import 'dart:io';
import 'dart:ui' as ui;

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendlight/data/db/database_home.dart';
import 'package:spendlight/data/security/app_lock.dart';
import 'package:spendlight/data/stores/goal_store.dart';
import 'package:spendlight/data/stores/ledger_store.dart';
import 'package:spendlight/domain/calendar.dart';
import 'package:spendlight/domain/models.dart';

import '../test/app/pump_app.dart';
import '../test/data/memory_key_vault.dart';

/// The screens that the README shows, by the name of their preview.
const _inReadme = {
  '2-month': 'month',
  '3-add': 'add',
  '7-new-month': 'new-month',
  '11-plan': 'plan',
  '14-goal': 'goal',
  '16-insights': 'insights',
};
const _isForReadme = bool.fromEnvironment('README');

Future<void> loadFonts() async {
  final root = Platform.environment['FLUTTER_ROOT']!;
  final folder = '$root/bin/cache/artifacts/material_fonts';
  for (final (family, files) in [
    ('Anek', ['assets/fonts/AnekLatin.ttf']),
    // For letters that the font of the app does not have.
    (
      'Roboto',
      [
        for (final weight in ['Regular', 'Medium', 'Bold'])
          '$folder/Roboto-$weight.ttf',
      ],
    ),
    ('MaterialIcons', ['$folder/MaterialIcons-Regular.otf']),
  ]) {
    final loader = FontLoader(family);
    for (final file in files) {
      loader.addFont(File(file).readAsBytes().then(ByteData.sublistView));
    }
    await loader.load();
  }
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  setUpAll(loadFonts);

  for (final brightness in Brightness.values) {
    testWidgets('previews in ${brightness.name}', (tester) async {
      // Tests draw every shadow as a hard shape otherwise.
      debugDisableShadows = false;
      final db = memoryDatabase();
      final store = LedgerStore(db);
      final calendar = MonthCalendar(const StartDay(1));
      final month = calendar.containing(testToday);

      Future<void> shoot(String name) async {
        // The whole screen, including sheets above the page.
        final view = tester.binding.renderViews.first;
        final layer = view.debugLayer! as OffsetLayer;
        await tester.runAsync(() async {
          final image = await layer.toImage(view.paintBounds, pixelRatio: 0.6);
          final png = await image.toByteData(format: ui.ImageByteFormat.png);
          final shown = _isForReadme ? _inReadme[name] : null;
          for (final path in [
            'build/previews/$name-${brightness.name}.png',
            if (shown != null)
              'docs/images/screens/$shown-${brightness.name}.png',
          ]) {
            final file = File(path);
            await file.create(recursive: true);
            await file.writeAsBytes(png!.buffer.asUint8List());
          }
        });
      }

      /// An offer to undo would cover part of the page.
      Future<void> clearMessages() async {
        ScaffoldMessenger.of(tester.element(find.byType(Scaffold).last))
            .clearSnackBars();
        await tester.pumpAndSettle();
      }

      final vault = MemoryKeyVault();
      await pumpApp(
        tester,
        DatabaseOpened(db, isNew: true),
        brightness: brightness,
        isSetUp: false,
      );
      await shoot('00-welcome');
      await tester.tap(find.text('Start'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField), '60,000');
      await tester.pumpAndSettle();
      await shoot('01-setup-salary');
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Rent'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField), '18,000');
      await tester.pumpAndSettle();
      await shoot('02-setup-bills');
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      await shoot('03-setup-lock');
      await tester.pumpWidget(const SizedBox());

      await quickLock(vault).setPin(
        '135790',
        const LockSettings(useBiometrics: true, delay: Duration(minutes: 1)),
      );
      await pumpApp(
        tester,
        DatabaseOpened(db, isNew: false),
        brightness: brightness,
        vault: vault,
      );
      await tester.tap(find.widgetWithText(InkWell, '1'));
      await tester.tap(find.widgetWithText(InkWell, '3'));
      await tester.pumpAndSettle();
      await shoot('04-lock');
      await tester.pumpWidget(const SizedBox());

      await pumpApp(
        tester,
        DatabaseOpened(db, isNew: false),
        brightness: brightness,
      );
      await shoot('1-empty');

      await store.setSalary(6000000, period: month, onlyThisMonth: false);
      for (final (name, amount, day, category) in [
        ('Rent', 1800000, 5, 'home'),
        ('Car loan', 700000, 10, 'loans'),
        ('Internet', 100000, 15, 'utilities'),
        ('Electricity', 250000, 18, 'utilities'),
        ('Parents', 350000, 20, 'family'),
      ]) {
        final id = await store.addFixed(
          period: month,
          calendar: calendar,
          name: name,
          planned: amount,
          categoryId: 'builtin-$category',
          dueDay: day,
        );
        if (day <= 10) await store.markPaid(id);
      }
      for (final (amount, day, category, note) in [
        (245000, 3, 'groceries', 'Monthly groceries'),
        (62000, 9, 'eatingOut', ''),
        (18050, 11, 'transport', ''),
        (124900, 11, 'shopping', 'Running shoes'),
        (9000, 12, 'eatingOut', 'Coffee with Anu'),
      ]) {
        await store.addEntry(
          amount: amount,
          day: Day(2027, 4, day),
          calendar: calendar,
          categoryId: 'builtin-$category',
          note: note,
        );
      }
      await tester.pumpAndSettle();
      await shoot('2-month');

      await tester.tap(find.byTooltip('Add expense'));
      await tester.pumpAndSettle();
      for (final key in ['1', '8', '0']) {
        await tester.tap(find.widgetWithText(InkWell, key).last);
      }
      await tester.pumpAndSettle();
      await shoot('3-add');
      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('All bills'));
      await tester.pumpAndSettle();
      await shoot('4-bills');
      await tester.pageBack();
      await tester.pumpAndSettle();

      final goals = GoalStore(db);
      for (final (name, type, target, opening, date, monthly) in [
        ('Rainy day', GoalType.emergency, 9000000, 2000000, null, 300000),
        ('Goa trip', GoalType.trip, 2400000, 600000, Day(2027, 8, 10), null),
        ('Mum\'s birthday', GoalType.gift, 500000, 0, Day(2027, 6, 2), null),
        ('New phone', GoalType.want, 4500000, 0, null, 500000),
      ]) {
        await goals.add(
          name: name,
          type: type,
          target: target,
          opening: opening,
          date: date,
          monthly: monthly,
        );
      }
      await goals.setMonthlyAmount(1000000, period: month);
      await goals.setLimits({
        'need': 3000000,
        'want': 150000,
        'builtin-groceries': 400000,
      }, period: month);
      await tester.pumpAndSettle();
      await shoot('10-month-goals');
      await tester.tap(find.text('Plan'));
      await tester.pumpAndSettle();
      await shoot('11-plan');
      await tester.drag(
        find.byType(CustomScrollView).last,
        const Offset(0, -900),
      );
      await tester.pumpAndSettle();
      await shoot('12-plan-limits');
      await tester.drag(
        find.byType(CustomScrollView).last,
        const Offset(0, 900),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.textContaining('Set aside'));
      await tester.pumpAndSettle();
      await shoot('13-set-aside');
      await tester.tap(find.textContaining('Set aside').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Goa trip'));
      await tester.pumpAndSettle();
      await clearMessages();
      await shoot('14-goal');
      await tester.tap(find.byTooltip('More'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Edit goal'));
      await tester.pumpAndSettle();
      await shoot('15-goal-edit');
      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();
      await tester.pageBack();
      await tester.pumpAndSettle();
      // Earlier months, so that the charts have something to show.
      for (var back = 1; back <= 5; back++) {
        final period = calendar.step(month, -back);
        await store.addFixed(
          period: period,
          calendar: calendar,
          name: 'Rent',
          planned: 1800000 + back * 60000,
          categoryId: 'builtin-home',
        );
        await store.startMonth(period: period, copy: const []);
        for (var day = 1; day <= 28; day += 3) {
          await store.addEntry(
            amount: 40000 + (day * back * 7919) % 90000,
            day: period.start.addDays(day - 1),
            calendar: calendar,
            categoryId: day.isEven ? 'builtin-fun' : 'builtin-groceries',
          );
        }
        await goals.setAside(
          {(await goals.all(month)).first.goal.id: 500000 + back * 90000},
          period: period,
          day: period.start,
        );
      }
      await tester.tap(find.text('Insights'));
      await tester.pumpAndSettle();
      await clearMessages();
      await shoot('16-insights');
      await tester.drag(
        find.byType(CustomScrollView).last,
        const Offset(0, -760),
      );
      await tester.pumpAndSettle();
      await shoot('17-insights-pace');
      await tester.drag(
        find.byType(CustomScrollView).last,
        const Offset(0, -900),
      );
      await tester.pumpAndSettle();
      await shoot('18-insights-trend');
      await tester.tap(find.byTooltip('Settings'));
      await tester.pumpAndSettle();
      await shoot('20-settings');
      for (final (page, name) in [
        ('Theme and colours', '21-look'),
        ('Tabs', '23-tabs'),
        ('Month screen', '24-month-layout'),
        ('Adding expenses', '25-adding'),
        ('Activity', '26-activity'),
      ]) {
        await reachAndTap(tester, find.text(page));
        await shoot(name);
        if (name == '21-look') {
          await tester.tap(find.text('Teal'));
          await tester.tap(find.text('Sage'));
          await tester.pumpAndSettle();
          await shoot('21-look-teal');
          await tester.tap(find.text('Your own').first);
          await tester.pumpAndSettle();
          await shoot('22-colour');
          await tester.pageBack();
          await tester.pumpAndSettle();
          await reachAndTap(tester, find.text('Back to the original colours'));
        }
        await tester.pageBack();
        await tester.pumpAndSettle();
      }
      await reachAndTap(tester, find.text('Bill reminders'));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(Switch).first);
      await tester.pumpAndSettle();
      await shoot('19-reminders');
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.tap(find.text('Month'));
      await tester.pumpAndSettle();

      await store.addEntry(
        amount: 3500000,
        day: testToday,
        calendar: calendar,
        categoryId: 'builtin-fun',
      );
      await tester.pumpAndSettle();
      await shoot('5-over');

      await tester.tap(find.byTooltip('Next month'));
      await tester.pumpAndSettle();
      await shoot('6-next');
      await tester.tap(find.text('Set up May'));
      await tester.pumpAndSettle();
      await shoot('7-new-month');
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Settings'));
      await tester.pumpAndSettle();
      await shoot('8-settings');
      await reachAndTap(tester, find.text('Categories'));
      await tester.pumpAndSettle();
      await shoot('9-categories');
      debugDisableShadows = true;
    });
  }
}
