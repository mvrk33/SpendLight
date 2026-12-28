import 'dart:io';

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendlight/domain/layout_prefs.dart';
import 'package:spendlight/l10n/app_localizations.dart';
import 'package:spendlight/ui/buttons.dart';
import 'package:spendlight/ui/languages.dart';
import 'package:spendlight/ui/nav_bar.dart';
import 'package:spendlight/ui/palette.dart';
import 'package:spendlight/ui/scripts.dart';
import 'package:spendlight/ui/tab_look.dart';
import 'package:spendlight/ui/text_styles.dart';
import 'package:spendlight/ui/theme.dart';

import 'arb_checks.dart';

/// Whether the words of every language have room on the smallest phone. In the
/// real fonts, because the ones for tests have letters of one width.
void main() {
  setUpAll(() async {
    for (final font in {
      fontName,
      for (final script in Script.values) ...script.fonts,
    }) {
      final file = font == fontName ? 'AnekLatin' : font;
      final loader = FontLoader(font)
        ..addFont(
          File('assets/fonts/$file.ttf')
              .readAsBytes()
              .then(ByteData.sublistView),
        );
      await loader.load();
    }
  });

  // Every word on a large button. Those with an amount or a name in it are left
  // to the pictures of the pages.
  final onButtons = {
    for (final file in Directory('lib/features').listSync(recursive: true))
      if (file is File && file.path.endsWith('.dart'))
        for (final button in RegExp(
          r'MainButton\(([^;]*?)onPressed',
        ).allMatches(file.readAsStringSync()))
          for (final key in RegExp(
            r'texts\.(\w+)\b(?!\()',
          ).allMatches(button[1]!))
            key[1]!,
  };

  Future<void> show(
    WidgetTester tester,
    String language,
    Widget child,
    double scale,
  ) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(320, 640);
    addTearDown(tester.view.reset);
    tester.platformDispatcher.textScaleFactorTestValue = scale;
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await tester.pumpWidget(
      MaterialApp(
        theme: themeFor(Palette.day, script: Script.of(language)),
        locale: appLocale(chosen: language, country: 'IN'),
        localizationsDelegates: Texts.localizationsDelegates,
        supportedLocales: [appLocale(chosen: language, country: 'IN')],
        home: child,
      ),
    );
    await tester.pumpAndSettle();
  }

  /// The words that are cut, or broken within a word.
  List<String> tooLong(WidgetTester tester) => [
    for (final text in tester.renderObjectList<RenderParagraph>(
      find.byType(RichText),
    ))
      if (text.didExceedMaxLines ||
          text.getMinIntrinsicWidth(double.infinity) > text.size.width + 0.5)
        text.text.toPlainText(),
  ];

  test('there are buttons to check', () {
    expect(onButtons, containsAll(['save', 'next', 'cancel', 'setupStart']));
    expect(textsOf('en').keys, containsAll(onButtons));
  });

  for (final language in spokenLanguages) {
    testWidgets('large buttons have room in $language', (tester) async {
      // A text that is still missing is shown in English.
      final texts = {...textsOf('en'), ...textsOf(language)};
      for (final scale in [1.0, 1.3, 2.0]) {
        await show(
          tester,
          language,
          Scaffold(
            body: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 22),
              child: Column(
                children: [
                  for (final key in onButtons)
                    MainButton(texts[key]!, onPressed: () {}),
                ],
              ),
            ),
          ),
          scale,
        );
        expect(find.byType(MainButton), findsNWidgets(onButtons.length));
        expect(tooLong(tester), isEmpty, reason: 'at $scale');
        // More lines than these would hardly look like a button.
        final most = switch (scale) {
          1 => 2,
          1.3 => 3,
          _ => 4,
        };
        expect(
          [
            for (final text in tester.renderObjectList<RenderParagraph>(
              find.byType(RichText),
            ))
              if (text.size.height >
                  (most + 0.5) * text.getMaxIntrinsicHeight(double.infinity))
                text.text.toPlainText(),
          ],
          isEmpty,
          reason: 'at $scale',
        );
      }
    });

    testWidgets('two buttons beside each other have room in $language', (
      tester,
    ) async {
      final texts = lookupTexts(Locale(language));
      for (final (other, main) in [
        (texts.cancel, texts.restore),
        (texts.debtBorrowed, texts.debtLent),
        (texts.goalTakeOutShort, texts.goalAdd),
        (texts.cancel, texts.saveAmount('₹1,25,000')),
      ]) {
        for (final scale in [1.0, 1.3, 2.0]) {
          await show(
            tester,
            language,
            Scaffold(
              body: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 22),
                child: Column(
                  children: [
                    TwoButtons(
                      other: MainButton(other, onPressed: () {}),
                      main: MainButton(main, onPressed: () {}),
                    ),
                  ],
                ),
              ),
            ),
            scale,
          );
          expect(tooLong(tester), isEmpty, reason: 'at $scale');
        }
      }
    });

    testWidgets('the bar has room in $language', (tester) async {
      final texts = lookupTexts(Locale(language));
      for (final scale in [1.0, 2.0]) {
        await show(
          tester,
          language,
          Scaffold(
            bottomNavigationBar: NavBar(
              tabs: [
                (icon: tabIcon(AppTab.plan), name: texts.tabMonth),
                for (final tab in AppTab.values.take(3))
                  (icon: tabIcon(tab), name: tabName(texts, tab)),
              ],
              selected: 0,
              onSelected: (_) {},
              onAdd: () {},
            ),
          ),
          scale,
        );
        expect(tooLong(tester), isEmpty, reason: 'at $scale');
      }
    });
  }
}
