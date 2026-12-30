import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/family.dart';
import '../../domain/insight_rules.dart';
import '../../domain/month_rules.dart';
import '../../l10n/app_localizations.dart';
import '../../state/family.dart';
import '../../state/insights.dart';
import '../../state/providers.dart';
import '../../ui/big_amount.dart';
import '../../ui/cards.dart';
import '../../ui/category_look.dart';
import '../../ui/charts/chart_parts.dart';
import '../../ui/charts/day_by_day.dart';
import '../../ui/charts/money_ring.dart';
import '../../ui/charts/six_months.dart';
import '../../ui/dates.dart';
import '../../ui/empty_state.dart';
import '../../ui/hero_page.dart';
import '../../ui/hidden_card.dart';
import '../../ui/icons.dart';
import '../../ui/large_text.dart';
import '../../ui/list_row.dart';
import '../../ui/member_face.dart';
import '../../ui/money_format.dart';
import '../../ui/money_text.dart';
import '../../ui/palette.dart';
import '../../ui/pill_choice.dart';
import '../../ui/text_styles.dart';

/// Where the money went. Amounts side by side, without praise or blame.
class InsightsScreen extends ConsumerWidget {
  const InsightsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = Texts.of(context);
    final shown = ref.watch(shownInsightsProvider);
    final format = ref.watch(moneyFormatProvider);
    final today = ref.watch(todayProvider);
    final asTables = ref.watch(insightTablesProvider).value ?? false;
    final family = ref.watch(facesProvider);
    final isWhom = family.isNotEmpty && ref.watch(spendingForWhomProvider);
    final oldest = shown?.data.oldest;
    if (shown == null || oldest == null) {
      return HeroPage(
        title: texts.tabInsights,
        slivers: [
          if (shown != null)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.only(top: 40),
                child: EmptyState(
                  icon: AppIcon.bars,
                  title: texts.insightsEmptyTitle,
                  body: texts.insightsEmptyBody,
                ),
              ),
            ),
        ],
      );
    }

    final months = [
      for (final data in shown.data.months) insightMonth(data, today),
    ];
    final month = months[shown.index];
    // The title has to stay whole. What finds no room beside it moves down.
    final room =
        MediaQuery.widthOf(context) -
        32 -
        // The button for the settings.
        (TabPlace.isAround(context) ? 46 : 0) -
        Lettering.of(context)
            .widthOf(texts.tabInsights, TextStyles.of(context).monthTitle);
    final hasArrowsAbove = room >= 3 * 48;
    final hasTableAbove = room >= 4 * 48;
    // With large text everything is a table already.
    final canHaveTables = !format.isHidden && !hasLargeText(context);
    void showTables(bool isOn) =>
        ref.read(settingsStoreProvider).setInsightTables(isOn);

    return HeroPage(
      title: texts.tabInsights,
      actions: [
        if (hasArrowsAbove) _MonthArrows(shown),
        if (hasTableAbove && canHaveTables)
          IconButton(
            onPressed: () => showTables(!asTables),
            icon: LineIcon(asTables ? AppIcon.bars : AppIcon.table),
            tooltip: asTables ? texts.insightsAsCharts : texts.insightsAsTables,
          ),
      ],
      space: 24,
      hero: _Total(
        month: month,
        isGoingOn: month.period.contains(today),
        format: format,
        arrows: hasArrowsAbove ? null : _MonthArrows(shown),
      ),
      overlapping: format.isHidden
          ? HiddenCard(
              onShow: () =>
                  ref.read(settingsStoreProvider).setHideAmounts(false),
            )
          : SurfaceCard(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 11),
              child: SixMonths(
                months: months,
                chosen: shown.index,
                today: today,
                firstLogged: shown.data.firstLogged,
                oldest: oldest,
                format: format,
                planned: [
                  for (final data in shown.data.months)
                    if (data.period.contains(today)) ?data.goalAmount,
                ].firstOrNull,
                asTable: asTables,
                onChosen: (index) => ref
                    .read(insightsOffsetProvider.notifier)
                    .show(shown.offset + index - shown.index),
              ),
            ),
      slivers: [
        SliverList.list(
          children: [
            if (!format.isHidden) ...[
              if (_hasBlocks(month) && family.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                  child: PillChoice<bool>(
                    choices: [
                      (false, texts.insightsWhat),
                      (true, texts.insightsWhom),
                    ],
                    chosen: isWhom,
                    onChanged: (value) => ref
                        .read(spendingForWhomProvider.notifier)
                        .show(isWhom: value),
                  ),
                ),
              if (_hasBlocks(month) && isWhom)
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: _ForWhom(
                    family: family,
                    summary: month.summary,
                    format: format,
                  ),
                )
              else if (_hasBlocks(month))
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: _Categories(
                    shown: shown,
                    month: month,
                    asTable: asTables,
                  ),
                ),
              if (month.hasSpending)
                _ChartCard(
                  DayByDay(
                    month: month,
                    before: insightMonth(shown.before, today),
                    today: today,
                    firstLogged: shown.data.firstLogged,
                    format: format,
                    asTable: asTables,
                  ),
                ),
            ],
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: GroupedList(
                lineStart: GroupedList.settingLine,
                children: [
                  SettingRow(
                    icon: AppIcon.calendar,
                    title: texts.yearReview,
                    details: texts.yearReviewHint,
                    onTap: () => context.push('/year'),
                  ),
                  if (!hasTableAbove && canHaveTables)
                    SwitchRow(
                      icon: AppIcon.table,
                      title: texts.insightsTables,
                      isOn: asTables,
                      onChanged: showTables,
                    ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// Whether there is anything to say about categories.
  static bool _hasBlocks(InsightMonth month) {
    final summary = month.summary;
    return !month.isEmpty &&
        (summary.byCategory.values.any((amount) => amount != 0) ||
            summary.untracked > 0 ||
            summary.paidFromGoals > 0);
  }
}

/// To the month before and after the chosen one.
class _MonthArrows extends ConsumerWidget {
  const _MonthArrows(this.shown);

  final ShownInsights shown;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = Texts.of(context);
    final offsets = ref.read(insightsOffsetProvider.notifier);
    // Both always stay, so that a quick second tap never hits the other one.
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          onPressed: shown.canGoBack
              ? () => offsets.show(shown.offset - 1)
              : null,
          icon: const LineIcon(AppIcon.previous),
          tooltip: texts.previousMonth,
        ),
        IconButton(
          onPressed: shown.canGoForward
              ? () => offsets.show(shown.offset + 1)
              : null,
          icon: const LineIcon(AppIcon.next),
          tooltip: texts.nextMonth,
        ),
      ],
    );
  }
}

