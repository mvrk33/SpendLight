/// Draws what the phone shows for each widget in its own list, in every language,
/// to `build/widget_previews`.
///
/// Run with: flutter test tool/widget_previews_test.dart
/// Then python tool/widget_previews.py puts them where Android finds them.
library;

import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendlight/domain/widget_cards.dart';
import 'package:spendlight/features/settings/widget_samples.dart';
import 'package:spendlight/l10n/app_localizations.dart';
import 'package:spendlight/ui/dates.dart';
import 'package:spendlight/ui/languages.dart';
import 'package:spendlight/ui/money_format.dart';
import 'package:spendlight/ui/palette.dart';
import 'package:spendlight/ui/scripts.dart';
import 'package:spendlight/ui/theme.dart';
import 'package:spendlight/ui/widget_picture.dart';

import 'preview/stage.dart' show loadFonts;

const _sharpness = 1.5;

void main() {
  setUpAll(loadFonts);

  for (final language in spokenLanguages) {
    testWidgets('widgets in $language', (tester) async {
      writePlainDigits();
      tester.view
        ..physicalSize = const Size(400, 400)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final format = MoneyFormat('INR', const Locale('en', 'IN'));
      for (final kind in WidgetKind.values) {
        final key = GlobalKey();
        await tester.pumpWidget(
          MaterialApp(
            debugShowCheckedModeBanner: false,
            localizationsDelegates: Texts.localizationsDelegates,
            supportedLocales: dateRegions,
            locale: Locale(language, 'IN'),
            theme: themeFor(Palette.day, script: Script.of(language)),
            home: Material(
              type: MaterialType.transparency,
              child: Center(
                child: RepaintBoundary(
                  key: key,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(22),
                    child: SizedBox.fromSize(
                      size: WidgetPicture.sizeOf(kind),
                      child: WidgetSample(kind, format: format),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pump();
        await tester.runAsync(() async {
          for (final image in find.byType(Image).evaluate()) {
            await precacheImage((image.widget as Image).image, image);
          }
        });
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        final boundary =
            key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        await tester.runAsync(() async {
          final image = await boundary.toImage(pixelRatio: _sharpness);
          final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
          File('build/widget_previews/$language/${kind.name}.png')
            ..createSync(recursive: true)
            ..writeAsBytesSync(bytes!.buffer.asUint8List());
          image.dispose();
        });
      }
    });
  }
}
