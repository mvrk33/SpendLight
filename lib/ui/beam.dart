import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../domain/month_rules.dart';
import '../l10n/app_localizations.dart';
import 'money_format.dart';
import 'palette.dart';

enum BeamPart { fixed, goals, spent, left }

/// The month's money as one bar: fixed, goals, spent, and what is still lit.
///
/// Always in the same order. Each part has a pattern as well as a colour, and
/// the legend says the same in words.
class Beam extends StatelessWidget {
  const Beam({
    required this.summary,
    required this.format,
    this.monthProgress,
    super.key,
  });

  final MonthSummary summary;
  final MoneyFormat format;

  /// How far through the month today is, from 0 to 1.
  final double? monthProgress;

  @override
  Widget build(BuildContext context) {
    final palette = Palette.of(context);
    final texts = Texts.of(context);
    final amounts = [
      summary.fixed,
      summary.goals,
      summary.spent,
      summary.left,
    ].map((a) => math.max(a, 0)).toList();
    final used = amounts[0] + amounts[1] + amounts[2];
    final total = math.max(summary.moneyIn, used);
    // The bar would give away how much is left.
    final isHidden = format.isHidden;
    final shares = [
      for (final a in amounts) total <= 0 || isHidden ? 0.0 : a / total,
      // Where the income ends, when more than the income is used.
      total <= 0 ? 0.0 : math.max(summary.moneyIn, 0) / total,
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ExcludeSemantics(
          child: TweenAnimationBuilder<_Shares>(
            tween: _SharesTween(end: _Shares(shares)),
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : const Duration(milliseconds: 200),
            curve: Curves.easeOutCubic,
            builder: (context, value, _) => CustomPaint(
              size: const Size(double.infinity, 36),
              painter: _BeamPainter(
                shares: value.values,
                isOver: summary.isOver && !isHidden,
                progress: monthProgress,
                palette: palette,
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 16,
          runSpacing: 4,
          children: [
            for (final part in BeamPart.values)
              // An unused part would only add noise.
              if (part != BeamPart.goals || summary.goals != 0)
                _LegendItem(
                  part: part,
                  palette: palette,
                  text: switch (part) {
                    BeamPart.fixed => texts.beamFixed(format(summary.fixed)),
                    BeamPart.goals => texts.beamGoals(format(summary.goals)),
                    BeamPart.spent => texts.beamSpent(format(summary.spent)),
                    BeamPart.left =>
                      summary.isOver
                          ? texts.beamOver(format(-summary.left))
                          : texts.beamLeft(format(summary.left)),
                  },
                  isOver: summary.isOver,
                ),
          ],
        ),
      ],
    );
  }
}

/// How much of something is reached or used, in the pattern of [part].
class PatternBar extends StatelessWidget {
  const PatternBar({
    required this.part,
    required this.share,
    this.isOver = false,
    super.key,
  });

  final BeamPart part;

  /// From 0 to 1. Anything outside is drawn as the nearest end.
  final double share;
  final bool isOver;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(
      size: const Size(double.infinity, 10),
      painter: _PatternBarPainter(
        part: part,
        share: share.clamp(0, 1),
        isOver: isOver,
        palette: Palette.of(context),
      ),
    ),
  );
}

class _PatternBarPainter extends CustomPainter {
  const _PatternBarPainter({
    required this.part,
    required this.share,
    required this.isOver,
    required this.palette,
  });

  final BeamPart part;
  final double share;
  final bool isOver;
  final Palette palette;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(Offset.zero & size, _corner),
      Paint()..color = palette.line,
    );
    if (share <= 0) return;
    _paintPart(
      canvas,
      Rect.fromLTWH(0, 0, math.max(size.width * share, 6), size.height),
      part,
      palette,
      over: isOver,
    );
  }

  @override
  bool shouldRepaint(_PatternBarPainter old) =>
      old.part != part ||
      old.share != share ||
      old.isOver != isOver ||
      old.palette != palette;
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({
    required this.part,
    required this.palette,
    required this.text,
    required this.isOver,
  });

  final BeamPart part;
  final Palette palette;
  final String text;
  final bool isOver;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      CustomPaint(
        size: const Size(14, 14),
        painter: _SwatchPainter(part, palette, isOver: isOver),
      ),
      const SizedBox(width: 6),
      Flexible(
        child: Text(text, style: Theme.of(context).textTheme.labelMedium),
      ),
    ],
  );
}

class _Shares {
  const _Shares(this.values);
  final List<double> values;
}

class _SharesTween extends Tween<_Shares> {
  _SharesTween({required _Shares end}) : super(end: end);

