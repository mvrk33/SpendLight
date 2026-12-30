import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendlight/data/db/database_home.dart';
import 'package:spendlight/domain/look.dart';
import 'package:spendlight/features/month/month_screen.dart';

import 'pump_app.dart';

void main() {
  OpenResult opened() => DatabaseOpened(memoryDatabase(), isNew: true);

  testWidgets('opens on Month and switches tabs', (tester) async {
    await pumpApp(tester, opened());
    expect(find.text('Add salary'), findsOneWidget);
    await tester.tap(find.text('Plan'));
    await tester.pumpAndSettle();
    expect(
      find.text('Choose how much goes to goals each month.'),
      findsOneWidget,
    );
    await openInsights(tester);
    expect(find.text('Nothing to compare yet'), findsOneWidget);
  });

  testWidgets('a chosen theme is applied and saved', (tester) async {
    final result = opened() as DatabaseOpened;
    await pumpApp(tester, result);
    await openMore(tester);
    await reachAndTap(tester, find.text('Theme and colours'));
    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    await reachAndTap(tester, find.text('True black'));

    final scaffold = tester.element(find.text('True black'));
    expect(Theme.of(scaffold).scaffoldBackgroundColor, const Color(0xFF000000));
    final rows = await result.database.select(result.database.settings).get();
    expect(
      Look.fromStored(
        jsonDecode(rows.singleWhere((r) => r.key == 'look').value),
      ),
      const Look(mode: LookMode.dark, trueBlack: true),
    );
  });

  testWidgets('data that cannot be opened is explained, never replaced', (
    tester,
  ) async {
    final open = await pumpApp(
      tester,
      const DatabaseUnreadable(UnreadableReason.keyUnavailable, null),
    );
    expect(find.text('Your data did not open'), findsOneWidget);
    expect(find.text('Home'), findsNothing);

    await tester.tap(find.text('Start fresh'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(open.freshStarts, 0);

    await tester.tap(find.text('Start fresh'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start fresh').last);
    await tester.pumpAndSettle();
    expect(open.freshStarts, 1);
    expect(find.text('Add salary'), findsOneWidget);
  });

  testWidgets('newer data does not offer to start fresh', (tester) async {
    await pumpApp(
      tester,
      const DatabaseUnreadable(UnreadableReason.newerVersion, null),
    );
    expect(find.text('Start fresh'), findsNothing);
  });

  for (final brightness in Brightness.values) {
    for (final scale in [1.0, 2.0]) {
      testWidgets('is accessible in ${brightness.name} at ${scale}x text', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        await pumpApp(
          tester,
          opened(),
          textScale: scale,
          brightness: brightness,
          // Nothing half below the bar, where it fades out.
          size: const Size(1080, 6000),
        );
        await expectAccessible(tester);
        await openMore(tester);
        await expectAccessible(tester);
        handle.dispose();
      });

      testWidgets('recovery is accessible in ${brightness.name} at ${scale}x', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        await pumpApp(
          tester,
          const DatabaseUnreadable(UnreadableReason.keyUnavailable, null),
          textScale: scale,
          brightness: brightness,
        );
        await expectAccessible(tester);
        handle.dispose();
      });
    }
  }

  for (final page in ['/erase', '/settings/lock', '/nowhere']) {
    testWidgets('no other app chooses the first page: $page', (tester) async {
      tester.platformDispatcher.defaultRouteNameTestValue = page;
      addTearDown(tester.platformDispatcher.clearDefaultRouteNameTestValue);
      await pumpApp(tester, opened());
      expect(find.byType(MonthScreen), findsOneWidget);
    });
  }
}
