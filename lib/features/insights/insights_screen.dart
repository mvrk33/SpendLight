import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/stores/ledger_store.dart';
import '../../domain/calendar.dart';
import '../../domain/insight_rules.dart';
import '../../domain/month_rules.dart';
import '../../l10n/app_localizations.dart';
import '../../state/insights.dart';
import '../../state/providers.dart';
import '../../ui/category_look.dart';
import '../../ui/dates.dart';
import '../../ui/empty_state.dart';
import '../../ui/money_format.dart';
import '../../ui/nav_bar.dart';
import '../../ui/palette.dart';
import '../../ui/sheet.dart';
import 'charts.dart';

/// Where the money went. Amounts side by side, without praise or blame.
class InsightsScreen extends ConsumerWidget {
  const InsightsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = Texts.of(context);
    final shown = ref.watch(shownInsightsProvider);
    final format = ref.watch(moneyFormatProvider);
    final offsets = ref.read(insightsOffsetProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        toolbarHeight: 72,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(texts.tabInsights, maxLines: 1),
            if (shown != null && shown.data.oldest != null)
              Semantics(
                liveRegion: true,
                child: Text(
                  monthName(context, shown.month.period),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelMedium,
                ),
              ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: shown?.canGoBack ?? false
                ? () => offsets.show(shown!.offset - 1)
                : null,
            icon: const Icon(Icons.chevron_left),
            tooltip: texts.previousMonth,
          ),
          IconButton(
            onPressed: shown?.canGoForward ?? false
                ? () => offsets.show(shown!.offset + 1)
                : null,
            icon: const Icon(Icons.chevron_right),
            tooltip: texts.nextMonth,
          ),
          const SettingsButton(),
          const SizedBox(width: 4),
        ],
      ),
      body: shown == null
          ? const SizedBox.shrink()
          : shown.data.oldest == null
          ? EmptyState(
              title: texts.insightsEmptyTitle,
              body: texts.insightsEmptyBody,
            )
          : format.isHidden
          ? const _Hidden()
          : _Charts(shown: shown, format: format),
    );
  }
}

/// Bars and the order of categories would give away what the dots hide.
class _Hidden extends ConsumerWidget {
  const _Hidden();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = Texts.of(context);
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          Text(
            texts.insightsHidden,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          FilledButton(
            onPressed: () =>
                ref.read(settingsStoreProvider).setHideAmounts(false),
            child: Text(texts.showAmounts),
          ),
        ],
      ),
    );
  }
}

class _Charts extends ConsumerWidget {
  const _Charts({required this.shown, required this.format});

  final ShownInsights shown;
  final MoneyFormat format;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = Texts.of(context);
    final styles = Theme.of(context).textTheme;
    final today = ref.watch(todayProvider);
    final asTables = ref.watch(insightTablesProvider).value ?? false;
    final month = insightMonth(shown.month, today);
    final months = [
      for (final data in shown.data.months) insightMonth(data, today),
    ];
    final isTrend = months.where((m) => !m.isEmpty).length > 1;

    return ListView(
      padding: EdgeInsets.only(bottom: roomBelow(context)),
      children: [
        if (month.isEmpty)
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              texts.insightsNothing(monthName(context, month.period)),
              style: styles.bodyLarge,
            ),
          )
        else ...[
          _Categories(
            // Starts folded again in another month.
            key: ValueKey(month.period),
            data: shown.month,
            month: month,
            format: format,
            hasBars: !asTables,
          ),
          const Divider(height: 32),
        ],
        if (month.hasSpending) ...[
          _PaceCard(
            month: month,
            before: insightMonth(shown.before, today),
            firstLogged: shown.data.firstLogged,
            today: today,
            format: format,
            asTable: asTables,
          ),
          const Divider(height: 32),
        ],
        _Trend(
          months: months,
          chosen: shown.index,
          firstLogged: shown.data.firstLogged,
          today: today,
          format: format,
          asTable: asTables,
          isTrend: isTrend,
          oldest: shown.data.oldest!,
          onChosen: (index) => ref
              .read(insightsOffsetProvider.notifier)
              .show(shown.offset + index - shown.index),
        ),
        const Divider(height: 32),
        SwitchListTile(
          value: asTables,
          onChanged: ref.read(settingsStoreProvider).setInsightTables,
          title: Text(texts.insightsTables, style: styles.bodyLarge),
        ),
      ],
    );
  }
}

