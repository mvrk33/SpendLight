/// What the pictures of the app have in common: stripes, dashes, and sharing
/// out room by amounts.
library;

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

/// Stripes at 45 degrees. They mean spent money, more than a limit, or money
/// that is added next. Drawn as a repeating gradient, so nothing has to be
/// clipped. The first one begins at [from].
Shader stripes(
  Color stripe,
  Color between, {
  double on = 3,
  double off = 3,
  Offset from = Offset.zero,
}) {
  final length = on + off;
  final edge = on / length;
  // A little softness between the colours keeps the slanted edges smooth.
  const soft = 0.05;
  return ui.Gradient.linear(
    from,
    from + Offset(length, length) / math.sqrt2,
    [stripe, stripe, between, between, stripe],
    [0, edge - soft, edge + soft, 1 - 2 * soft, 1],
    TileMode.repeated,
  );
}

/// Draws [path] as dashes, for what is planned or not there yet. They are
/// stretched a little, so that a closed shape has no broken one where it ends.
void drawDashes(
  Canvas canvas,
  Path path,
  Color color, {
  double width = 1.5,
  double on = 3,
  double off = 3,
}) {
  final dashes = Path();
  for (final line in path.computeMetrics()) {
    final count = math.max(1, (line.length / (on + off)).round());
    final step = line.length / count;
    for (var i = 0; i < count; i++) {
      dashes.addPath(
        line.extractPath(i * step, i * step + step * on / (on + off)),
        Offset.zero,
      );
    }
  }
  canvas.drawPath(
    dashes,
    Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = width,
  );
}

/// Shares [room] out by [parts], but gives none less than its [smallest]. What
/// that takes comes from the others in proportion. The smallest sizes have to
/// fit into the room.
List<double> sizesFor(double room, List<num> parts, List<double> smallest) {
  final raised = <int>{};
  while (true) {
    var left = room;
    var sum = 0.0;
    for (var i = 0; i < parts.length; i++) {
      raised.contains(i) ? left -= smallest[i] : sum += parts[i];
    }
    final sizes = [
      for (var i = 0; i < parts.length; i++)
        raised.contains(i)
            ? smallest[i]
            : sum <= 0
            ? 0.0
            : math.max(left, 0) * parts[i] / sum,
    ];
    final short = [
      for (var i = 0; i < parts.length; i++)
        if (!raised.contains(i) && sizes[i] < smallest[i]) i,
    ];
    if (short.isEmpty) return sizes;
    raised.addAll(short);
  }
}
