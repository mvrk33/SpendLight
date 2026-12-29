import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendlight/l10n/app_localizations.dart';

/// "1-ാം തീയതി": a sign that needs a letter before it follows a hyphen.
void main() {
  setUpAll(() async {
    for (final (name, file) in [
      ('Poppins', 'Poppins-Regular'),
      ('AnekMalayalam', 'AnekMalayalam'),
    ]) {
      await (FontLoader(name)..addFont(
            File('assets/fonts/$file.ttf')
                .readAsBytes()
                .then(ByteData.sublistView),
          ))
          .load();
    }
  });

  double width(String text) => (TextPainter(
    text: TextSpan(
      text: text,
      style: const TextStyle(
        fontFamily: 'Poppins',
        fontFamilyFallback: ['AnekMalayalam'],
        fontSize: 100,
      ),
    ),
    textDirection: TextDirection.ltr,
  )..layout()).width;

  test('the letters of a day in Malayalam are drawn', () {
    final day = lookupTexts(const Locale('ml')).monthStartDay(1);
    final sign = day.substring(1, day.indexOf(' '));
    final rest = sign.substring(1);
    // As wide as the same signs are behind a letter.
    final wanted = rest.startsWith('ആ')
        ? width(rest)
        : width('ക$rest') - width('ക');
    expect(width(sign) - width('-'), closeTo(wanted, 3));
  });
}