class _Title extends StatelessWidget {
  const _Title(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
    child: Semantics(
      header: true,
      child: Text(text, style: Theme.of(context).textTheme.titleMedium),
    ),
  );
}

/// A sentence under a title.
class _Note extends StatelessWidget {
  const _Note(this.text, {this.isMain = false});

  final String text;
  final bool isMain;

  @override
  Widget build(BuildContext context) {
    final styles = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 6),
      child: Text(text, style: isMain ? styles.bodyLarge : styles.bodyMedium),
    );
  }
}

/// A name and an amount that move under each other when they do not fit.
class _Pair extends StatelessWidget {
  const _Pair(this.name, this.amount);

  final String name;
  final String amount;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodyLarge!;
    return SizedBox(
      width: double.infinity,
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        spacing: 16,
        children: [
          Text(name, style: style),
          Text(
            amount,
            style: style.copyWith(
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

class _Categories extends ConsumerStatefulWidget {
  const _Categories({
    required this.data,
    required this.month,
    required this.format,
    required this.hasBars,
    super.key,
  });

  final MonthData data;
  final InsightMonth month;
  final MoneyFormat format;
  final bool hasBars;

  @override
  ConsumerState<_Categories> createState() => _CategoriesState();
}

class _CategoriesState extends ConsumerState<_Categories> {
  var _isFolded = true;

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final format = widget.format;
    final summary = widget.month.summary;
    final categories = widget.data.categories;
    final order = [
      for (final c
          in categories.values.toList()
            ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder)))
        c.id,
    ];
    final bars = CategoryBars.of(
      summary,
      order,
      isFolded: _isFolded && widget.hasBars,
    );
    String name(String? id) => id == null
        ? texts.noCategory
        : categoryName(
            texts,
            name: categories[id]?.name,
            builtIn: categories[id]?.builtIn,
          );
    final total = summary.billsAndSpending;
    final top = bars.top(summary);

    Widget row(
      String title,
      int amount, {
      VoidCallback? onTap,
      bool isOutline = false,
      String? note,
    }) => MergeSemantics(
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 6,
              children: [
                _Pair(title, format(amount)),
                if (widget.hasBars && amount > 0)
                  ShareBar(share: amount / bars.longest, isOutline: isOutline),
                if (note != null)
                  Text(note, style: Theme.of(context).textTheme.labelMedium),
              ],
            ),
          ),
        ),
      ),
    );
    void open(String? id) => context.push('/insights/category/${id ?? 'none'}');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Title(texts.insightsWhere),
        if (total > 0)
          _Note(
            top == null
                ? texts.insightsTotal(format(total))
                : texts.insightsTotalTop(
                    format(total),
                    name(top),
                    format(summary.byCategory[top]!),
                  ),
            isMain: true,
          ),
        if (total <= 0 &&
            bars.shown.isEmpty &&
            bars.negative.isEmpty &&
            summary.paidFromGoals <= 0)
          _Note(
            texts.insightsNoSpending(
              shortMonthName(context, widget.month.period),
            ),
          ),
        if (summary.fixedOpen > 0)
          _Note(texts.insightsOpenBills(format(summary.fixedOpen))),
        if (summary.paidFromGoals > 0)
          _Note(texts.insightsGoals(format(summary.paidFromGoals))),
        for (final id in bars.shown)
          row(name(id), summary.byCategory[id]!, onTap: () => open(id)),
        if (bars.folded.isNotEmpty)
          row(
            texts.insightsSmaller(bars.folded.length),
            bars.foldedAmount,
            onTap: () => setState(() => _isFolded = false),
          ),
        if (summary.untracked > 0)
          row(
            texts.lineUntracked,
            summary.untracked,
            isOutline: true,
            note: texts.insightsUntracked,
          ),
        for (final id in bars.negative)
          row(
            name(id),
            summary.byCategory[id]!,
            onTap: () => open(id),
            note: texts.insightsNegative,
          ),
      ],
    );
  }
}

