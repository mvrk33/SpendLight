import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/db/app_database.dart';
import '../../data/stores/ledger_store.dart';
import '../../domain/calendar.dart';
import '../../domain/models.dart';
import '../../domain/month_rules.dart';
import '../../l10n/app_localizations.dart';
import '../../state/entry_hints.dart';
import '../../state/goals.dart';
import '../../state/providers.dart';
import '../../state/suggestion_texts.dart';
import '../../ui/beam.dart';
import '../../ui/big_amount.dart';
import '../../ui/lamp_colours.dart';
import '../../ui/large_text.dart';
import '../../ui/money_text.dart';
import '../../ui/text_styles.dart';

/// What is being typed, the money of the month with it, and what it leaves.
///
/// It listens to the keys itself, so that a key only draws this part again and
/// the amount is there at once.
class AmountHead extends ConsumerStatefulWidget {
  const AmountHead({
    required this.typed,
    required this.amountOf,
    required this.fromGoalOf,
    required this.day,
    required this.nudge,
    this.entry,
    this.goal,
    this.categoryId,
    this.goesTo,
    this.isCompact = false,
    this.isShort = false,
    this.amountRoom = 0,
    super.key,
  });

  /// With `.` for decimals, whatever the region uses.
  final ValueListenable<String> typed;
  final int Function(String typed) amountOf;

  /// How much of an amount the chosen goal pays.
  final int Function(int amount) fromGoalOf;
  final Day day;

  /// Counts up whenever something was tapped that needs an amount first.
  final ValueListenable<int> nudge;

  /// The expense that is being changed. Null for a new one.
  final EntryRow? entry;

  /// The name of the goal that pays.
  final String? goal;

  /// Only once it was chosen before saving.
  final String? categoryId;

  /// Said when the expense goes to another month than expected.
  final String? goesTo;

  /// For small phones.
  final bool isCompact;

  /// Leaves out the second line, on a phone that lies on its side.
  final bool isShort;

  /// Kept free at both sides of the amount, for buttons that stand there.
  final double amountRoom;

  /// How high the row with the amount is.
  static double amountHeight(BuildContext context, {required bool isCompact}) =>
      (isCompact ? 58 : 90) *
      MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.3).scale(10) /
      10;

  /// The least the two lines below the bar take. They always do, so that
  /// nothing jumps while typing.
  static double wordsHeight(BuildContext context) =>
      MediaQuery.textScalerOf(context).scale(hasLargeText(context) ? 62 : 42);

  @override
  ConsumerState<AmountHead> createState() => _AmountHeadState();
}

/// One line with the amounts in it that stand out.
typedef _Line = ({String text, List<String> strong});

