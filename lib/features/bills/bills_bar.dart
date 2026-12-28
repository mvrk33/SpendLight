import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../domain/models.dart';
import '../../ui/drawing.dart';
import '../../ui/lamp_colours.dart';
import '../../ui/palette.dart';

/// The bills of a month beside each other, each as wide as its amount. Paid ones
/// are filled, and the others are dashed, like everything that is still to come.
///
/// It says nothing to a screen reader. The amounts stand above it.
class BillsBar extends StatelessWidget {
  const BillsBar({required this.bills, required this.isHidden, super.key});

  final List<FixedItem> bills;

  /// Makes all equally wide, so that they give no amounts away.
  final bool isHidden;

  static const _gap = 3.0;

  /// Dashes around anything narrower look like a letter.
  static const _least = 16.0;

  @override
  Widget build(BuildContext context) {
    final shown = [
      for (final bill in bills)
        if (bill.charge > 0) bill,
    ];
    if (shown.isEmpty) return const SizedBox.shrink();
    return ExcludeSemantics(
      child: LayoutBuilder(
        builder: (context, box) {
          // Very many leave no room for gaps.
          final gap = math.min(_gap, box.maxWidth / shown.length / 4);
          final room = box.maxWidth - gap * (shown.length - 1);
          final widths = sizesFor(room, [
            for (final bill in shown) isHidden ? 1 : bill.charge,
          ], List.filled(shown.length, math.min(_least, room / shown.length)));
          return Row(
            spacing: gap,
            children: [
              for (final (index, bill) in shown.indexed)
                _Part(
                  width: widths[index],
                  isPaid: bill.status == FixedStatus.paid,
                  isFirst: index == 0,
                  isLast: index == shown.length - 1,
                ),
            ],
          );
        },
      ),
    );
  }
}

class _Part extends StatelessWidget {
  const _Part({
    required this.width,
    required this.isPaid,
    required this.isFirst,
    required this.isLast,
  });

  final double width;
  final bool isPaid;
  final bool isFirst;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final corners = BorderRadiusDirectional.horizontal(
      start: Radius.circular(isFirst ? 10 : 6),
      end: Radius.circular(isLast ? 10 : 6),
    ).resolve(Directionality.of(context));
    return TweenAnimationBuilder(
      tween: Tween<double>(end: isPaid ? 1 : 0),
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 250),
      builder: (context, filled, _) => CustomPaint(
        size: Size(width, 20),
        painter: _PartPainter(corners, Palette.of(context).link, filled),
      ),
    );
  }
}

/// Dashes that give way to the fill.
class _PartPainter extends CustomPainter {
  const _PartPainter(this.corners, this.dash, this.filled);

  final BorderRadius corners;
  final Color dash;

  /// From 0 to 1.
  final double filled;

  @override
  void paint(Canvas canvas, Size size) {
    final shape = corners.toRRect(Offset.zero & size).scaleRadii();
    if (filled < 1) {
      drawDashes(
        canvas,
        Path()..addRRect(shape.deflate(0.75)),
        dash.withValues(alpha: 1 - filled),
      );
    }
    if (filled > 0) {
      canvas.drawRRect(
        shape,
        Paint()
          ..shader = LinearGradient(
            colors: [
              for (final color in LampColours.fixedBeam)
                color.withValues(alpha: filled),
            ],
          ).createShader(Offset.zero & size),
      );
    }
  }

  @override
  bool shouldRepaint(_PartPainter old) =>
      old.filled != filled || old.corners != corners || old.dash != dash;
}
