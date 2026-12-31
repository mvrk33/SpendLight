import 'dart:math' as math;

import 'package:flutter/foundation.dart' show listEquals;
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/stores/ledger_store.dart';
import '../../domain/month_rules.dart';
import '../../domain/pay_plan.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/big_amount.dart';
import '../../ui/cards.dart';
import '../../ui/icons.dart';
import '../../ui/large_text.dart';
import '../../ui/list_row.dart';
import '../../ui/money_format.dart';
import '../../ui/money_tint.dart';
import '../../ui/palette.dart';
import '../../ui/surfaces.dart';
import '../../ui/text_styles.dart';

/// The whole pay on one card: how much is for payments, needs, wants and later,
/// and whether anything has no place yet.
class PayCard extends StatelessWidget {
  const PayCard({
    required this.data,
    required this.summary,
    required this.format,
    super.key,
  });

  final MonthData data;
  final MonthSummary summary;

  final MoneyFormat format;

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final styles = TextStyles.of(context);
    final palette = Palette.of(context);
    final plan = PayPlan.of(
      summary,
      bills: data.input().fixed,
      needLimit: data.limits['need'],
      wantLimit: data.limits['want'],
      goalAmount: data.goalAmount,
    );
    // Less than one rupee is only rounding.
    final hasRest = plan.rest.abs() >= format.wholeUnit;
    final says = !hasRest
        ? texts.planAllPlaced
        : plan.rest > 0
        ? texts.planFree(format.roughly(plan.rest))
        : texts.planTooMuch(format.roughly(-plan.rest));
    final total = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(texts.planPay, style: styles.rowDetail),
        BigAmount(
          plan.total,
          format: format,
          style: styles.rateMoney,
          alignment: Alignment.center,
          isShort: true,
        ),
      ],
    );
    Widget row(
      AppIcon icon,
      MoneyTint tint,
      String name,
      String? details,
      int amount,
      String path,
    ) => ListRow(
      leading: IconTile(icon, tint: tint),
      title: name,
      details: details,
      amount: format(amount),
      onTap: () => context.push(path),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        SurfaceCard(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
          child: Column(
            spacing: 10,
            children: [
              if (format.isHidden || hasLargeText(context))
                total
              else
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 260),
                  child: AspectRatio(
                    aspectRatio: 2,
                    child: CustomPaint(
                      painter: _HalfRing(
                        [
                          (plan.payments, palette.fixed),
                          (plan.needs, palette.need),
                          (plan.wants, palette.want),
                          (plan.later, palette.saving),
                          (
                            plan.unsorted + plan.untracked + plan.lent,
                            palette.quiet,
                          ),
                          (math.max(plan.rest, 0), palette.track),
                        ],
                        isRightToLeft:
                            Directionality.of(context) == TextDirection.rtl,
                      ),
                      child: Align(
                        alignment: Alignment.bottomCenter,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 36),
                          child: total,
                        ),
                      ),
                    ),
                  ),
                ),
              Material(
                color: hasRest ? palette.tonal : palette.savingTile,
                shape: Radii.buttonShape,
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: hasRest ? () => context.push('/budget') : null,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: hasRest ? 48 : 30),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 5,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        spacing: 8,
                        children: [
                          Flexible(
                            child: Text(
                              says,
                              textAlign: TextAlign.center,
                              style: styles.rowDetail.copyWith(
                                color: hasRest
                                    ? palette.ink
                                    : palette.savingInk,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          if (hasRest) const RowArrow(),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        GroupedList(
          children: [
            row(
              AppIcon.calendar,
              MoneyTint.neutral,
              texts.planPayments,
              summary.fixedOpen > 0
                  ? texts.toPay(format(summary.fixedOpen))
                  : null,
              plan.payments,
              '/bills',
            ),
            row(
              AppIcon.basket,
              MoneyTint.need,
              texts.needs,
              plan.needsSpent == plan.needs
                  ? null
                  : texts.planSoFar(format(plan.needsSpent)),
              plan.needs,
              '/budget',
            ),
            row(
              AppIcon.ticket,
              MoneyTint.want,
              texts.wants,
              plan.wantsSpent == plan.wants
                  ? null
                  : texts.planSoFar(format(plan.wantsSpent)),
              plan.wants,
              '/budget',
            ),
            row(
              AppIcon.shield,
              MoneyTint.saving,
              texts.planLater,
              null,
              plan.later,
              '/goals/amount',
            ),
            // So that the rows always make up the whole.
            for (final (icon, name, amount, path) in [
              (AppIcon.card, texts.planUnsorted, plan.unsorted, '/activity'),
              (AppIcon.dots, texts.lineUntracked, plan.untracked, '/balance'),
              (AppIcon.split, texts.lineLent, plan.lent, '/people'),
            ])
              if (amount > 0)
                row(icon, MoneyTint.neutral, name, null, amount, path),
          ],
        ),
      ],
    );
  }
}

/// Half a ring with a rounded piece for each part.
class _HalfRing extends CustomPainter {
  const _HalfRing(this.parts, {required this.isRightToLeft});

  final List<(int, Color)> parts;
  final bool isRightToLeft;

  static const _width = 17.0;

  @override
  void paint(Canvas canvas, Size size) {
    final shown = [
      for (final part in parts)
        if (part.$1 > 0) part,
    ];
    final sum = shown.fold(0, (sum, part) => sum + part.$1);
    if (sum == 0) return;
    if (isRightToLeft) {
      canvas
        ..translate(size.width, 0)
        ..scale(-1, 1);
    }
    final radius = math.min(size.width / 2, size.height) - _width / 2;
    final box = Rect.fromCircle(
      center: Offset(size.width / 2, size.height),
      radius: radius,
    );
    // The round ends reach out of their piece by half its width.
    final cap = _width / 2 / radius;
    const gap = 0.035;
    // No piece is ever too small to see.
    final least = 2 * cap + gap + 0.01;
    final room = math.pi - least * shown.length;
    var from = math.pi;
    for (final (amount, color) in shown) {
      final sweep = least + room * amount / sum;
      canvas.drawArc(
        box,
        from + cap + gap / 2,
        sweep - 2 * cap - gap,
        false,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = _width,
      );
      from += sweep;
    }
  }

  @override
  bool shouldRepaint(_HalfRing old) =>
      !listEquals(old.parts, parts) || old.isRightToLeft != isRightToLeft;
}