class _PaceCard extends StatelessWidget {
  const _PaceCard({
    required this.month,
    required this.before,
    required this.firstLogged,
    required this.today,
    required this.format,
    required this.asTable,
  });

  final InsightMonth month;
  final InsightMonth before;
  final Day? firstLogged;
  final Day today;
  final MoneyFormat format;
  final bool asTable;

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final pace = Pace.of(
      month,
      before: before,
      today: today,
      firstLogged: firstLogged,
    );
    final name = shortMonthName(context, month.period);
    final beforeName = shortMonthName(context, before.period);
    final isComparing = pace.reason == null;
    final through = month.period.end <= today ? month.period.lastDay : today;
    final amountBefore = pace.beforeAmount;

    Widget named(bool isNow, String text) => Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
      child: Row(
        spacing: 10,
        children: [
          if (!asTable) ExcludeSemantics(child: LineSample(isNow: isNow)),
          Expanded(
            child: Text(text, style: Theme.of(context).textTheme.bodyLarge),
          ),
        ],
      ),
    );
    // Only the days that were really compared are named.
    String days(int count, Period period, String name) => count == period.length
        ? texts.paceWhole(count, name)
        : texts.paceFirst(count, name);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Title(texts.insightsPace),
        if (!asTable)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: PaceChart(
              now: month.summary,
              period: month.period,
              through: through,
              before: isComparing ? before.summary : null,
              beforePeriod: before.period,
              beforeDays: pace.beforeDays,
            ),
          ),
        named(
          true,
          isComparing
              ? texts.paceLine(
                  days(pace.days, month.period, name),
                  format(pace.amount),
                )
              : month.period.contains(today)
              ? texts.paceSoFar(format(pace.amount))
              : texts.paceLine(name, format(pace.amount)),
        ),
        if (amountBefore != null)
          named(
            false,
            texts.paceLine(
              days(pace.beforeDays!, before.period, beforeName),
              format(amountBefore),
            ),
          ),
        if (asTable)
          for (final day in {
            for (final day in const [7, 14, 21, 28])
              if (day < pace.days) day,
          })
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 6),
              child: _Pair(
                texts.paceFirst(day, name),
                isComparing && day <= before.period.length
                    ? texts.paceBoth(
                        format(_at(month, day)),
                        beforeName,
                        format(_at(before, day)),
                      )
                    : format(_at(month, day)),
              ),
            ),
        const SizedBox(height: 4),
        if (pace.reason == NoPace.startedPartway)
          _Note(texts.pacePartway(beforeName)),
        _Note(texts.paceWhat),
        if (month.summary.untracked > 0 ||
            (isComparing && before.summary.untracked > 0))
          _Note(texts.paceNoUntracked),
        if (month.hasGoalPurchases || (isComparing && before.hasGoalPurchases))
          _Note(texts.paceNoGoals),
      ],
    );
  }

  static int _at(InsightMonth month, int day) =>
      month.summary.everydayThrough(month.period.start.addDays(day - 1));
}

class _Trend extends StatelessWidget {
  const _Trend({
    required this.months,
    required this.chosen,
    required this.firstLogged,
    required this.today,
    required this.format,
    required this.asTable,
    required this.isTrend,
    required this.oldest,
    required this.onChosen,
  });

  final List<InsightMonth> months;
  final int chosen;
  final Day? firstLogged;
  final Day today;
  final MoneyFormat format;
  final bool asTable;

  /// One month alone is no trend.
  final bool isTrend;

