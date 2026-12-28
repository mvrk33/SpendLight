import 'dart:ui';

final _part = RegExp(r'[a-zA-Z]|-?(?:\d+\.?\d*|\.\d+)');

/// Reads the outline of a drawing as it is written in an SVG file. Only knows
/// the commands the drawings of the app use: M, L, H, V, C, S, A and Z.
Path svgPath(String text) {
  final parts = [for (final match in _part.allMatches(text)) match[0]!];
  final path = Path();
  var at = Offset.zero;
  var start = Offset.zero;
  var command = '';
  var next = 0;

  /// The second handle of the curve before, for S.
  Offset? handle;

  double number() => double.parse(parts[next++]);

  while (next < parts.length) {
    if (double.tryParse(parts[next]) == null) command = parts[next++];
    final from = command == command.toLowerCase() ? at : Offset.zero;
    Offset point() => from + Offset(number(), number());
    final before = handle;
    handle = null;

    switch (command.toUpperCase()) {
      case 'M':
        at = start = point();
        path.moveTo(at.dx, at.dy);
        // More points after the first are lines.
        command = command == 'm' ? 'l' : 'L';
      case 'L':
        at = point();
        path.lineTo(at.dx, at.dy);
      case 'H':
        at = Offset(from.dx + number(), at.dy);
        path.lineTo(at.dx, at.dy);
      case 'V':
        at = Offset(at.dx, from.dy + number());
        path.lineTo(at.dx, at.dy);
      case 'C':
        final (a, b, end) = (point(), point(), point());
        path.cubicTo(a.dx, a.dy, b.dx, b.dy, end.dx, end.dy);
        handle = b;
        at = end;
      case 'S':
        final a = before == null ? at : at * 2 - before;
        final (b, end) = (point(), point());
        path.cubicTo(a.dx, a.dy, b.dx, b.dy, end.dx, end.dy);
        handle = b;
        at = end;
      case 'A':
        final radius = Radius.elliptical(number(), number());
        final turn = number();
        final isLarge = number() != 0;
        final isClockwise = number() != 0;
        at = point();
        path.arcToPoint(
          at,
          radius: radius,
          rotation: turn,
          largeArc: isLarge,
          clockwise: isClockwise,
        );
      case 'Z':
        path.close();
        at = start;
      default:
        throw FormatException('Unknown command', command);
    }
  }
  return path;
}