  @override
  _Shares lerp(double t) => _Shares([
    for (var i = 0; i < end!.values.length; i++)
      (begin ?? end!).values[i] +
          (end!.values[i] - (begin ?? end!).values[i]) * t,
  ]);
}

const _corner = Radius.circular(4);

void _paintPart(
  Canvas canvas,
  Rect rect,
  BeamPart part,
  Palette palette, {
  bool over = false,
}) {
  final shape = RRect.fromRectAndRadius(rect, _corner);
  void fill(Color color) => canvas.drawRRect(shape, Paint()..color = color);
  void stripes(Color color, double gap, {bool cross = false}) {
    canvas
      ..save()
      ..clipRRect(shape);
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.5;
    for (var x = rect.left - rect.height; x < rect.right; x += gap) {
      canvas.drawLine(
        Offset(x, rect.bottom),
        Offset(x + rect.height, rect.top),
        paint,
      );
      if (cross) {
        canvas.drawLine(
          Offset(x, rect.top),
          Offset(x + rect.height, rect.bottom),
          paint,
        );
      }
    }
    canvas.restore();
  }

  if (over) {
    fill(palette.over);
    stripes(palette.background, 7, cross: true);
    return;
  }
  switch (part) {
    case BeamPart.fixed:
      fill(palette.ink);
    case BeamPart.goals:
      fill(palette.saving);
      canvas
        ..save()
        ..clipRRect(shape);
      final dot = Paint()..color = palette.background;
      for (var x = rect.left + 4; x < rect.right; x += 7) {
        for (var y = rect.top + 4; y < rect.bottom; y += 7) {
          canvas.drawCircle(Offset(x, y), 1.3, dot);
        }
      }
      canvas.restore();
    case BeamPart.spent:
      fill(palette.muted);
      stripes(palette.background, 6);
    case BeamPart.left:
      fill(palette.light);
      canvas.drawRRect(
        shape.deflate(0.75),
        Paint()
          ..color = palette.ink
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5,
      );
  }
}

class _SwatchPainter extends CustomPainter {
  const _SwatchPainter(this.part, this.palette, {required this.isOver});

  final BeamPart part;
  final Palette palette;
  final bool isOver;

  @override
  void paint(Canvas canvas, Size size) => _paintPart(
    canvas,
    Offset.zero & size,
    part,
    palette,
    over: part == BeamPart.left && isOver,
  );

  @override
  bool shouldRepaint(_SwatchPainter old) =>
      old.part != part || old.palette != palette || old.isOver != isOver;
}

class _BeamPainter extends CustomPainter {
  const _BeamPainter({
    required this.shares,
    required this.isOver,
    required this.progress,
    required this.palette,
  });

  static const _height = 28.0;
  static const _gap = 2.0;
  static const _smallest = 6.0;

  final List<double> shares;
  final bool isOver;
  final double? progress;
  final Palette palette;

  @override
  void paint(Canvas canvas, Size size) {
    final bar = Rect.fromLTWH(0, 0, size.width, _height);
    canvas.drawRRect(
      RRect.fromRectAndRadius(bar, _corner),
      Paint()..color = palette.line,
    );

    final visible = [
      for (final part in BeamPart.values)
        if (shares[part.index] > 0.0001) part,
    ];
    if (visible.isNotEmpty) {
      // Small parts keep a visible width, taken from the others in proportion.
      final room = size.width - _gap * (visible.length - 1);
      final spare = math.max(room - _smallest * visible.length, 0.0);
      final sum = visible.fold(0.0, (s, p) => s + shares[p.index]);
      var x = 0.0;
      for (final part in visible) {
        final width = _smallest + spare * shares[part.index] / sum;
        _paintPart(canvas, Rect.fromLTWH(x, 0, width, _height), part, palette);
        x += width + _gap;
      }
    }

    if (isOver) {
      final end = size.width * shares[4];
      _paintPart(
        canvas,
        Rect.fromLTRB(end, 0, size.width, _height),
        BeamPart.left,
        palette,
        over: true,
      );
      canvas.drawRect(
        Rect.fromLTWH(math.max(end - 1.5, 0), -4, 3, _height + 8),
        Paint()..color = palette.ink,
      );
    }

    if (progress case final now?) {
      final x = (size.width * now).clamp(5.0, size.width - 5.0);
      canvas.drawPath(
        Path()
          ..moveTo(x, _height + 2)
          ..lineTo(x - 5, _height + 8)
          ..lineTo(x + 5, _height + 8)
          ..close(),
        Paint()..color = palette.ink,
      );
    }
  }

  @override
  bool shouldRepaint(_BeamPainter old) => true;
}