/// What the month cost, as the one large number.
class _Total extends StatelessWidget {
  const _Total({
    required this.month,
    required this.isGoingOn,
    required this.format,
    required this.arrows,
  });

  final InsightMonth month;
  final bool isGoingOn;
  final MoneyFormat format;

  /// Below the number, where the title row has no room for them.
  final Widget? arrows;

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final styles = TextStyles.of(context);
    final hasAmount = InsightsScreen._hasBlocks(month);
    final name = monthName(context, month.period);
    final shortName = shortMonthName(context, month.period);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 22),
          child: Semantics(
            liveRegion: true,
            button: true,
            child: InkWell(
              onTap: () => context.push('/insights/months'),
              borderRadius: BorderRadius.circular(12),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48),
                child: Row(
                  spacing: 6,
                  children: [
                    Flexible(
                      child: Text(
                        month.isEmpty
                            ? texts.insightsNothing(name)
                            : !hasAmount
                            ? texts.insightsNoSpending(shortName)
                            : isGoingOn
                            ? texts.insightsSoFar(shortName)
                            : texts.insightsWhole(name),
                        // Without a number below it, the sentence is the main
                        // thing.
                        style: hasAmount ? styles.label : styles.section,
                      ),
                    ),
                    LineIcon(AppIcon.down, size: 18, color: styles.ink),
                  ],
                ),
              ),
            ),
          ),
        ),
        if (hasAmount)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 22),
            // The words above it say so to a screen reader.
            child: GestureDetector(
              onTap: () => context.push('/insights/months'),
              excludeFromSemantics: true,
              child: BigAmount(month.summary.billsAndSpending, format: format),
            ),
          ),
        if (arrows case final arrows?)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: arrows,
          ),
      ],
    );
  }
}

