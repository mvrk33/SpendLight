import 'dart:math' as math;

import 'package:flutter/foundation.dart' show listEquals;
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' show NumberFormat;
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
import '../../ui/palette.dart';
import '../../ui/surfaces.dart';
import '../../ui/text_styles.dart';

/// The whole pay on one card: how much is for payments, needs, wants and later,
/// and whether anything has no place yet.
class PayCard extends StatefulWidget {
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
  State<PayCard> createState() => _PayCardState();
}

/// Told apart by their brightness as well, on a white and on a dark card.
const _bills = Color(0xFF3B7DE0);
const _needs = Color(0xFF8A6BE8);
const _wants = Color(0xFFE8713C);
const _later = Color(0xFF22A97C);
const _unsorted = Color(0xFFCF9B22);
const _untracked = Color(0xFF8A90A3);
const _lent = Color(0xFFD9559A);

class _PayCardState extends State<PayCard> {
  /// The part that was tapped on the ring, by its colour.
  Color? _chosen;

  @override
  Widget build(BuildContext context) {
    final PayCard(:data, :summary, :format) = widget;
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
    final percent = NumberFormat.percentPattern(
      Localizations.localeOf(context).toString(),
    );
    // Which gives away as much as the amount.
    String? share(int amount) =>
        // Nobody learns anything from 0%.
        !format.isHidden && plan.total > 0 && amount * 200 >= plan.total
        ? percent.format(amount / plan.total)
        : null;
    String? spent(int part, int soFar) =>
        soFar == part ? null : texts.planSoFar(format(soFar));
    final parts = <_Part>[
      (
        icon: AppIcon.calendar,
        name: texts.planPayments,
        details: summary.fixedOpen > 0
            ? texts.toPay(format(summary.fixedOpen))
            : null,
        amount: plan.payments,
        colour: _bills,
        path: '/bills',
        isAlways: true,
      ),
      (
        icon: AppIcon.basket,
        name: texts.needs,
        details: spent(plan.needs, plan.needsSpent),
        amount: plan.needs,
        colour: _needs,
        path: '/budget',
        isAlways: true,
      ),
      (
        icon: AppIcon.ticket,
        name: texts.wants,
        details: spent(plan.wants, plan.wantsSpent),
        amount: plan.wants,
        colour: _wants,
        path: '/budget',
        isAlways: true,
      ),
      (
        icon: AppIcon.shield,
        name: texts.planLater,
        details: null,
        amount: plan.later,
        colour: _later,
        path: '/goals/amount',
        isAlways: true,
      ),
      // So that the rows always make up the whole.
      (
        icon: AppIcon.card,
        name: texts.planUnsorted,
        details: null,
        amount: plan.unsorted,
        colour: _unsorted,
        path: '/activity',
        isAlways: false,
      ),
      (
        icon: AppIcon.dots,
        name: texts.lineUntracked,
        details: null,
        amount: plan.untracked,
        colour: _untracked,
        path: '/balance',
        isAlways: false,
      ),
      (
        icon: AppIcon.split,
        name: texts.lineLent,
        details: null,
        amount: plan.lent,
        colour: _lent,
        path: '/people',
        isAlways: false,
      ),
    ];
    final chosen = parts
        .where((part) => part.colour == _chosen && part.amount > 0)
        .firstOrNull;
    final total = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          chosen == null
              ? texts.planPay
              : [chosen.name, ?share(chosen.amount)].join(', '),
          style: styles.rowDetail,
          textAlign: TextAlign.center,
        ),
        BigAmount(
          chosen?.amount ?? plan.total,
          format: format,
          style: styles.rateMoney,
          alignment: Alignment.center,
          isShort: true,
        ),
      ],
    );
    Widget row(_Part part) => ListRow(
      leading: DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(IconTile.usual * 0.33),
          border: Border.all(
            color: part.amount > 0
                ? part.colour
                : part.colour.withValues(alpha: 0),
            width: 2,
          ),
        ),
        child: IconTile(part.icon),
      ),
      title: part.name,
      details: [?share(part.amount), ?part.details].join(', ').nullIfEmpty,
      amount: format(part.amount),
      onTap: () => context.push(part.path),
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
                  constraints: const BoxConstraints(maxWidth: 300),
                  child: AspectRatio(
                    aspectRatio: 2,
                    child: _Ring(
                      parts: [
                        for (final part in parts) (part.amount, part.colour),
                        // Less than one rupee is only rounding.
                        (hasRest ? math.max(plan.rest, 0) : 0, palette.track),
                      ],
                      chosen: chosen?.colour,
                      onTap: (colour) => setState(
                        () => _chosen = colour == _chosen ? null : colour,
                      ),
                      child: total,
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
            for (final part in parts)
              if (part.isAlways || part.amount > 0) row(part),
          ],
        ),
      ],
    );
  }
}

