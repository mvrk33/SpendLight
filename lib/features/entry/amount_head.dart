import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/db/app_database.dart';
import '../../data/stores/ledger_store.dart';
import '../../domain/calendar.dart';
import '../../domain/debts.dart';
import '../../domain/models.dart';
import '../../domain/month_rules.dart';
import '../../l10n/app_localizations.dart';
import '../../state/entry_hints.dart';
import '../../state/goals.dart';
import '../../state/providers.dart';
import '../../state/suggestion_texts.dart';
import '../../ui/beam.dart';
import '../../ui/big_amount.dart';
import '../../ui/category_look.dart';
import '../../ui/icons.dart';
import '../../ui/large_text.dart';
import '../../ui/money_text.dart';
import '../../ui/palette.dart';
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
    this.partsOf,
    this.entry,
    this.goal,
    this.categoryId,
    this.goesTo,
    this.isCompact = false,
    this.isShort = false,
    this.amountRoom = 0,
    this.category,
    this.isCard = false,
    this.keys = AmountKeys.typing,
    super.key,
  });

  /// With `.` for decimals, whatever the region uses.
  final ValueListenable<String> typed;
  final int Function(String typed) amountOf;

  /// How much of an amount the chosen goal pays.
  final int Function(int amount) fromGoalOf;

  /// How an amount is shared with others. Null when it is not.
  final SplitParts? Function(int amount)? partsOf;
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

  /// Keeps to one line below the bar, where there is hardly room for more.
  final bool isShort;

  /// Kept free at both sides of the amount, for buttons that stand there.
  final double amountRoom;

  /// Shown with its picture on a card.
  final CategoryRow? category;

  /// For an expense that is typed in one line: the amount stands at the start,
  /// without the bar, and what it is for at the end.
  final bool isCard;

  /// What the next key does with the amount.
  final AmountKeys keys;

  /// How high the row with the amount is.
  static double amountHeight(BuildContext context, {required bool isCompact}) =>
      (isCompact ? 58 : 90) *
      MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.3).scale(10) /
      10;

  /// The least that the lines below the bar take. They always do, so that
  /// nothing jumps while typing.
  static double wordsHeight(BuildContext context, {required bool isShort}) {
    final higher = TextStyles.of(context).moreFor(2);
    return MediaQuery.textScalerOf(context).scale(
      isShort
          ? 25
          : hasLargeText(context)
          ? 62 + higher
          : 42 + higher,
    );
  }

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
    int typed,
  ) {
    // Only the own share is spending. The rest is lent.
    final parts = widget.partsOf?.call(typed);
    final amount = parts?.own ?? typed;
    final lending = parts?.lent ?? 0;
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

    final fromGoal = widget.fromGoalOf(typed);
    final isHere = data.period.contains(widget.day);
    final summary = data.summary(today, without: entry?.id);
    // The bar shows the month with the expense in it. Taking the amount off what
    // is left would be wrong when it only explains money that was missing.
    final after = isHere && amount > 0
        ? data.summary(
            today,
            without: entry?.id,
            trying: Entry(
              id: entry?.id ?? '',
              kind: EntryKind.expense,
              amount: amount,
              day: widget.day,
              fromGoal: fromGoal,
              recordedAt:
                  entry?.createdAt ??
                  ref.read(clockProvider)().millisecondsSinceEpoch,
            ),
            lending: lending,
          )
        : summary;
    ({MonthSummary? summary, int typed, _Line? first, _Line? second}) say(
      _Line? first, [
      _Line? second,
    ]) {
      // The wrong month matters more than what is left of this one.
      final hasOne = first == null || (widget.isShort && goesTo != null);
      return (
        summary: after,
        typed: isHere ? amount - fromGoal : 0,
        first: hasOne ? goesTo : first,
        second: hasOne ? null : goesTo ?? second,
      );
    }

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
      final MonthSummary(:daysLeft, :pace) = summary;
      if (pace == null || pace.amount <= 0) return null;
      if (daysLeft == 1) return (text: texts.perDayLast, strong: const []);
      final amount = format.roughly(pace.amount);
      return (text: texts.perDay(amount, pace.days), strong: [amount]);
    }

    if (entry != null) {
      // Only a part of a card bill is saved, and that is asked later.
      if (widget.categoryId == 'builtin-cardBill' &&
          entry.categoryId != widget.categoryId) {
        return say(null);
      }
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
          lending: lending,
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

  Widget _shaken(Widget child) => AnimatedBuilder(
    animation: _shake,
    builder: (context, child) => Transform.translate(
      offset: Offset(
        math.sin(_shake.value * math.pi * 4) * 7 * (1 - _shake.value),
        0,
      ),
      child: child,
    ),
    child: child,
  );

  Widget _card({required String typed, _Line? first, _Line? second}) {
    final styles = TextStyles.of(context);
    final isCompact = widget.isCompact;
    final isLarge = hasLargeText(context);
    // Beside a category there is only room for what matters most.
    final hasSecond =
        second != null && !isCompact && (widget.category == null || isLarge);
    Widget line(_Line line) =>
        MoneyText(line.text, strong: line.strong, style: styles.body);
    final words = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _shaken(
          Semantics(
            liveRegion: true,
            child: BigAmount.typed(
              typed,
              format: ref.watch(moneyFormatProvider),
              alignment: AlignmentDirectional.centerStart,
              style: isCompact
                  ? styles.sized(styles.heroMoney, 33, line: 38)
                  : styles.sized(styles.heroMoney, 48, line: 54),
            ),
          ),
        ),
        SizedBox(height: isCompact ? 1 : 4),
        // The lines keep their room, so that nothing jumps while typing.
        ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: MediaQuery.textScalerOf(context)
                .scale(isCompact ? 20 : 40 + styles.moreFor(2)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (first != null) line(first),
              if (hasSecond) line(second),
            ],
          ),
        ),
      ],
    );
    final category = widget.category;
    if (category == null) return words;
    final name = categoryName(
      Texts.of(context),
      name: category.name,
      builtIn: category.builtIn,
    );
    final icon = categoryIcon(icon: category.icon, builtIn: category.builtIn);
    final style = styles.body.copyWith(fontWeight: FontWeight.w600);
    if (isLarge) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          words,
          const SizedBox(height: 6),
          Semantics(
            liveRegion: true,
            child: Row(
              children: [
                IconPicture(icon, size: isCompact ? 28 : 40),
                const SizedBox(width: 10),
                Expanded(child: Text(name, style: style)),
              ],
            ),
          ),
        ],
      );
    }
    final width = isCompact ? 84.0 : 108.0;
    return Row(
      children: [
        Expanded(child: words),
        const SizedBox(width: 10),
        SizedBox(
          width: width,
          child: Semantics(
            liveRegion: true,
            child: Column(
              children: [
                IconPicture(icon, size: isCompact ? 34 : 70),
                SizedBox(height: isCompact ? 1 : 5),
                Text(
                  name,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textScaler: scalerForWholeWords(
                    context,
                    name,
                    style,
                    width: width,
                    isOneLine: true,
                  ),
                  style: style,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final styles = TextStyles.of(context);
    final format = ref.watch(moneyFormatProvider);
    final typed = widget.typed.value;
    final amount = widget.amountOf(typed);
    final (:summary, typed: slice, :first, :second) = _month(amount);
    final isCompact = widget.isCompact;
    if (widget.isCard) {
      return _card(typed: typed, first: first, second: second);
    }
    final height = AmountHead.amountHeight(context, isCompact: isCompact);
    final side = isCompact ? 18.0 : 22.0;

    return Stack(
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(side, height, side, 0),
          child: summary == null
              ? const SizedBox(height: Beam.height)
              : Beam(
                  summary: summary,
                  format: format,
                  typed: slice,
                  hasLegend: false,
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
                child: _shaken(
                  _Typed(typed: typed, isCompact: isCompact, keys: widget.keys),
                ),
              ),
            ),
            SizedBox(height: Beam.height + (isCompact ? 7 : 10)),
            ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: AmountHead.wordsHeight(
                  context,
                  isShort: widget.isShort,
                ),
              ),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: side),
                child: Column(
                  children: [
                    if (first != null)
                      _OneLine(
                        isOn: widget.isShort,
                        child: MoneyText(
                          first.text,
                          strong: first.strong,
                          textAlign: TextAlign.center,
                          // Whole sentences need two lines, and then there is
                          // no second one below them.
                          style: first.text.length > 34
                              ? styles.label
                              : styles.sized(styles.label, 18, line: 23),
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

/// Makes a long sentence smaller instead of starting a second line, which would
/// move everything below.
class _OneLine extends StatelessWidget {
  const _OneLine({required this.isOn, required this.child});

  final bool isOn;
  final Widget child;

  @override
  Widget build(BuildContext context) => isOn
      ? SizedBox(
          height: MediaQuery.textScalerOf(context).scale(23),
          child: FittedBox(fit: BoxFit.scaleDown, child: child),
        )
      : child;
}

/// What the next key does with the amount above the keys.
enum AmountKeys {
  /// It goes behind the last digit.
  typing,

  /// It begins a new amount in place of the one that was saved.
  replacing,

  /// The keys are not there until the amount is tapped.
  away,
}

/// The amount with the line where the next digit goes.
class _Typed extends ConsumerWidget {
  const _Typed({
    required this.typed,
    required this.isCompact,
    required this.keys,
  });

  final String typed;
  final bool isCompact;
  final AmountKeys keys;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final style = TextStyles.of(context).typedMoney;
    final ink = Palette.of(context).ink;
    return Semantics(
      liveRegion: true,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        // Digits run the same way everywhere.
        textDirection: TextDirection.ltr,
        children: [
          Flexible(
            child: DecoratedBox(
              // Like text that is selected.
              decoration: BoxDecoration(
                color: keys == AmountKeys.replacing
                    ? ink.withValues(alpha: 0.28)
                    : null,
                borderRadius: BorderRadius.circular(8),
              ),
              child: BigAmount.typed(
                typed,
                format: ref.watch(moneyFormatProvider),
                style: isCompact
                    ? style.copyWith(fontSize: 54, letterSpacing: -1.2)
                    : style,
              ),
            ),
          ),
          const SizedBox(width: 7),
          if (keys == AmountKeys.away)
            // As narrow as the line, so that the amount stays where it is.
            SizedBox(
              width: 2.5,
              height: 20,
              child: OverflowBox(
                maxWidth: 20,
                alignment: Alignment.centerLeft,
                child: LineIcon(AppIcon.pencil, size: 20, color: ink),
              ),
            )
          else
            DecoratedBox(
              decoration: BoxDecoration(
                color: keys == AmountKeys.typing ? ink : null,
              ),
              child: SizedBox(width: 2.5, height: isCompact ? 42 : 54),
            ),
        ],
      ),
    );
  }
}
