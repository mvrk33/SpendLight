import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/stores/ledger_store.dart';
import '../../domain/layout_prefs.dart';
import '../../domain/calendar.dart';
import '../../domain/month_rules.dart';
import '../../l10n/app_localizations.dart';
import '../../state/cloud.dart';
import '../../state/festivals.dart';
import '../../state/goals.dart';
import '../../state/layout.dart';
import '../../state/month_hints.dart';
import '../../state/month_starter.dart';
import '../../state/providers.dart';
import '../../state/suggestion_texts.dart';
import '../../ui/buttons.dart';
import '../../ui/cards.dart';
import '../../ui/dates.dart';
import '../../ui/empty_state.dart';
import '../../ui/hero_page.dart';
import '../../ui/icons.dart';
import '../../ui/lamp.dart';
import '../../ui/list_row.dart';
import '../../ui/money_card.dart';
import '../../ui/theme.dart';
import 'bills_section.dart';
import 'debts_row.dart';
import 'decisions.dart';
import 'festivals_section.dart';
import 'goals_and_limits.dart';
import 'month_suggestion.dart';
import 'setup_prompt.dart';
import 'shortcuts.dart';
import 'spending_section.dart';
import 'start_card.dart';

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
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && ref.read(cloudConfigProvider) != null) {
        ref
            .read(settingsStoreProvider)
            .beginBackupReminder(ref.read(todayProvider))
            .ignore();
      }
      if (mounted && ref.read(backupWishProvider.notifier).take()) {
        context.push('/files/cloud?first=1');
      }
    });
  }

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
        title: _titleOf(context, period, today),
        shortTitle: monthNameInShort(context, period),
        note: dates,
        isTitleLive: true,
        before: IconButton(
          onPressed: () => months.move(-1),
          icon: const LineIcon(AppIcon.previous),
          tooltip: texts.previousMonth,
        ),
        after: IconButton(
          onPressed: offset < MonthOffsetNotifier.furthestAhead
              ? () => months.move(1)
              : null,
          icon: const LineIcon(AppIcon.next),
          tooltip: texts.nextMonth,
        ),
        onTitle: () => context.push('/months'),
        actions: [
          IconButton(
            onPressed: () => context.push('/activity?search=1'),
            icon: const LineIcon(AppIcon.search),
            tooltip: texts.search,
          ),
        ],
        isFlooded: true,
        colour: hasAmounts && summary!.isOver ? CardColours.over : null,
        folded: hasAmounts
            ? FoldedLamp(summary: summary!, format: format)
            : null,
        hero: hasFailed
            ? null
            : data == null
            // As high as usual, so that nothing jumps.
            ? const SizedBox(height: 118)
            : IgnorePointer(
                ignoring: isOld,
                child: _Top(
                  data: data,
                  summary: summary!,
                  showsFestivals: layout!.shown.contains(
                    MonthSection.festivals,
                  ),
                ),
              ),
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

  /// The year only where it is another one. Months with two names keep both.
  static String _titleOf(BuildContext context, Period period, Day today) =>
      period.label.year == today.year && period.secondLabel == null
      ? shortMonthName(context, period)
      : monthName(context, period);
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

/// What is left, and what that makes for a day.
class _Top extends ConsumerWidget {
  const _Top({
    required this.data,
    required this.summary,
    required this.showsFestivals,
  });

  final MonthData data;
  final MonthSummary summary;
  final bool showsFestivals;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = Texts.of(context);
    final format = ref.watch(moneyFormatProvider);
    final today = ref.watch(todayProvider);
    final isNow = data.period.contains(today);
    final keepsFestivals =
        showsFestivals && ref.watch(areFestivalsKeptProvider(data.period));
    final pace = ref.watch(monthPaceProvider);
    // A few days say nothing about a month.
    final hasPace = pace != null && pace.spent.length >= 7;
    final ahead = pace == null ? '' : format.roughly(pace.ahead.abs());
    // "Left to spend" would look far too good before the bills are known.
    final top = Lamp(
      summary: summary,
      format: format,
      period: data.period,
      today: today,
      onTap: () => context.push('/breakdown'),
      onAddSalary: () => context.push('/salary'),
      onHide: data.needsSetup || !summary.hasSalary
          ? null
          : () => ref
                .read(settingsStoreProvider)
                .setHideAmounts(!format.isHidden)
                .ignore(),
      keepsPace: hasPace,
      pace: !hasPace || !isNow || summary.isOver
          ? null
          : pace.ahead >= 0
          ? texts.paceUnder(ahead)
          : texts.paceOver(ahead),
      note: isNow && keepsFestivals ? texts.festivalsKeptNote : null,
      unlit: data.needsSetup
          ? SetupPrompt(data: data, spent: summary.spent)
          : null,
    );
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onHorizontalDragEnd: (drag) {
        final speed = drag.primaryVelocity ?? 0;
        if (speed.abs() < 200) return;
        final isForward =
            (speed < 0) == (Directionality.of(context) == TextDirection.ltr);
        ref.read(monthOffsetProvider.notifier).move(isForward ? 1 : -1);
      },
      child: Padding(
        padding: const EdgeInsets.fromLTRB(0, 8, 0, 6),
        child: top,
      ),
    );
  }
}

