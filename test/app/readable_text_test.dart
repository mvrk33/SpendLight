import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'readable_text.dart';

void main() {
  /// A title on [back], [down] from a whole dot. Where the letters begin is what
  /// differs between computers.
  Future<void> show(
    WidgetTester tester, {
    required Color ink,
    required List<Color> back,
    double down = 0,
    double size = 23,
  }) async {
    tester.view
      ..physicalSize = const Size(400, 200)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: back,
            ),
          ),
          child: Align(
            alignment: Alignment.topLeft,
            child: Padding(
              padding: EdgeInsets.only(left: 40, top: 60 + down),
              child: Text(
                'Settings',
                style: TextStyle(
                  fontSize: size,
                  height: 1.1,
                  color: ink,
                  decoration: TextDecoration.none,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  const night = [Color(0xFF26397F), Color(0xFF0E1433)];
  const white = Color(0xFFF4F6FB);

  Future<bool> passes(WidgetTester tester, AccessibilityGuideline rule) async =>
      (await rule.evaluate(tester)).passed;

  testWidgets('white on a dark gradient is readable wherever it stands', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    for (var tenth = 0; tenth < 10; tenth++) {
      await show(tester, ink: white, back: night, down: tenth / 10);
      expect(await passes(tester, const ReadableText()), isTrue);
    }
    semantics.dispose();
  });

  test('the soft edge of letters is not taken for what is behind them', () {
    // What Linux drew for "Settings" on the hero: letters that fill their line,
    // with an edge of one single colour, on a gradient without two equal dots.
    const width = 236;
    const height = 34;
    final dots = <int>[];
    for (var y = 0; y < height; y++) {
      for (var x = 0; x < width; x++) {
        final isInside = x >= 4 && x < 232 && y >= 4 && y < 30;
        final isEdge = isInside && (y == 4 || y == 29);
        final along = (x + y) / (width + height);
        dots.addAll([
          if (isEdge) ...[
            176,
            181,
            201,
          ] else if (isInside) ...[
            244,
            246,
            251,
          ] else ...[
            (38 - 24 * along).round(),
            (57 - 37 * along).round(),
            (127 - 76 * along).round(),
          ],
          255,
        ]);
      }
    }
    final contrast = ReadableText.contrastIn(
      dots,
      width: width,
      area: const Rect.fromLTWH(0, 0, 236, 34),
    );
    expect(contrast, greaterThan(9));
  });

  /// Thin letters in [ink] on a wide gradient: few whole dots of the colour, and
  /// edges in many shades of it.
  List<int> thinOn(Color ink, {required int width, required int height}) {
    final dots = <int>[];
    for (var y = 0; y < height; y++) {
      for (var x = 0; x < width; x++) {
        final along = (x + y) / (width + height);
        final back = Color.lerp(night.first, night.last, along)!;
        final part = x < 60 && y > 6 && y < height - 6 ? x % 12 : 12;
        final colour = switch (part) {
          0 => ink,
          1 || 11 => Color.lerp(back, ink, 0.2 + (y * 7 % 10) / 14)!,
          _ => back,
        };
        dots.addAll([
          (colour.r * 255).round(),
          (colour.g * 255).round(),
          (colour.b * 255).round(),
          255,
        ]);
      }
    }
    return dots;
  }

  test('few thin letters are measured by their own colour', () {
    // As "2027" stands above the year, on Linux.
    const area = Rect.fromLTWH(0, 0, 300, 60);
    double contrast(Color ink, {Color? told}) => ReadableText.contrastIn(
      thinOn(ink, width: 300, height: 60),
      width: 300,
      area: area,
      ink: told,
    )!;
    // Two shades of what is behind them.
    expect(contrast(white), lessThan(3));
    expect(contrast(white, told: white), greaterThan(9));
    // Letters that are really faint stay so, whatever colour is claimed.
    const faint = Color(0xFF4A5684);
    expect(contrast(faint, told: faint), lessThan(3));
    expect(contrast(faint, told: white), lessThan(3));
  });

  testWidgets('what is hard to read is still found', (tester) async {
    final semantics = tester.ensureSemantics();
    for (final (ink, back, size, isFine) in [
      // Grey on a dark gradient, and white on a light one.
      (const Color(0xFF4A5684), night, 23.0, false),
      (white, const [Color(0xFFB9C4EA), Color(0xFFD5DBF2)], 23.0, false),
      // The limits of the guideline: 3 for large text and 4.5 for small.
      (const Color(0xFF757575), const [Colors.white, Colors.white], 12.0, true),
      (
        const Color(0xFF7F7F7F),
        const [Colors.white, Colors.white],
        12.0,
        false,
      ),
      (const Color(0xFF7F7F7F), const [Colors.white, Colors.white], 23.0, true),
      (
        const Color(0xFF9F9F9F),
        const [Colors.white, Colors.white],
        23.0,
        false,
      ),
      // Colours that are nearly the same.
      (
        const Color(0xFFFAFAFA),
        const [Colors.white, Colors.white],
        23.0,
        false,
      ),
    ]) {
      await show(tester, ink: ink, back: back, size: size);
      expect(
        await passes(tester, const ReadableText()),
        isFine,
        reason: '$ink on $back at $size',
      );
    }
    semantics.dispose();
  });
}