  /// Nothing before it can be chosen.
  final Period oldest;
  final ValueChanged<int> onChosen;

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final styles = Theme.of(context).textTheme;
    final palette = Palette.of(context);
    final groups = <(String, Color, int Function(MonthSummary))>[
      (texts.needs, palette.need, (s) => s.needs),
      (texts.wants, palette.want, (s) => s.wants),
      (texts.savings, palette.saving, (s) => s.savings),
      if (months.any((m) => !m.isEmpty && m.summary.unsorted != 0))
        (texts.notSorted, palette.muted, (s) => s.unsorted),
    ];
    final states = [
      for (final month in months)
        stateOf(month, today: today, firstLogged: firstLogged),
    ];
    final month = months[chosen];
    final amounts = [
      for (final m in months)
        if (!m.isEmpty)
          for (final (_, _, of) in groups) of(m.summary),
    ];
    final low = amounts.fold(0, math.min);
    final high = amounts.fold(1, math.max);

    String? stateName(int index) => switch (states[index]) {
      MonthState.empty => texts.stateEmpty,
      MonthState.soFar => texts.stateSoFar,
      MonthState.notSetUp => texts.stateNotSetUp,
      MonthState.startedPartway => texts.statePartway(
        shortDate(context, firstLogged!),
      ),
      MonthState.nothingLogged => texts.stateNothingLogged,
      MonthState.full => null,
    };
    String heading(int index) => [
      monthName(context, months[index].period),
      ?stateName(index),
    ].join(', ');
    String spoken(int index) => [
      heading(index),
      if (!months[index].isEmpty)
        for (final (name, _, of) in groups)
          '$name ${format(of(months[index].summary))}',
    ].join('. ');

    bool canChoose(int index) => months[index].period.start >= oldest.start;
    if (!isTrend || asTable) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Title(isTrend ? texts.insightsTrend : texts.insightsGroups),
          for (final (index, m) in months.indexed.toList().reversed)
            if (isTrend || index == chosen)
              if (!m.isEmpty || isTrend)
                MergeSemantics(
                  child: InkWell(
                    onTap: isTrend && canChoose(index)
                        ? () => onChosen(index)
                        : null,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(heading(index), style: styles.labelLarge),
                          if (!m.isEmpty)
                            for (final (name, _, of) in groups)
                              _Pair(name, format(of(m.summary))),
                        ],
                      ),
                    ),
                  ),
                ),
          if (!isTrend) _Note(texts.trendLater),
          _Note(texts.trendGroups),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Title(texts.insightsTrend),
        _Note(heading(chosen), isMain: true),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Stack(
            children: [
              // The chosen month, behind everything.
              Positioned.fill(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var i = 0; i < months.length; i++)
                      Expanded(
                        child: i == chosen
                            ? DecoratedBox(
                                decoration: BoxDecoration(
                                  color: palette.field,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              )
                            : const SizedBox.shrink(),
                      ),
                  ],
                ),
              ),
              ExcludeSemantics(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final (name, color, of) in groups) ...[
                      Padding(
                        padding: const EdgeInsets.only(top: 8, bottom: 4),
                        child: Row(
                          spacing: 8,
                          children: [
                            Container(
                              width: 12,
                              height: 12,
                              decoration: BoxDecoration(
                                color: color,
                                borderRadius: BorderRadius.circular(3),
                              ),
                            ),
                            Expanded(
                              child: _Pair(
                                name,
                                month.isEmpty ? '' : format(of(month.summary)),
                              ),
                            ),
                          ],
                        ),
                      ),
                      MonthColumns(
                        amounts: [
                          for (final m in months)
                            m.isEmpty ? null : of(m.summary),
                        ],
                        areFull: [
                          for (final state in states) state == MonthState.full,
                        ],
                        color: color,
                        low: low,
                        high: high,
                      ),
                    ],
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        for (final m in months)
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.all(2),
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  tinyMonthName(context, m.period),
                                  style: styles.labelMedium,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              Positioned.fill(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var i = 0; i < months.length; i++)
                      Expanded(
                        child: Semantics(
                          button: canChoose(i),
                          selected: i == chosen,
                          label: spoken(i),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(8),
                            onTap: canChoose(i) ? () => onChosen(i) : null,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        _Note(texts.trendOutline),
        _Note(texts.trendGroups),
      ],
    );
  }
}
