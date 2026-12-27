/// Draws the main screens to `build/previews`, with sample data and real fonts,
/// so a design can be looked at without a phone.
///
/// Run with: flutter test tool/preview_test.dart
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
import 'package:spendlight/data/stores/ledger_store.dart';
import 'package:spendlight/domain/calendar.dart';

import '../test/app/pump_app.dart';
import '../test/data/memory_key_vault.dart';

Future<void> loadFonts() async {
  final root = Platform.environment['FLUTTER_ROOT']!;
  final folder = '$root/bin/cache/artifacts/material_fonts';
  for (final (family, files) in [
    ('Roboto', ['Roboto-Regular.ttf', 'Roboto-Medium.ttf', 'Roboto-Bold.ttf']),
    ('MaterialIcons', ['MaterialIcons-Regular.otf']),
  ]) {
    final loader = FontLoader(family);
    for (final file in files) {
      loader.addFont(
        File('$folder/$file').readAsBytes().then(ByteData.sublistView),
      );
    }
    await loader.load();
  }
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  setUpAll(loadFonts);

  for (final brightness in Brightness.values) {
    testWidgets('previews in ${brightness.name}', (tester) async {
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
          final file = File('build/previews/$name-${brightness.name}.png');
          await file.create(recursive: true);
          await file.writeAsBytes(png!.buffer.asUint8List());
        });
      }

      final vault = MemoryKeyVault();
      await pumpApp(
        tester,
        DatabaseOpened(db, isNew: true),
        brightness: brightness,
        isSetUp: false,
      );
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

      await tester.tap(find.text('See all'));
      await tester.pumpAndSettle();
      await shoot('4-bills');
      await tester.pageBack();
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
      await tester.tap(find.text('Categories'));
      await tester.pumpAndSettle();
      await shoot('9-categories');
    });
  }
}
