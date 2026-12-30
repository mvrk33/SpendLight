import 'dart:io';

import 'package:flutter/widgets.dart' show Locale;
import 'package:flutter_test/flutter_test.dart';
import 'package:spendlight/domain/widget_cards.dart';
import 'package:spendlight/l10n/app_localizations.dart';
import 'package:spendlight/state/widget_cards.dart';
import 'package:spendlight/ui/languages.dart';

/// The phone lists the widgets by itself, from files of its own.
void main() {
  const res = 'android/app/src/main/res';

  String nameOf(WidgetKind kind) => kind.name.replaceAllMapped(
    RegExp('[A-Z]'),
    (letter) => '_${letter[0]!.toLowerCase()}',
  );

  String plain(String text) => text
      .replaceAll(r"\'", "'")
      .replaceAll(r'\"', '"')
      .replaceAll('&lt;', '<')
      .replaceAll('&amp;', '&');

  for (final language in spokenLanguages) {
    test('the phone knows each widget by the same words in $language', () {
      final ending = language == 'en' ? '' : '-$language';
      final file = File('$res/values$ending/widget_names.xml');
      final written = {
        for (final match in RegExp(
          '<string name="card_([a-z_]+)">([^<]*)</string>',
        ).allMatches(file.readAsStringSync()))
          match[1]!: plain(match[2]!),
      };
      final texts = lookupTexts(Locale(language));
      expect(written, {
        for (final kind in WidgetKind.values) ...{
          nameOf(kind): widgetNames(texts, kind).name,
          '${nameOf(kind)}_about': widgetNames(texts, kind).about,
        },
      }, reason: 'Run python tool/widget_names.py');
      for (final kind in WidgetKind.values) {
        final folder = 'drawable$ending-nodpi';
        expect(
          File('$res/$folder/preview_${nameOf(kind)}.webp').existsSync(),
          isTrue,
        );
      }
    });
  }

  test('Android and the app have the same widgets', () {
    final manifest = File('android/app/src/main/AndroidManifest.xml')
        .readAsStringSync();
    final kinds = File(
      'android/app/src/main/kotlin/io/github/mvrk33/spendlight/CardPlan.kt',
    ).readAsStringSync();
    for (final kind in WidgetKind.values) {
      final name = kind.name;
      expect(manifest, contains('@xml/card_${nameOf(kind)}"'));
      expect(
        manifest,
        contains('.${name[0].toUpperCase()}${name.substring(1)}Card"'),
      );
      expect(kinds, contains('("$name", "'));
    }
  });
}
