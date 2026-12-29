import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/stores/ledger_store.dart';
import '../../domain/calendar.dart';
import '../../l10n/app_localizations.dart';
import '../../state/goals.dart';
import '../../state/insights.dart';
import '../../state/providers.dart';
import '../../ui/dates.dart';
import '../../ui/icons.dart';
import '../../ui/large_text.dart';
import '../../ui/money_text.dart';
import '../../ui/palette.dart';
import '../../ui/sheet.dart';
import '../../ui/text_styles.dart';
import '../../ui/theme.dart';

/// All months of a year, to go to one of them at once. Those that are over say
/// what was left.
class MonthsSheet extends ConsumerStatefulWidget {
  const MonthsSheet({this.isForInsights = false, super.key});

  /// Insights looks back by itself, and never ahead.
  final bool isForInsights;

  @override
  ConsumerState<MonthsSheet> createState() => _MonthsSheetState();
}

class _MonthsSheetState extends ConsumerState<MonthsSheet> {
  late var _year = widget.isForInsights
      ? ref.read(shownInsightsProvider)?.month.period.label.year ??
            ref.read(currentPeriodProvider).label.year
      : ref.read(shownPeriodProvider).label.year;

  void _go(int offset) {
    if (widget.isForInsights) {
      ref.read(insightsOffsetProvider.notifier).show(offset);
    } else {
      ref.read(monthOffsetProvider.notifier).show(offset);
    }
    closeSheet(context);
  }

  /// The months named after [year], counted from [current]. Eleven when a change
  /// of the start day made one of them as long as two.
  static List<int> _offsetsOf(
    MonthCalendar calendar,
    Period current,
    int year,
  ) {
    var month = current;
    var offset = 0;
    for (; month.label.year >= year; offset--) {
      month = calendar.before(month);
    }
    for (; month.label.year < year; offset++) {
      month = calendar.after(month);
    }
    final offsets = <int>[];
    for (; month.label.year == year; offset++) {
      offsets.add(offset);
      month = calendar.after(month);
    }
    return offsets;
  }

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final current = ref.watch(currentPeriodProvider);
    final now = current.label;
    final calendar =
        ref.watch(calendarProvider).value ?? MonthCalendar(const StartDay(1));
    final offsets = _offsetsOf(calendar, current, _year);
    final insights = widget.isForInsights
        ? ref.watch(shownInsightsProvider)
        : null;
    final shown = widget.isForInsights
        ? insights?.offset ?? 0
        : ref.watch(monthOffsetProvider);
    final last = widget.isForInsights ? 0 : MonthOffsetNotifier.furthestAhead;
    // Insights begins with the first month that has anything in it.
    final oldest = insights?.data.oldest;
    final first = !widget.isForInsights
        ? null
        : oldest == null
        ? 0
        : calendar.stepsBetween(current, oldest);
    bool canShow(int offset) =>
        offset <= last && (first == null || offset >= first);

    // Nothing is left yet of a month that is still to come.
    final begin = max(offsets.first, first ?? offsets.first);
    final count = min(offsets.last, -1) - begin + 1;
    final past = count <= 0
        ? null
        : ref
              .watch(
                monthsDataProvider((
                  last: calendar.step(current, begin + count - 1),
                  count: count,
                )),
              )
              .value;
    MonthData? dataOf(int offset) =>
        past == null || offset < begin || offset >= begin + count
        ? null
        : past[offset - begin];

    return SheetBody(
      title: texts.tabMonth,
      children: [
        Row(
          children: [
            IconButton(
              onPressed: first != null && offsets.first <= first
                  ? null
                  : () => setState(() => _year--),
              icon: const LineIcon(AppIcon.previous),
              tooltip: '${_year - 1}',
            ),
            Expanded(
              child: Text(
                '$_year',
                textAlign: TextAlign.center,
                style: TextStyles.of(context).pageTitle,
              ),
            ),
            IconButton(
              onPressed: offsets.last >= last
                  ? null
                  : () => setState(() => _year++),
              icon: const LineIcon(AppIcon.next),
              tooltip: '${_year + 1}',
            ),
          ],
        ),
        GridView.count(
          crossAxisCount: hasLargeText(context) ? 2 : 3,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: hasLargeText(context) ? 1.7 : 1.72,
          padding: const EdgeInsets.symmetric(vertical: 6),
          children: [
            for (final offset in offsets)
              _Month(
                key: ValueKey((_year, offset)),
                offset: offset,
                data: dataOf(offset),
                isShown: offset == shown,
                isSpent: widget.isForInsights,
                onTap: canShow(offset) ? () => _go(offset) : null,
              ),
          ],
        ),
        if (shown != 0 || _year != now.year)
          FilledButton(
            style: quietButton(context),
            onPressed: () => _go(0),
            child: Text(
              texts.backToMonth(
                shortMonthName(context, ref.watch(currentPeriodProvider)),
              ),
            ),
          ),
      ],
    );
  }
}

class _Month extends ConsumerWidget {
  const _Month({
    required this.offset,
    required this.data,
    required this.isShown,
    required this.isSpent,
    required this.onTap,
    super.key,
  });

  final int offset;

  /// Null while it is read, and for a month that is not over.
  final MonthData? data;
  final bool isShown;

  /// Says what it cost, and not what was left.
  final bool isSpent;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = Palette.of(context);
    final styles = TextStyles.of(context);
    final calendar = ref.watch(calendarProvider).value;
    if (calendar == null) return const SizedBox.shrink();
    final period = calendar.step(ref.watch(currentPeriodProvider), offset);
    final summary = data?.summary(ref.watch(todayProvider));
    final amount = summary == null
        ? null
        : isSpent
        ? summary.billsAndSpending
        : summary.hasSalary
        ? summary.left
        : null;
    final left = amount == null
        ? null
        : ref.watch(moneyFormatProvider).roughly(amount);
    final ink = isShown
        ? palette.onChosen
        : onTap == null
        ? palette.quiet
        : palette.ink;
    return Semantics(
      selected: isShown,
      button: true,
      enabled: onTap != null,
      child: Material(
        color: isShown ? palette.chosen : palette.field,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    tinyMonthName(context, period),
                    style: styles.rowTitle.copyWith(color: ink),
                  ),
                  if (offset == 0 || left != null)
                    MoneyText(
                      left ?? Texts.of(context).goalChartNow,
                      style: styles.rowDetail.copyWith(
                        color: isShown ? palette.onChosen : null,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
