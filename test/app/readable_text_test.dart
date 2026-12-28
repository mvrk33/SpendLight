import 'dart:convert';
import 'dart:io';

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

  group('"2027" with "Year in review" below it, as Linux drew it', () {
    // Every dot of the place that is measured, red, green and blue. In tests
    // each letter is a box, so there is more edge than of any shade behind it.
    // And one row of the lower text more than on Windows reaches into it.
    const width = 146;
    const drawn =
        'H4sIAAAAAAAAA+2by27bRhiFn0SkeNHOlGRdSL1NJVGSrbtk65pl+xKtvIral2hsB7CsTb'
        'qNncaIizZB5cYIkMJF0U03xf/PDGcoUS7SRTxGBzg4OKI2hA4+HsLG2N40UXhiuZNvvl2c'
        'Lq+eL6/C/lp0rvPXoY9r1yP8R5Ivrn67uf3j+pcPcOUcr3+aXoV9q25u796tfj/Z8u3J4p'
        'J/pPmSXb+M9kWEv119XL2/O8GPYV0wD+ts48rm9TPRXwY+/eo7PVnRkhU9VUkUniQK04Q3'
        'Xf7w059//a0krY7mJ1AZFmd7k0RhansT1Zrkms2P9VRVS/p6soKVTRMFxZrs2mTNchVrsg'
        'tYg8p83DUYNbVr8gtZ8wlrlou75o5Va5KL7FrMwV3z4FUkAW8j1w9+Y0r3iLCm4UPSdse4'
        'a4o12UV3zcFd8ya2N7a9sWJNch3NjzWH7JpvueOEN1GsyS9x1wA0V7H2CAS7BpX5mkNYG1'
        'vuSLUmuciuIWu+Yu2xaDY/jnHWhrZi7TEId60Sc8rAmjuy3JHtqdZkF3mH1Bw/FrCWH6rW'
        'JBfumk9Z80a2C1q+UK1JLdy1Mt21/ND2Roo1+cXeIdmu5YeKNfl1hKzhrpWt/ABZGyjWJB'
        'ew5rBdc4dQXH6oWJNcdNcC1rA4xZrk4u+Qjm/nB8jaQLEmudiulQPWzPyhak1y4a6V6a4h'
        'a5ZiTXrNBNbM/KGdHyjW5BfuWjnmlHR4Qh4SqdYkl8Baycwha7kD1Zrkmj19hrsWYu1ctS'
        'a3kLUSY+3Azh8q1uQXZW2nqCFrZu4AWXvz4DemdI8IazFgrWhm+8Batq9Yk1wBa7hrB2au'
        'b+b6ijXJNZs/Y7sGrEFxwJpqTWqJuwagZRVrj0CENdBOwFrv66fPt5x93uav7s3Ruri6ub'
        'm9u/75Q8S3i428EM5QL9bOTW/L1Ffv796tPgYHpU+FQ9MbmZ6hPhVOUp+unarecm767a94'
        'LvvsvvPU6C95/q+afDnXsDKdsEaU7W3kHmg996Jyl3q2a2S6Zq7Lc7Zr0NzB3AFB7gSZhm'
        'zbyLSpZ9rGLguQWxhaRqYVh9xiuQmeaYIgg4PSDQwNULpBA+Q6hjoozTxd11P78TQVyTpo'
        'T0/tgRORnKqBkjU9XWO5iqGKx2+rJGCuEAc5FS1VYdnHozEonuGPHtThMVjCXMKa0BllGI'
        'q0lH93WpNBHWrCgrZ5l3mHV8adFZdpg++2jZC3iUNBxDPEW8yb3NNYFvWG6LwyUha6jmXp'
        'KeL7IQ8qS+2FHcoCh7Koa1gc1iQ6LwvcCZyehaHHKxxeGfyRKvAdKI5Uxj0oDhaNOqfmk7'
        '0bQVm007I4WSFvR1O2G1DW2nShuCjKQpWtFVcXPVwWdR3LEvhilJHKCGvcEa4kZ41TlmKU'
        'OQFlocqYlzlrQXEOryzGvRhzirhrPSvXN+iPzznC65QdUyQr28XrHYGsDiHLEsmC3CbZyn'
        'YpUyJflLKWQFmLUGYCX83gwcgKapngDYEywlTTXKeMFNQw1ihDpuLpugFl7QmUEab2jd19'
        'ZCqgDPkirCWrAmVVeDwma3FgrSKwRsuKA19+BGXg5XBZ4PAfakoWqaxIitNJ5pR9sc4a6v'
        'vlm/+tKGUp/mCkSrNAtmyNtSTl6zPfrbhHD/7TPaAEvgLKxC2rMq8RZ5RR/8x3+w8Uerdn'
        'kkkAAA==';
    const area = Rect.fromLTWH(0, 0, 146, 43);
    const own = Rect.fromLTRB(4, 0, 141.2, 39);
    const below = Rect.fromLTRB(4, 39, 251.4, 91);

    final colours = gzip.decode(base64Decode(drawn));
    final dots = [
      for (var at = 0; at < colours.length; at += 3) ...[
        ...colours.sublist(at, at + 3),
        255,
      ],
    ];

    test('is readable', () {
      double contrast({Color? ink, List<Rect> others = const []}) =>
          ReadableText.contrastIn(
            dots,
            width: width,
            area: area,
            own: own,
            ink: ink,
            others: others,
          )!;
      // What was measured before: the line below, and then the edge.
      expect(contrast(), closeTo(1.63, 0.01));
      expect(contrast(others: [below]), closeTo(1.64, 0.01));
      expect(contrast(ink: white, others: [below]), greaterThan(10));
      // The empty hint of a field lies over its label and hides nothing.
      expect(contrast(ink: white, others: [below, area]), greaterThan(10));
    });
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