typedef _Part = ({
  AppIcon icon,
  String name,
  String? details,
  int amount,
  Color colour,
  String path,

  /// Whether it has a row with nothing in it, to plan something.
  bool isAlways,
});

extension on String {
  String? get nullIfEmpty => isEmpty ? null : this;
}

/// Half a ring with a piece for each part. A tap on one chooses it, and a tap
/// anywhere else shows the whole again.
class _Ring extends StatelessWidget {
  const _Ring({
    required this.parts,
    required this.chosen,
    required this.onTap,
    required this.child,
  });

  final List<(int, Color)> parts;
  final Color? chosen;
  final ValueChanged<Color?> onTap;

  /// In its middle.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final ring = _HalfRing(
      parts,
      chosen: chosen,
      isRightToLeft: Directionality.of(context) == TextDirection.rtl,
    );
    return LayoutBuilder(
      builder: (context, box) => GestureDetector(
        behavior: HitTestBehavior.opaque,
        // The rows below say the same.
        excludeFromSemantics: true,
        onTapUp: (tap) => onTap(ring.partAt(tap.localPosition, box.biggest)),
        child: CustomPaint(
          painter: ring,
          child: Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 44),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}

class _HalfRing extends CustomPainter {
  const _HalfRing(
    this.parts, {
    required this.chosen,
    required this.isRightToLeft,
  });

  final List<(int, Color)> parts;
  final Color? chosen;
  final bool isRightToLeft;

  static const _width = 26.0;
  static const _gap = 0.025;

  /// No piece is ever too small to see.
  static const _least = 0.075;

  /// From where to where each piece goes, from the left end over the top.
  List<({double from, double sweep, Color colour})> get _pieces {
    final shown = [
      for (final part in parts)
        if (part.$1 > 0) part,
    ];
    final sum = shown.fold(0, (sum, part) => sum + part.$1);
    final room = math.pi - _least * shown.length;
    var from = 0.0;
    return [
      for (final (amount, colour) in shown)
        (
          from:
              (from += _least + room * amount / sum) -
              (_least + room * amount / sum),
          sweep: _least + room * amount / sum,
          colour: colour,
        ),
    ];
  }

  /// The colour of the piece at [place], or null in the middle and outside.
  Color? partAt(Offset place, Size size) {
    final radius = math.min(size.width / 2, size.height);
    final x = place.dx - size.width / 2;
    final away = Offset(isRightToLeft ? -x : x, size.height - place.dy);
    // A finger is wider than the ring.
    if (away.distance < radius - _width - 14 || away.distance > radius + 14) {
      return null;
    }
    final angle = math.pi - math.atan2(math.max(away.dy, 0), away.dx);
    return _pieces
        .where((p) => angle >= p.from && angle <= p.from + p.sweep)
        .firstOrNull
        ?.colour;
  }

  @override
  void paint(Canvas canvas, Size size) {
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
    for (final (:from, :sweep, :colour) in _pieces) {
      canvas.drawArc(
        box,
        math.pi + from + _gap / 2,
        sweep - _gap,
        false,
        Paint()
          ..color = chosen == null || chosen == colour
              ? colour
              : colour.withValues(alpha: colour.a * 0.3)
          ..style = PaintingStyle.stroke
          ..strokeWidth = _width,
      );
    }
  }

  @override
  bool shouldRepaint(_HalfRing old) =>
      !listEquals(old.parts, parts) ||
      old.chosen != chosen ||
      old.isRightToLeft != isRightToLeft;
}
