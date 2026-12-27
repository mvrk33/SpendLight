import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:spendlight/ui/svg_path.dart';

void main() {
  test('reads absolute and relative commands', () {
    expect(
      svgPath('M4 5h10v6H4z').getBounds(),
      const Rect.fromLTRB(4, 5, 14, 11),
    );
    expect(
      svgPath('m4 5 10 0 0 6L4 11z').getBounds(),
      const Rect.fromLTRB(4, 5, 14, 11),
    );
  });

  test('a new part starts where the last one was closed', () {
    final path = svgPath('M10 10h5v5zm-5-5h2v2z');
    expect(path.contains(const Offset(6.5, 5.5)), isTrue);
    expect(path.contains(const Offset(14, 11)), isTrue);
  });

  test('reads curves, arcs and numbers without spaces', () {
    final circle = svgPath('M11 17.5a6.5 6.5 0 1 0 0-13 6.5 6.5 0 0 0 0 13z');
    expect(circle.getBounds().height, closeTo(13, 0.1));
    expect(circle.contains(const Offset(5, 11)), isTrue);
    expect(svgPath('M0 0c0-.5 1-1 2-1').getBounds().right, closeTo(2, 0.01));
  });

  test('does not guess', () {
    expect(() => svgPath('M0 0Q1 1 2 2'), throwsFormatException);
  });
}
