import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/stores/ledger_store.dart';
import '../../domain/layout_prefs.dart';
import '../../domain/month_range.dart';
import '../../domain/month_rules.dart';
import '../../l10n/app_localizations.dart';
import '../../state/cloud.dart';
import '../../state/goals.dart';
import '../../state/layout.dart';
import '../../state/month_hints.dart';
import '../../state/providers.dart';
import '../../state/suggestion_texts.dart';
import '../../ui/buttons.dart';
import '../../ui/dates.dart';
import '../../ui/empty_state.dart';
import '../../ui/hero_page.dart';
import '../../ui/icons.dart';
import '../../ui/lamp.dart';
import '../../ui/ledger.dart';
import '../../ui/money_format.dart';
import '../../ui/sheet.dart';
import 'bills_section.dart';
import 'debts_row.dart';
import 'decisions.dart';
import 'goals_and_limits.dart';
import 'month_suggestion.dart';
import 'setup_prompt.dart';
import 'shortcuts.dart';
import 'spending_section.dart';

class MonthScreen extends ConsumerStatefulWidget {
  const MonthScreen({super.key});

  @override
  ConsumerState<MonthScreen> createState() => _MonthScreenState();
}

class _MonthScreenState extends ConsumerState<MonthScreen> {
  /// Stays on the page while another month is read, or everything would vanish
  /// for a moment.
  MonthData? _last;

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final period = ref.watch(shownPeriodProvider);
    final offset = ref.watch(monthOffsetProvider);
    final months = ref.read(monthOffsetProvider.notifier);
    final month = ref.watch(shownMonthProvider);
    final layout = ref.watch(monthLayoutProvider).value;
    final today = ref.watch(todayProvider);
    final format = ref.watch(moneyFormatProvider);

    if (month.value case final data?) _last = data;
    // What was read before is still right enough. Another month is not.
    if (month.hasError && _last?.period.id != period.id) _last = null;
    final hasFailed = month.hasError && _last == null;
    // Without the layout, parts would jump into place a moment later.
    final data = layout == null ? null : _last;
    final summary = data?.summary(today);
    // What is still there from the month before must not be pressed.
    final isOld = data != null && data.period.id != period.id;
    final hasAmounts = data != null && !data.needsSetup;

    // Most months are those of the calendar, and need no dates.
    final dates = period.start.day == 1 && period.secondLabel == null
        ? null
        : texts.dateRange(
            shortDate(context, period.start),
            shortDate(context, period.lastDay),
          );

    return SuggestionPlace(
      builder: (context, suggestion, update) => HeroPage(
        title: monthName(context, period),
        shortTitle: monthNameInShort(context, period),
        note: dates,
        isTitleLive: true,
        actions: [
          IconButton(
            onPressed: () => months.move(-1),
            icon: const LineIcon(AppIcon.previous),
            tooltip: texts.previousMonth,
          ),
          IconButton(
            onPressed: offset < MonthOffsetNotifier.furthestAhead
                ? () => months.move(1)
                : null,
            icon: const LineIcon(AppIcon.next),
            tooltip: texts.nextMonth,
          ),
          const SettingsButton(),
        ],
        folded: hasAmounts
            ? FoldedLamp(summary: summary!, format: format)
            : null,
        hero: hasFailed
            ? null
            : data == null
            // As high as usual, so that nothing jumps.
            ? const SizedBox(height: 150)
            : IgnorePointer(
                ignoring: isOld,
                child: Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: _hero(data, summary!),
                ),
              ),
        overlapping: !hasAmounts || layout == null
            ? null
            : IgnorePointer(
                ignoring: isOld,
                child: _MonthLedger(
                  data: data,
                  summary: summary!,
                  offersGoals: layout.shown.contains(MonthSection.goals),
                  hasSuggestion: suggestion != null,
                ),
              ),
        overlap: 34,
        cardGap: 14,
        space: 22,
        slivers: [
          if (hasFailed)
            SliverToBoxAdapter(
              child: ReadFailed(
                onRetry: () => ref.invalidate(monthDataProvider(period)),
              ),
            ),
          if (data != null)
            SliverIgnorePointer(
              ignoring: isOld,
              sliver: _MonthBody(
                data: data,
                layout: layout!,
                suggestion: suggestion,
                update: update,
              ),
            ),
        ],
      ),
    );
  }

  Widget _hero(MonthData data, MonthSummary summary) {
    final today = ref.watch(todayProvider);
    final format = ref.watch(moneyFormatProvider);
    // "Left to spend" would look far too good before the bills are known.
    return data.needsSetup
        ? Lamp(
            summary: summary,
            format: format,
            period: data.period,
            today: today,
            unlit: SetupPrompt(data: data, spent: summary.spent),
          )
        : Lamp(
            summary: summary,
            format: format,
            period: data.period,
            today: today,
            onTap: () => context.push('/breakdown'),
            onAddSalary: () => context.push('/salary'),
          );
  }
}

/// The one suggestion, which folds away once it is answered.
class _Unfolding extends StatelessWidget {
  const _Unfolding(this.child);

  final Widget? child;

  @override
  Widget build(BuildContext context) => AnimatedSize(
    duration: MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 250),
    curve: Curves.easeInOutCubic,
    alignment: Alignment.topCenter,
    child: switch (child) {
      final child? => Padding(
        padding: const EdgeInsets.only(top: 14),
        child: child,
      ),
      null => const SizedBox(width: double.infinity),
    },
  );
}