/// How the month will probably end, for as long as there is nothing to ask.
class _OutlookRow extends ConsumerWidget {
  const _OutlookRow();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final range = ref.watch(monthRangeProvider);
    if (range == null) return const SizedBox.shrink();
    final (:lead, :text, amounts: _) = rangeText(
      Texts.of(context),
      range,
      ref.watch(moneyFormatProvider),
    );
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: GroupedList(
        children: [
          ListRow(
            leading: const IconTile(AppIcon.bulb),
            title: text,
            details: lead.replaceFirst(RegExp(r'[:：]\s*$'), ''),
            trailing: const RowArrow(),
            onTap: () => context.push('/range'),
          ),
        ],
      ),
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
    final texts = Texts.of(context);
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
    // The oldest first: its answer changes the month after it.
    final asking = isNow && !data.needsSetup
        ? ref.watch(earlierCarryProvider).value ?? data
        : data;
    final carry = data.needsSetup ? null : asking.undecidedCarry(today);
    final offersCheck = data.offersCheck(
      today,
      declinedOn: ref.watch(checkDeclinedProvider).value,
    );
    final canCover = !data.needsSetup && isNow && _canCover(ref, summary);
    final begun =
        isNow &&
        ref.watch(monthStartsProvider).value?.begun == data.period.id &&
        data.isSetUp;
    final oldBills = isNow && !data.needsSetup
        ? ref.watch(oldBillsProvider)
        : null;
    final isStarting = begun || oldBills != null || carry != null;
    // Nobody has to enter the due of a card, so that alone holds nothing back.
    final hasCards =
        isNow && !data.needsSetup && StartCard.cardsOf(data, ref).isNotEmpty;
    final decisions = [
      if (ref.watch(cloudProvider).value?.needsUser ?? false)
        const BackupDecision(),
      if (isNow && (isStarting || hasCards))
        StartCard(
          data: data,
          carry: carry == null ? null : (month: asking, left: carry),
          oldBills: oldBills,
          format: format,
        ),
      // The other questions wait for these.
      if (isStarting) ...[
        if (!isNow && carry != null)
          CarryDecision(data: data, left: carry, format: format),
      ] else if (offersCheck)
        CheckDecision(today: today)
      else if (canCover)
        const CoverDecision()
      else if (isNow &&
          !data.needsSetup &&
          (ref.watch(backupReminderProvider) ?? false))
        const NoBackupDecision(),
      ?update,
    ];

    // Before the list of what was spent, which can be long, and otherwise last.
    final spendingAt = sections.indexOf(MonthSection.spending);
    final friendsAt = spendingAt < 0 ? sections.length : spendingAt;
    final friends = SliverList.list(
      children: [
        if (isNow) const FriendsSection(),
        if (isNow) const MonthShortcuts(),
        if (isNow && suggestion == null) const _OutlookRow(),
      ],
    );

    return SliverMainAxisGroup(
      slivers: [
        SliverList.list(
          children: [
            _Unfolding(suggestion),
            if (!isNow)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                child: FilledButton(
                  style: quietButton(context),
                  onPressed: ref.read(monthOffsetProvider.notifier).toCurrent,
                  child: Text(
                    texts.backToMonth(
                      shortMonthName(context, ref.watch(currentPeriodProvider)),
                    ),
                  ),
                ),
              ),
            if (decisions.isNotEmpty) const SizedBox(height: 14),
            for (final (index, decision) in decisions.indexed)
              Padding(
                padding: EdgeInsets.only(top: index == 0 ? 0 : 10),
                child: decision,
              ),
            // So that a salary can be marked as received in any case.
            if (!showsBills && BillsSection.hasSalaryTile(data, summary, today))
              bills(hasBills: false),
          ],
        ),
        for (final (index, section) in sections.indexed) ...[
          if (index == friendsAt) friends,
          ...switch (section) {
            MonthSection.goals => [
              if (!data.needsSetup && isNow)
                SliverToBoxAdapter(child: GoalsSoon(data: data)),
              if (!data.needsSetup && isNow)
                SliverToBoxAdapter(
                  child: GoalsWaiting(data: data, summary: summary),
                ),
            ],
            MonthSection.festivals => [
              if (!data.needsSetup && data.period.end > today)
                SliverToBoxAdapter(
                  child: FestivalsSection(period: data.period, isNow: isNow),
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
        ],
        if (friendsAt == sections.length) friends,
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
