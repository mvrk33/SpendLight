import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendlight/ui/balanced_text.dart';

import 'show.dart';

/// Letters of tests are as wide as they are high.
const _style = TextStyle(fontSize: 10, height: 1);

void main() {
  Future<void> pump(
    WidgetTester tester,
    String text, {
    double width = 200,
    TextAlign? align,
    int? maxLines,
    TextDirection direction = TextDirection.ltr,
  }) => show(
    tester,
    direction: direction,
    Align(
      alignment: Alignment.topLeft,
      child: SizedBox(
        width: width,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Balanced(
              child: Text(
                text,
                style: _style,
                textAlign: align,
                maxLines: maxLines,
                overflow: maxLines == null ? null : TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    ),
  );

  List<String> lines(WidgetTester tester, String text) {
    final paragraph = tester.renderObject<RenderParagraph>(
      find.text(text, findRichText: true),
    );
    final found = <String>[];
    double? top;
    for (var i = 0; i < text.length; i++) {
      final at = paragraph.getOffsetForCaret(
        TextPosition(offset: i),
        Rect.zero,
      );
      if (at.dy != top) found.add('');
      top = at.dy;
      found.last += text[i];
    }
    return [for (final line in found) line.trim()];
  }

  testWidgets('no word is left alone, and no line is added', (tester) async {
    const text = 'aaaa bbbb cccc dddd ee';
    await pump(tester, text);
    expect(lines(tester, text), ['aaaa bbbb', 'cccc dddd ee']);
    expect(tester.getSize(find.byType(Balanced)), const Size(200, 20));
    expect(tester.getTopLeft(find.text(text)).dx, 0);
  });

  testWidgets('one line stays as it is', (tester) async {
    await pump(tester, 'aaaa bbbb');
    expect(tester.getSize(find.byType(Balanced)).height, 10);
    expect(tester.getSize(find.text('aaaa bbbb')).width, 90);
  });

  testWidgets('it stands in the middle or at the end of its room', (
    tester,
  ) async {
    const text = 'aaaa bbbb cccc dddd ee';
    await pump(tester, text, align: TextAlign.center);
    expect(tester.getCenter(find.text(text)).dx, closeTo(100, 1));
    await pump(tester, text, direction: TextDirection.rtl);
    expect(tester.getTopRight(find.text(text)).dx, 200);
  });

  testWidgets('what is cut off keeps the whole width', (tester) async {
    const text = 'aaaa bbbb cccc dddd eeee ffff gggg hhhh iiii';
    await pump(tester, text, maxLines: 2);
    expect(tester.getSize(find.text(text)).width, greaterThan(180));
    expect(tester.takeException(), isNull);
  });
}
