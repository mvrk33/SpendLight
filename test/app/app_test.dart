import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendlight/app/app.dart';
import 'package:spendlight/data/db/app_database.dart';
import 'package:spendlight/data/db/database_home.dart';
import 'package:spendlight/data/providers.dart';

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

Future<FakeOpen> pumpApp(
  WidgetTester tester,
  OpenResult result, {
  double textScale = 1,
  Brightness brightness = Brightness.light,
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
      overrides: [openResultProvider.overrideWith(() => open)],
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

void main() {
  OpenResult opened() => DatabaseOpened(memoryDatabase(), isNew: true);

  testWidgets('opens on Month and switches tabs', (tester) async {
    await pumpApp(tester, opened());
    expect(find.text('Your month starts here'), findsOneWidget);
    await tester.tap(find.text('Plan'));
    await tester.pumpAndSettle();
    expect(find.text('Plan what comes next'), findsOneWidget);
    await tester.tap(find.text('Insights'));
    await tester.pumpAndSettle();
    expect(find.text('Nothing to compare yet'), findsOneWidget);
  });

  testWidgets('a chosen theme is applied and saved', (tester) async {
    final result = opened() as DatabaseOpened;
    await pumpApp(tester, result);
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('True black'));
    await tester.pumpAndSettle();

    final scaffold = tester.element(find.text('True black'));
    expect(Theme.of(scaffold).scaffoldBackgroundColor, const Color(0xFF000000));
    final row = await result.database
        .select(result.database.settings)
        .getSingle();
    expect((row.key, row.value), ('theme', '"black"'));
  });

  testWidgets('data that cannot be opened is explained, never replaced', (
    tester,
  ) async {
    final open = await pumpApp(
      tester,
      const DatabaseUnreadable(UnreadableReason.keyUnavailable, null),
    );
    expect(find.text('Your data could not be opened'), findsOneWidget);
    expect(find.text('Month'), findsNothing);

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
    expect(find.text('Your month starts here'), findsOneWidget);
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
        );
        await expectAccessible(tester);
        await tester.tap(find.byTooltip('Settings'));
        await tester.pumpAndSettle();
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
}
