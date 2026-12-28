import 'dart:async';

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendlight/data/db/app_database.dart';
import 'package:spendlight/data/db/database_home.dart';
import 'package:spendlight/ui/languages.dart';
import 'package:spendlight/ui/money_card.dart';

import '../../tool/preview_test.dart' show loadFonts;
import 'pump_app.dart';

/// Words on the coloured cards of the settings, in the real fonts.
void main() {
  late AppDatabase db;

  setUpAll(loadFonts);
  setUp(() => db = memoryDatabase());

  for (final language in spokenLanguages) {
    testWidgets('settings with a picture keep their words whole in $language', (
      tester,
    ) async {
      for (final (size, scales) in [
        (const Size(320, 640), [1.0, 2.0]),
        (const Size(390, 844), [1.3]),
      ]) {
        for (final scale in scales) {
          await tester.pumpWidget(const SizedBox());
          await pumpApp(
            tester,
            DatabaseOpened(db, isNew: false),
            language: FakeLanguage()..chosen = language,
            textScale: scale,
            size: size * 2.625,
            homeWidget: FakeHomeWidget(),
          );
          for (final path in ['look', 'widget', 'lock', 'reminders']) {
            final router = GoRouter.of(
              tester.element(find.byType(Scaffold).first),
            );
            unawaited(router.push('/settings/$path'));
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull);
            expect(
              [
                for (final text in tester.renderObjectList<RenderParagraph>(
                  find.descendant(
                    of: find.byType(MoneyCard),
                    matching: find.byType(RichText),
                  ),
                ))
                  if (text.didExceedMaxLines ||
                      text.getMinIntrinsicWidth(double.infinity) >
                          text.size.width + 0.5)
                    text.text.toPlainText(),
              ],
              isEmpty,
              reason: '$path, ${size.width} at $scale',
            );
            router.pop();
            await tester.pumpAndSettle();
          }
        }
      }
    });
  }
}
