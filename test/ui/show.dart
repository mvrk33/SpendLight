import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendlight/l10n/app_localizations.dart';
import 'package:spendlight/ui/dates.dart';
import 'package:spendlight/ui/icons.dart';
import 'package:spendlight/ui/palette.dart';
import 'package:spendlight/ui/theme.dart';

/// Shows [home] on a phone of this size.
Future<void> show(
  WidgetTester tester,
  Widget home, {
  double width = 390,
  double height = 844,
  double textScale = 1,
  bool isDark = false,
  bool isCalm = false,
  double bottom = 0,
  TextDirection direction = TextDirection.ltr,
}) async {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = Size(width, height)
    ..padding = FakeViewPadding(top: 40, bottom: bottom)
    ..viewPadding = FakeViewPadding(top: 40, bottom: bottom);
  addTearDown(tester.view.reset);
  tester.platformDispatcher
    ..textScaleFactorTestValue = textScale
    ..accessibilityFeaturesTestValue = FakeAccessibilityFeatures(
      disableAnimations: isCalm,
    );
  addTearDown(tester.platformDispatcher.clearAllTestValues);
  await tester.pumpWidget(
    MaterialApp(
      theme: themeFor(isDark ? Palette.night : Palette.day),
      localizationsDelegates: Texts.localizationsDelegates,
      locale: dateRegions.first,
      supportedLocales: dateRegions,
      builder: (context, child) =>
          Directionality(textDirection: direction, child: child!),
      home: home,
    ),
  );
  await tester.pumpAndSettle();
}

/// Finds an icon of the app, the way `find.byIcon` finds those of Material.
Finder findIcon(AppIcon icon) =>
    find.byWidgetPredicate((w) => w is LineIcon && w.icon == icon);

Future<void> expectAccessible(WidgetTester tester) async {
  expect(tester.takeException(), isNull);
  await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
  await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
  await expectLater(tester, meetsGuideline(textContrastGuideline));
}
