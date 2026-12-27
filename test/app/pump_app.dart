import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendlight/app/app.dart';
import 'package:spendlight/data/db/app_database.dart';
import 'package:spendlight/data/db/database_home.dart';
import 'package:spendlight/domain/calendar.dart';
import 'package:spendlight/state/providers.dart';

/// Day 12 of a 30-day month, as in the plan's example.
final testToday = Day(2027, 4, 12);

AppDatabase memoryDatabase() => AppDatabase(
  DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true),
);

class FakeOpen extends OpenResultNotifier {
  FakeOpen(this.result);

  final OpenResult result;
  int freshStarts = 0;

  @override
  Future<OpenResult> build() async => result;

  @override
  Future<void> startFresh() async {
    freshStarts++;
    state = AsyncData(DatabaseOpened(memoryDatabase(), isNew: true));
  }
}

class FixedToday extends TodayNotifier {
  @override
  Day build() => testToday;
}

Future<FakeOpen> pumpApp(
  WidgetTester tester,
  OpenResult result, {
  double textScale = 1,
  Brightness brightness = Brightness.light,
  Locale locale = const Locale('en', 'IN'),
}) async {
  tester.platformDispatcher
    ..textScaleFactorTestValue = textScale
    ..platformBrightnessTestValue = brightness;
  addTearDown(tester.platformDispatcher.clearAllTestValues);
  tester.view
    ..physicalSize = const Size(1080, 2400)
    ..devicePixelRatio = 2.625;
  addTearDown(tester.view.reset);

  final open = FakeOpen(result);
  await tester.pumpWidget(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [
        openResultProvider.overrideWith(() => open),
        todayProvider.overrideWith(FixedToday.new),
        deviceLocaleProvider.overrideWithValue(locale),
      ],
      child: const SpendlightApp(),
    ),
  );
  await tester.pumpAndSettle();
  return open;
}

Future<void> expectAccessible(WidgetTester tester) async {
  await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
  await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
  await expectLater(tester, meetsGuideline(textContrastGuideline));
}
