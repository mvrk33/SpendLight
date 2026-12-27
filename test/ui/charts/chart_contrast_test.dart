import 'package:flutter_test/flutter_test.dart';
import 'package:spendlight/ui/palette.dart';

import 'chart_samples.dart';

/// Without the real letters. Every letter of a test is a solid box, so the
/// colours are measured, not the soft edges of thin letters.
void main() {
  for (final (name, palette) in [
    ('night', Palette.night),
    ('day', Palette.day),
    ('black', Palette.black),
  ]) {
    testWidgets('all words can be read, $name', (tester) async {
      final handle = tester.ensureSemantics();
      for (final asTable in [false, true]) {
        setSize(tester, 600, 3000);
        await tester.pumpWidget(
          chartPage(everything(asTable: asTable), palette: palette),
        );
        await expectLater(tester, meetsGuideline(textContrastGuideline));
      }
      handle.dispose();
    });
  }
}