/// Fixed, goals and spent, each of which opens its page.
class _MonthLedger extends ConsumerWidget {
  const _MonthLedger({
    required this.data,
    required this.summary,
    required this.offersGoals,
    required this.hasSuggestion,
  });

  final MonthData data;
  final MonthSummary summary;
  final bool offersGoals;
  final bool hasSuggestion;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = Texts.of(context);
    final format = ref.watch(moneyFormatProvider);
    final offset = ref.watch(monthOffsetProvider);
    final isNow = data.period.contains(ref.watch(todayProvider));
    final suggested = ref.watch(goalPlanProvider(data.period))?.suggested ?? 0;
    // Setting more aside than is left would only make the month go over.
    final canSetAside =
        offersGoals &&
        isNow &&
        summary.hasSalary &&
        summary.left > 0 &&
        suggested <= summary.left;
    final range = hasSuggestion ? null : ref.watch(monthRangeProvider);

    return Ledger(
      summary: summary,
      format: format,
      onFixed: () => context.push('/bills'),
      // The plan is always about the month in progress.
      onGoals: isNow ? () => context.push('/plan') : null,
      onSetAside: canSetAside
          ? () => context.push(suggested > 0 ? '/goals/set-aside' : '/plan')
          : null,
      // There is nothing to look back at in a month to come.
      onSpent: offset > 0
          ? null
          : () {
              ref.read(insightsOffsetProvider.notifier).show(offset);
              context.push('/insights');
            },
      outlook: range == null ? null : _outlook(context, texts, range, format),
    );
  }

  Outlook _outlook(
    BuildContext context,
    Texts texts,
    MonthRange range,
    MoneyFormat format,
  ) {
    final (:lead, :text, :amounts) = rangeText(texts, range, format);
    return (
      lead: lead,
      text: text,
      amounts: amounts,
      onTap: () => context.push('/range'),
    );
  }
}

/// Everything below the amounts: what needs a decision, then the sections in the
/// order the user gave them.
class _MonthBody extends ConsumerWidget {
  const _MonthBody({
    required this.data,
    required this.layout,
    required this.suggestion,
    required this.update,
  });

  final MonthData data;
  final MonthLayout layout;
  final Widget? suggestion;

  /// About the app and not about money, so it only comes when nothing else does.
  final Widget? update;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final today = ref.watch(todayProvider);
    final format = ref.watch(moneyFormatProvider);
    final summary = data.summary(today);
    final isNow = data.period.contains(today);
    final sections = layout.shown;
    // The hero asks for the bills already.
    final showsBills =
        sections.contains(MonthSection.bills) &&
        !(data.needsSetup && data.fixed.isEmpty);
    Widget bills({required bool hasBills}) => BillsSection(
      key: ValueKey(data.period),
      data: data,
      summary: summary,
      hasBills: hasBills,
    );

    // What needs a decision cannot be hidden. About money there is one at a
    // time: what the month before left is part of what one has now, and both can
    // change whether anything is missing.
    final carry = data.needsSetup ? null : data.undecidedCarry(today);
    final offersCheck = data.offersCheck(
      today,
      declinedOn: ref.watch(checkDeclinedProvider).value,
    );
    final canCover = !data.needsSetup && isNow && _canCover(ref, summary);
    final decisions = [
      if (ref.watch(cloudProvider).value?.needsUser ?? false)
        const BackupDecision(),
      if (carry != null)
        CarryDecision(data: data, left: carry, format: format)
      else if (offersCheck)
        CheckDecision(today: today)
      else if (canCover)
        const CoverDecision(),
      ?update,
    ];

    return SliverMainAxisGroup(
      slivers: [
        SliverList.list(
          children: [
            const MonthShortcuts(),
            _Unfolding(suggestion),
            if (decisions.isNotEmpty) const SizedBox(height: 14),
            for (final (index, decision) in decisions.indexed)
              Padding(
                padding: EdgeInsets.only(top: index == 0 ? 0 : 10),
                child: decision,
              ),
            // So that a salary can be marked as received in any case.
            if (!showsBills && BillsSection.hasSalaryTile(data, summary, today))
              bills(hasBills: false),
            if (isNow) const DebtsRow(),
          ],
        ),
        for (final (index, section) in sections.indexed)
          ...switch (section) {
            MonthSection.goals => [
              if (!data.needsSetup && isNow)
                SliverToBoxAdapter(
                  child: GoalsWaiting(data: data, summary: summary),
                ),
            ],
            MonthSection.bills => [
              if (showsBills) SliverToBoxAdapter(child: bills(hasBills: true)),
            ],
            MonthSection.limits => [
              if (!data.needsSetup)
                SliverToBoxAdapter(
                  child: LimitsSection(
                    data: data,
                    summary: summary,
                    format: format,
                    isNow: isNow,
                  ),
                ),
            ],
            MonthSection.spending => [
              SpendingSection(
                key: ValueKey(data.period),
                data: data,
                isLast: index == sections.length - 1,
              ),
            ],
          },
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Center(
              child: LinkButton(
                Texts.of(context).arrangePage,
                icon: AppIcon.sliders,
                isQuiet: true,
                onPressed: () => context.push('/settings/month'),
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// Whether more was spent than there is and a goal could pay for it.
  bool _canCover(WidgetRef ref, MonthSummary summary) =>
      summary.hasSalary &&
      summary.isOver &&
      (ref.watch(goalsProvider(data.period)).value ?? const []).any(
        (goal) => goal.balance > 0,
      );
}
