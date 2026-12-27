import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../money_format.dart';
import '../money_text.dart';
import '../palette.dart';
import '../text_styles.dart';
import 'chart_parts.dart';

/// An amount beside its limit, with a bar below. What goes over the limit is the
/// striped end of the bar, without any red or warning, because a limit only
/// informs.
class LimitBar extends StatelessWidget {
  const LimitBar({
    required this.name,
    required this.amount,
    required this.limit,
    required this.color,
    required this.format,
    this.canBeOver = true,
    this.onTap,
    super.key,
  });

  final String name;
  final int amount;

  /// Without one there is no bar.
  final int? limit;

  /// Of the bar, such as `Palette.need`.
  final Color color;
  final MoneyFormat format;

  /// Saving more than planned is no problem.
  final bool canBeOver;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final styles = TextStyles.of(context);
    final palette = Palette.of(context);
    final limit = this.limit;
    final row = Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 5,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: 16,
            children: [
              Text(
                name,
                style: styles.body.copyWith(fontWeight: FontWeight.w600),
              ),
              MoneyText(
                limit == null
                    ? format(amount)
                    : texts.ofAmount(format(amount), format(limit)),
                style: styles.body.copyWith(
                  color: palette.muted,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
          // The bar would give away how much it is.
          if (limit != null && !format.isHidden)
            ExcludeSemantics(
              child: CustomPaint(
                size: const Size(double.infinity, 10),
                painter: _LimitPainter(
                  amount: math.max(amount, 0),
                  limit: math.max(limit, 0),
                  canBeOver: canBeOver,
                  color: color,
                  track: palette.track,
                  over: palette.link,
                  isRightToLeft:
                      Directionality.of(context) == TextDirection.rtl,
                ),
              ),
            ),
        ],
      ),
    );
    return MergeSemantics(
      child: onTap == null
          ? row
          : Material(
              type: MaterialType.transparency,
              child: InkWell(
                onTap: onTap,
                borderRadius: BorderRadius.circular(12),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 48),
                  child: row,
                ),
              ),
            ),
    );
  }
}

class _LimitPainter extends CustomPainter {
  const _LimitPainter({
    required this.amount,
    required this.limit,
    required this.canBeOver,
    required this.color,
    required this.track,
    required this.over,
    required this.isRightToLeft,
  });

  final int amount;
  final int limit;
  final bool canBeOver;
  final Color color;
  final Color track;
  final Color over;
  final bool isRightToLeft;

  @override
  void paint(Canvas canvas, Size size) {
    if (isRightToLeft) {
      canvas
        ..translate(size.width, 0)
        ..scale(-1, 1);
    }
    const round = Radius.circular(5);
    const flat = Radius.circular(2);
    void part(double from, double to, Paint paint, Radius start, Radius end) =>
        canvas.drawRRect(
          RRect.fromLTRBAndCorners(
            from,
            0,
            to,
            size.height,
            topLeft: start,
            bottomLeft: start,
            topRight: end,
            bottomRight: end,
          ),
          paint,
        );

    final fill = Paint()..color = color;
    if (!canBeOver || amount <= limit) {
      part(0, size.width, Paint()..color = track, round, round);
      if (amount == 0) return;
      final share = limit == 0 ? 1.0 : math.min(amount / limit, 1.0);
      part(0, math.max(size.width * share, 10), fill, round, round);
      return;
    }
    // The whole bar is what was spent. Its two parts are never too small to see.
    final end = limit == 0
        ? 0.0
        : (size.width * limit / amount).clamp(10.0, size.width - 14);
    if (end > 0) part(0, end, fill, round, flat);
    final from = end > 0 ? end + 2 : 0.0;
    part(
      from,
      size.width,
      stripes(Offset(from, 0), stripe: over, on: 2, off: 3),
      end > 0 ? flat : round,
      round,
    );
  }

  @override
  bool shouldRepaint(_LimitPainter old) =>
      old.amount != amount ||
      old.limit != limit ||
      old.canBeOver != canBeOver ||
      old.color != color ||
      old.track != track ||
      old.over != over ||
      old.isRightToLeft != isRightToLeft;
}