class _Categories extends ConsumerWidget {
  const _Categories({
    required this.shown,
    required this.month,
    required this.asTable,
  });

  final ShownInsights shown;
  final InsightMonth month;
  final bool asTable;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = Texts.of(context);
    final categories = shown.month.categories;
    return SurfaceCard(
      padding: const EdgeInsets.fromLTRB(16, 13, 16, 11),
      child: MoneyRing(
        // Starts folded again in another month.
        key: ValueKey(month.period),
        summary: month.summary,
        order: [
          for (final category
              in categories.values.toList()
                ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder)))
            category.id,
        ],
        nameOf: (id) => id == null
            ? texts.noCategory
            : categoryName(
                texts,
                name: categories[id]?.name,
                builtIn: categories[id]?.builtIn,
              ),
        iconOf: (id) => categoryIcon(
          icon: categories[id]?.icon,
          builtIn: categories[id]?.builtIn,
        ),
        format: ref.watch(moneyFormatProvider),
        asTable: asTable,
        onOpen: (id) => context.push('/insights/category/${id ?? 'none'}'),
      ),
    );
  }
}

/// What the month cost for each of the family, the most first.
class _ForWhom extends StatelessWidget {
  const _ForWhom({
    required this.family,
    required this.summary,
    required this.format,
  });

  final List<Face> family;
  final MonthSummary summary;
  final MoneyFormat format;

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final styles = TextStyles.of(context);
    final palette = Palette.of(context);
    final ids = {for (final one in family) one.id};
    var everyone = 0;
    for (final MapEntry(key: id, value: amount) in summary.byMember.entries) {
      if (!ids.contains(id)) everyone += amount;
    }
    final all = <({Face? member, String name, int amount, String id})>[
      (member: null, name: texts.everyone, amount: everyone, id: 'everyone'),
      for (final one in family)
        (
          member: one,
          name: one.name,
          amount: summary.byMember[one.id] ?? 0,
          id: one.id,
        ),
    ]..sort((a, b) => b.amount.compareTo(a.amount));
    final most = all.first.amount;
    return GroupedList(
      children: [
        for (final one in all)
          MergeSemantics(
            child: InkWell(
              onTap: () => context.push('/insights/member/${one.id}'),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 7, 16, 7),
                child: Row(
                  spacing: 11,
                  children: [
                    MemberFace(one.member, size: 36),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: 5,
                        children: [
                          Wrap(
                            alignment: WrapAlignment.spaceBetween,
                            spacing: 12,
                            children: [
                              Text(one.name, style: styles.rowTitle),
                              MoneyText(
                                format(one.amount),
                                style: styles.rowMoney,
                              ),
                            ],
                          ),
                          ExcludeSemantics(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: LinearProgressIndicator(
                                value: most <= 0
                                    ? 0
                                    : (one.amount / most).clamp(0, 1),
                                minHeight: 8,
                                backgroundColor: palette.track,
                                color: memberColour(one.member, palette),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        if (summary.untracked > 0)
          ListRow(
            title: texts.lineUntracked,
            amount: format(summary.untracked),
          ),
      ],
    );
  }
}

class _ChartCard extends StatelessWidget {
  const _ChartCard(this.chart);

  final Widget chart;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 10),
    child: SurfaceCard(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 11),
      child: chart,
    ),
  );
}