class _AmountHeadState extends ConsumerState<AmountHead>
    with SingleTickerProviderStateMixin {
  late final _shake = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 320),
  );

  /// Stays while the month of another day is read.
  MonthData? _lastData;

  @override
  void initState() {
    super.initState();
    widget.typed.addListener(_show);
    widget.nudge.addListener(_nudged);
  }

  @override
  void dispose() {
    widget.typed.removeListener(_show);
    widget.nudge.removeListener(_nudged);
    _shake.dispose();
    super.dispose();
  }

  void _show() => setState(() {});

  void _nudged() {
    if (!MediaQuery.disableAnimationsOf(context)) _shake.forward(from: 0);
  }

  /// The bar and the words, as [amount] changes them.
  ({MonthSummary? summary, int typed, _Line? first, _Line? second}) _month(
    int amount,
  ) {
    final texts = Texts.of(context);
    final format = ref.watch(moneyFormatProvider);
    final today = ref.watch(todayProvider);
    final calendar = ref.watch(calendarProvider).value;
    final current = ref.watch(currentPeriodProvider);
    final entry = widget.entry;
    // A new expense is always held against the month that is running.
    final period = entry == null || calendar == null
        ? current
        : calendar.containing(widget.day);
    final data = _lastData =
        ref.watch(monthDataProvider(period)).value ?? _lastData;
    final _Line? goesTo = switch (widget.goesTo) {
      final goesTo? => (text: goesTo, strong: const []),
      null => null,
    };
    if (data == null) {
      return (summary: null, typed: 0, first: goesTo, second: null);
    }

    final fromGoal = widget.fromGoalOf(amount);
    final isHere = data.period.contains(widget.day);
    final summary = data.summary(today, without: entry?.id);
    ({MonthSummary? summary, int typed, _Line? first, _Line? second}) say(
      _Line? first, [
      _Line? second,
    ]) => (
      summary: summary,
      typed: isHere ? amount - fromGoal : 0,
      first: first ?? goesTo,
      second: first == null ? null : goesTo ?? second,
    );
    _Line line(String Function(String amount) text, int minor) {
      final amount = format(minor);
      return (text: text(amount), strong: [amount]);
    }

    if (!isHere) return say(null);
    if (!summary.hasSalary) {
      return say((text: texts.addSalaryHint, strong: const []));
    }
    if (format.isHidden) return say(line(texts.amountLeft, 0));

    _Line? perDay(MonthSummary summary) {
      final MonthSummary(:daysLeft, perDay: each) = summary;
      if (daysLeft == null || each == null || each <= 0) return null;
      if (daysLeft == 1) return (text: texts.perDayLast, strong: const []);
      final amount = format.roughly(each);
      return (text: texts.perDay(amount, daysLeft), strong: [amount]);
    }

    if (entry != null) {
      // Only a part of a card bill is saved, and that is asked later.
      if (widget.categoryId == 'builtin-cardBill' &&
          entry.categoryId != widget.categoryId) {
        return say(null);
      }
      final after = data.summary(
        today,
        without: entry.id,
        trying: Entry(
          id: entry.id,
          kind: entry.kind,
          amount: amount,
          day: widget.day,
          fromGoal: fromGoal,
          recordedAt: entry.createdAt,
        ),
      );
      return after.isOver
          ? say(line(texts.beamOver, -after.left))
          : say(line(texts.amountLeft, after.left), perDay(after));
    }

    if (amount > 0) {
      final leaves = ref.watch(
        whatItLeavesProvider((
          amount: amount,
          day: widget.day,
          fromGoal: fromGoal,
          categoryId: widget.categoryId,
        )),
      );
      if (leaves != null) {
        final words = leavesText(texts, leaves, format, goal: widget.goal);
        return say(
          (text: words.text, strong: [?words.amount]),
          switch (words.perDayText) {
            final text? => (text: text, strong: [?words.perDay]),
            null => null,
          },
        );
      }
    }
    if (summary.isOver) return say(line(texts.beamOver, -summary.left));
    return amount > 0
        ? say(line(texts.leftBefore, summary.left))
        : say(line(texts.amountLeft, summary.left), perDay(summary));
  }

  @override
  Widget build(BuildContext context) {
    final styles = TextStyles.of(context);
    final format = ref.watch(moneyFormatProvider);
    final typed = widget.typed.value;
    final amount = widget.amountOf(typed);
    final (:summary, typed: slice, :first, :second) = _month(amount);
    final isCompact = widget.isCompact;
    final height = AmountHead.amountHeight(context, isCompact: isCompact);
    final side = isCompact ? 18.0 : 22.0;

    return Stack(
      children: [
        // Drawn first, so that its light falls behind the digits and words and
        // does not tint them.
        Padding(
          padding: EdgeInsets.fromLTRB(side, height, side, 0),
          child: summary == null
              ? const SizedBox(height: Beam.height)
              : Beam(
                  summary: summary,
                  format: format,
                  typed: slice,
                  hasLegend: false,
                  hasHalo: true,
                ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: height,
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  side + widget.amountRoom,
                  0,
                  side + widget.amountRoom,
                  isCompact ? 0 : 4,
                ),
                child: AnimatedBuilder(
                  animation: _shake,
                  builder: (context, child) => Transform.translate(
                    offset: Offset(
                      math.sin(_shake.value * math.pi * 4) *
                          7 *
                          (1 - _shake.value),
                      0,
                    ),
                    child: child,
                  ),
                  child: _Typed(typed: typed, isCompact: isCompact),
                ),
              ),
            ),
            SizedBox(height: Beam.height + (isCompact ? 7 : 10)),
            ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: widget.isShort ? 0 : AmountHead.wordsHeight(context),
              ),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: side),
                child: Column(
                  children: [
                    if (first != null)
                      MoneyText(
                        first.text,
                        strong: first.strong,
                        textAlign: TextAlign.center,
                        // Whole sentences need two lines, and then there is no
                        // second one below them.
                        style: first.text.length > 32
                            ? styles.label
                            : styles.label.copyWith(
                                fontSize: 18,
                                height: 23 / 18,
                              ),
                      ),
                    if (second != null && !widget.isShort)
                      MoneyText(
                        second.text,
                        strong: second.strong,
                        textAlign: TextAlign.center,
                        style: styles.bodySoft,
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// The amount with the line where the next digit goes.
class _Typed extends ConsumerWidget {
  const _Typed({required this.typed, required this.isCompact});

  final String typed;
  final bool isCompact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final style = TextStyles.of(context).typedMoney;
    return Semantics(
      liveRegion: true,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        // Digits run the same way everywhere.
        textDirection: TextDirection.ltr,
        children: [
          Flexible(
            child: BigAmount.typed(
              typed,
              format: ref.watch(moneyFormatProvider),
              style: isCompact
                  ? style.copyWith(fontSize: 54, letterSpacing: -1.2)
                  : style,
            ),
          ),
          const SizedBox(width: 7),
          DecoratedBox(
            decoration: const ShapeDecoration(
              color: LampColours.cursor,
              shape: StadiumBorder(),
            ),
            child: SizedBox(width: 3, height: isCompact ? 42 : 54),
          ),
        ],
      ),
    );
  }
}
