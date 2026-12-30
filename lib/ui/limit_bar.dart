import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import 'drawing.dart';
import 'large_text.dart';
import 'money_format.dart';
import 'money_text.dart';
import 'palette.dart';
import 'text_styles.dart';
import 'money_tint.dart';

/// An amount beside its limit, with a bar below. What goes over the limit is the
/// striped end of the bar, and its amount stands out. Nothing else is done about
/// it, because a limit only informs.
class LimitBar extends StatelessWidget {
  const LimitBar({
    required this.name,
    required this.amount,
    required this.limit,
    required this.tint,
    required this.format,
    this.canBeOver = true,
    this.saysLeft = false,
    this.leading,
    this.onTap,
    super.key,
  });

  final String name;
  final int amount;

  /// Without one there is no bar.
  final int? limit;
  final MoneyTint tint;
  final MoneyFormat format;

  /// Saving more than planned is no problem.
  final bool canBeOver;

  /// Says what is still there, and not what was used.
  final bool saysLeft;

  /// Such as the icon of a category.
  final Widget? leading;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final styles = TextStyles.of(context);
    final limit = this.limit;
    final isOver = canBeOver && limit != null && amount > limit;
    final bar = Padding(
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
                    : saysLeft
                    ? amount > limit
                          ? texts.amountOver(format(amount - limit))
                          : texts.amountLeft(format(limit - amount))
                    : texts.ofAmount(format(amount), format(limit)),
                style: styles.body.copyWith(
                  color: isOver ? Palette.of(context).over : styles.muted,
                  fontWeight: isOver ? FontWeight.w600 : null,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
          // The bar would give away how much it is.
          if (limit != null && !format.isHidden)
            PatternBar(
              tint: tint,
              share: limit <= 0 ? (amount > 0 ? 1 : 0) : amount / limit,
              isOver: isOver,
            ),
        ],
      ),
    );
    final row = leading == null || hasLargeText(context)
        ? bar
        : Row(
            spacing: 12,
            children: [
              leading!,
              Expanded(child: bar),
            ],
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

/// How much of something is reached or used. What goes over a limit is striped
/// behind the solid part. It says nothing to a screen reader, so the amounts
/// have to stand beside it.
class PatternBar extends StatelessWidget {
  const PatternBar({
    required this.tint,
    required this.share,
    this.isOver = false,
    super.key,
  });

  static const height = 10.0;

  final MoneyTint tint;

  /// From 0 to 1, or more when [isOver].
  final double share;
  final bool isOver;

  @override
  Widget build(BuildContext context) {
    final palette = Palette.of(context);
    return ExcludeSemantics(
      child: CustomPaint(
        size: const Size(double.infinity, height),
        painter: _BarPainter(
          share: share,
          isOver: isOver,
          color: tint.shape(palette),
          track: palette.track,
          over: palette.over,
          isRightToLeft: Directionality.of(context) == TextDirection.rtl,
        ),
      ),
    );
  }
}

class _BarPainter extends CustomPainter {
  const _BarPainter({
    required this.share,
    required this.isOver,
    required this.color,
    required this.track,
    required this.over,
    required this.isRightToLeft,
  });

  final double share;
  final bool isOver;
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
    if (!isOver) {
      part(0, size.width, Paint()..color = track, round, round);
      if (share > 0) {
        final end = math.max(size.width * math.min(share, 1), size.height);
        part(0, end.toDouble(), fill, round, round);
      }
      return;
    }
    // The whole bar is what was used, and the limit lies within. Neither part
    // is ever too small to see. A limit of nothing has no solid part at all.
    final end = share <= 1
        ? 0.0
        : (size.width / share).clamp(size.height, size.width - 14);
    if (end > 0) part(0, end, fill, round, flat);
    final from = end > 0 ? end + 2 : 0.0;
    part(
      from,
      size.width,
      Paint()
        ..shader = stripes(
          over,
          over.withValues(alpha: 0),
          on: 2,
          from: Offset(from, 0),
        ),
      end > 0 ? flat : round,
      round,
    );
  }

  @override
  bool shouldRepaint(_BarPainter old) =>
      old.share != share ||
      old.isOver != isOver ||
      old.color != color ||
      old.track != track ||
      old.over != over ||
      old.isRightToLeft != isRightToLeft;
}
