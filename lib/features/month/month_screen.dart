import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/db/app_database.dart';
import '../../data/stores/ledger_store.dart';
import '../../domain/calendar.dart';
import '../../domain/layout_prefs.dart';
import '../../domain/models.dart';
import '../../domain/month_rules.dart';
import '../../l10n/app_localizations.dart';
import '../../state/goals.dart';
import '../../state/layout.dart';
import '../../state/limits.dart';
import '../../state/pay_bill.dart';
import '../../state/cloud.dart';
import '../../state/lock.dart';
import '../../state/providers.dart';

import '../../ui/money_text.dart';
import '../../ui/large_text.dart';
import '../../ui/beam.dart';
import '../../ui/category_look.dart';
import '../../ui/dates.dart';
import '../../ui/limit_tile.dart';
import '../../ui/log_tile.dart';
import '../../ui/money_format.dart';
import '../../ui/palette.dart';
import '../../ui/sheet.dart';
import 'carry_sheet.dart';

class MonthScreen extends ConsumerWidget {
  const MonthScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = Texts.of(context);
    final period = ref.watch(shownPeriodProvider);
    final offset = ref.watch(monthOffsetProvider);
    final data = ref.watch(shownMonthProvider).value;
    final months = ref.read(monthOffsetProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        toolbarHeight: 72,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // The end of it is the year, which must not be cut off.
            Semantics(
              liveRegion: true,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(monthName(context, period), maxLines: 1),
              ),
            ),
            Text(
              texts.dateRange(
                shortDate(context, period.start),
                shortDate(context, period.lastDay),
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelMedium,
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () => months.move(-1),
            icon: const Icon(Icons.chevron_left),
            tooltip: texts.previousMonth,
          ),
          IconButton(
            onPressed: offset < MonthOffsetNotifier.furthestAhead
                ? () => months.move(1)
                : null,
            icon: const Icon(Icons.chevron_right),
            tooltip: texts.nextMonth,
          ),
          const SettingsButton(),
          const SizedBox(width: 4),
        ],
      ),
      body: data == null ? const SizedBox.shrink() : _MonthBody(data: data),
    );
  }
}

class _MonthBody extends ConsumerStatefulWidget {
  const _MonthBody({required this.data});

  final MonthData data;

  @override
  ConsumerState<_MonthBody> createState() => _MonthBodyState();
}

class _MonthBodyState extends ConsumerState<_MonthBody> {
  /// Entries shown while something else follows below them.
  static const _few = 10;

  /// The month whose entries are all shown. Another one starts folded.
  Period? _unfolded;

  @override
  Widget build(BuildContext context) {
    final data = widget.data;
    final texts = Texts.of(context);
    final today = ref.watch(todayProvider);
    final format = ref.watch(moneyFormatProvider);
    final layout = ref.watch(monthLayoutProvider).value;
    // It would only jump into place a moment later.
    if (layout == null) return const SizedBox.shrink();
    final summary = data.summary(today);
    final isNow = data.period.contains(today);
    final sections = layout.shown;

    return CustomScrollView(
      slivers: [
        // What is left, and whatever needs a decision, can not be hidden.
        SliverToBoxAdapter(
          child: data.needsSetup
              ? _SetupPrompt(data: data, summary: summary, format: format)
              : _Headline(
                  data: data,
                  summary: summary,
                  today: today,
                  format: format,
                ),
        ),
        if (ref.watch(cloudProvider).value?.needsUser ?? false)
          const SliverToBoxAdapter(child: _BackupRow()),
        if (data.offersCheck(
          today,
          declinedOn: ref.watch(checkDeclinedProvider).value,
        ))
          SliverToBoxAdapter(child: _CheckOffer(today: today)),
        if (!data.needsSetup) ...[
          if (data.undecidedCarry(today) case final left?)
            SliverToBoxAdapter(
              child: _CarryRow(data: data, left: left, format: format),
            ),
          if (isNow)
            SliverToBoxAdapter(
              child: _CoverRow(data: data, summary: summary),
            ),
        ],
        for (final (index, section) in sections.indexed)
          ...switch (section) {
            MonthSection.goals => [
              if (!data.needsSetup && isNow)
                SliverToBoxAdapter(
                  child: _SetAsideRow(
                    data: data,
                    summary: summary,
                    format: format,
                    hasDivider: index > 0,
                  ),
                ),
            ],
            MonthSection.bills => [
              const SliverToBoxAdapter(child: Divider()),
              SliverToBoxAdapter(
                child: _FixedSection(
                  data: data,
                  summary: summary,
                  format: format,
                ),
              ),
            ],
            MonthSection.limits => [
              if (!data.needsSetup)
                SliverToBoxAdapter(
                  child: _LimitsSection(
                    data: data,
                    summary: summary,
                    format: format,
                    isNow: isNow,
                  ),
                ),
            ],
            MonthSection.spending => _spending(
              isLast: index == sections.length - 1,
              today: today,
              format: format,
            ),
          },
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(4, 8, 4, 24),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton(
                onPressed: () => context.push('/settings/month'),
                child: Text(texts.arrangePage),
              ),
            ),
          ),
        ),
      ],
    );
  }

  List<Widget> _spending({
    required bool isLast,
    required Day today,
    required MoneyFormat format,
  }) {
    final data = widget.data;
    final texts = Texts.of(context);
    final styles = Theme.of(context).textTheme;
    final entries = data.entries;
    final isFolded =
        !isLast && entries.length > _few && _unfolded != data.period;
    return [
      const SliverToBoxAdapter(child: Divider()),
      SliverToBoxAdapter(
        child: _SectionHeader(
          title: texts.spending,
          button: texts.seeAll,
          // "See all" alone would not say what, next to the one for bills.
          label: texts.seeAllActivity,
          onPressed: () => context.push('/activity'),
        ),
      ),
      if (entries.isEmpty)
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
            child: Text(texts.spendingNone, style: styles.bodyMedium),
          ),
        ),
      SliverList.builder(
        itemCount: isFolded ? _few : entries.length,
        itemBuilder: (context, index) {
          final entry = entries[index];
          final startsDay = index == 0 || entries[index - 1].day != entry.day;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (startsDay)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                  child: Text(
                    dayName(context, entry.day, today),
                    style: styles.labelMedium,
                  ),
                ),
              _entryTile(entry, format),
            ],
          );
        },
      ),
      if (isFolded)
        SliverToBoxAdapter(
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: TextButton(
                onPressed: () => setState(() => _unfolded = data.period),
                child: Text(texts.showAll(entries.length)),
              ),
            ),
          ),
        ),
    ];
  }

  Widget _entryTile(EntryRow entry, MoneyFormat format) {
    final category = widget.data.categories[entry.categoryId];
    return LogTile(
      kind: switch (entry.kind) {
        EntryKind.expense => LogKind.expense,
        EntryKind.moneyBack => LogKind.moneyBack,
        EntryKind.income => LogKind.income,
      },
      text: entry.note,
      amount: entry.amount,
      format: format,
      category: categoryName(
        Texts.of(context),
        name: category?.name,
        builtIn: category?.builtIn,
      ),
      icon: categoryIcon(icon: category?.icon, builtIn: category?.builtIn),
      fromGoal: entry.fromGoal,
      cameBack: widget.data.cameBack[entry.id] ?? 0,
      onTap: () => context.push(switch (entry.kind) {
        EntryKind.expense => '/entry/${entry.id}',
        EntryKind.moneyBack => '/back/${entry.id}',
        EntryKind.income => '/income/${entry.id}',
      }),
    );
  }
}

/// The title of a section with a button that opens all of it.
class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    required this.button,
    required this.onPressed,
    this.label,
  });

  final String title;
  final String button;
  final String? label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 8, 8, 0),
    // Large text moves the button to its own line.
    child: SizedBox(
      width: double.infinity,
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Semantics(
            header: true,
            child: Text(title, style: Theme.of(context).textTheme.titleMedium),
          ),
          TextButton(
            onPressed: onPressed,
            child: Text(button, semanticsLabel: label),
          ),
        ],
      ),
    ),
  );
}

class _Headline extends StatelessWidget {
  const _Headline({
    required this.data,
    required this.summary,
    required this.today,
    required this.format,
  });

  final MonthData data;
  final MonthSummary summary;
  final Day today;
  final MoneyFormat format;

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final styles = Theme.of(context).textTheme;
    final palette = Palette.of(context);
    final days = summary.daysLeft;
    final perDay = summary.perDay;
    final period = data.period;

    final (label, amount) = !summary.hasSalary
        ? (texts.spentThisMonth, summary.fixedPaid + summary.spent)
        : summary.isOver
        ? (texts.overPlan, -summary.left)
        : (
            days != null
                ? texts.leftToSpend
                : period.end <= today
                ? texts.leftAtEnd
                : texts.leftPlanned,
            summary.left,
          );

    final content = Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: styles.bodyMedium),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: MoneyText(
              format(amount),
              style: TextStyle(
                fontSize: 44,
                height: 1.2,
                fontWeight: FontWeight.w600,
                color: summary.hasSalary && summary.isOver
                    ? palette.over
                    : palette.ink,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
          if (summary.hasSalary) ...[
            if (perDay != null && days != null && !summary.isOver)
              Text(
                days == 1
                    ? texts.perDayLast
                    : texts.perDay(format.roughly(perDay), days),
                style: styles.bodyLarge,
              ),
            if (summary.salaryNotReceived > 0 && period.start <= today)
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton.icon(
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.zero,
                    textStyle: styles.labelMedium,
                    foregroundColor: palette.muted,
                    alignment: AlignmentDirectional.centerStart,
                  ),
                  onPressed: () => context.push('/salary/status'),
                  iconAlignment: IconAlignment.end,
                  icon: const Icon(Icons.chevron_right, size: 18),
                  label: Text(
                    data.salaryState == SalaryState.late
                        ? texts.salaryLateNote
                        : texts.salaryNotReceived,
                  ),
                ),
              )
            else
              const SizedBox(height: 16),
            Beam(
              summary: summary,
              format: format,
              monthProgress: days == null
                  ? null
                  : (period.length - days + 0.5) / period.length,
            ),
          ],
        ],
      ),
    );

    if (!summary.hasSalary) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          content,
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(texts.addSalaryHint, style: styles.bodyMedium),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: () => context.push('/salary'),
                  child: Text(texts.addSalary),
                ),
              ],
            ),
          ),
        ],
      );
    }
    return Semantics(
      button: true,
      hint: texts.seeBreakdown,
      child: InkWell(
        onTap: () => context.push('/breakdown'),
        child: SizedBox(width: double.infinity, child: content),
      ),
    );
  }
}

/// Shown until the month's fixed expenses are known. "Left to spend" would look
/// far too good without them, so it is not shown yet.
class _SetupPrompt extends ConsumerWidget {
  const _SetupPrompt({
    required this.data,
    required this.summary,
    required this.format,
  });

  final MonthData data;
  final MonthSummary summary;
  final MoneyFormat format;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = Texts.of(context);
    final styles = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (summary.spent != 0) ...[
            Text(texts.spentThisMonth, style: styles.bodyMedium),
            Text(format(summary.spent), style: styles.headlineSmall),
            const SizedBox(height: 12),
          ],
          Text(
            texts.setUpHint(shortMonthName(context, data.copySources.first)),
            style: styles.bodyLarge,
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: [
              FilledButton(
                onPressed: () => context.push('/new-month'),
                child: Text(
                  texts.setUpMonth(shortMonthName(context, data.period)),
                ),
              ),
              TextButton(
                onPressed: () async {
                  final messenger = ScaffoldMessenger.of(context);
                  final month = shortMonthName(context, data.period);
                  final store = ref.read(ledgerStoreProvider);
                  final start = await store.startMonth(
                    period: data.period,
                    copy: const [],
                  );
                  showUndo(
                    messenger,
                    texts,
                    texts.monthStarted(0, month),
                    () => store.undoStart(start),
                  );
                },
                child: Text(texts.startEmpty),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Backups have stopped until the user does something. Believing in a backup that
/// is not made would be worse than having none.
class _BackupRow extends ConsumerWidget {
  const _BackupRow();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = Texts.of(context);
    final styles = Theme.of(context).textTheme;
    return ListTile(
      onTap: () => openAfterConfirming(context, ref, '/files/cloud'),
      title: Text(texts.cloudNeedsYou, style: styles.bodyLarge),
      trailing: Text(texts.cloudLook, style: styles.labelLarge),
    );
  }
}

/// A quiet reminder that last month's leftover or overspend is undecided.
class _CarryRow extends StatelessWidget {
  const _CarryRow({
    required this.data,
    required this.left,
    required this.format,
  });

  final MonthData data;
  final int left;
  final MoneyFormat format;

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final styles = Theme.of(context).textTheme;
    return ListTile(
      onTap: () => context.push('/carry'),
      title: Text(
        carrySentence(context, data, left, format),
        style: styles.bodyLarge,
      ),
      trailing: Text(texts.decide, style: styles.labelLarge),
    );
  }
}

/// Offers money from a goal when more was spent than planned. This is the only
/// place that does, so it always shows.
class _CoverRow extends ConsumerWidget {
  const _CoverRow({required this.data, required this.summary});

  final MonthData data;
  final MonthSummary summary;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!summary.hasSalary || !summary.isOver) return const SizedBox.shrink();
    final goals = ref.watch(goalsProvider(data.period)).value ?? const [];
    if (!goals.any((g) => g.balance > 0)) return const SizedBox.shrink();
    return ListTile(
      onTap: () => context.push('/goals/take'),
      title: Text(
        Texts.of(context).goalCover,
        style: Theme.of(context).textTheme.bodyLarge,
      ),
      trailing: const Icon(Icons.chevron_right),
    );
  }
}

/// This month's part for goals, until it is set aside.
class _SetAsideRow extends ConsumerWidget {
  const _SetAsideRow({
    required this.data,
    required this.summary,
    required this.format,
    required this.hasDivider,
  });

  final MonthData data;
  final MonthSummary summary;
  final MoneyFormat format;

  /// Without one it would look like part of the list above it.
  final bool hasDivider;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!summary.hasSalary) return const SizedBox.shrink();
    final suggested = ref.watch(goalPlanProvider(data.period))?.suggested ?? 0;
    // Setting more aside than is left would only make the month go over.
    if (suggested <= 0 || suggested > summary.left) {
      return const SizedBox.shrink();
    }
    return Column(
      children: [
        if (hasDivider) const Divider(),
        ListTile(
          onTap: () => context.push('/goals/set-aside'),
          title: Text(
            Texts.of(context).goalsWaiting(format(suggested)),
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          trailing: const Icon(Icons.chevron_right),
        ),
      ],
    );
  }
}

/// The limits that are set. Off until chosen, because Plan has them as well.
class _LimitsSection extends StatelessWidget {
  const _LimitsSection({
    required this.data,
    required this.summary,
    required this.format,
    required this.isNow,
  });

  final MonthData data;
  final MonthSummary summary;
  final MoneyFormat format;

  /// Limits are set from the month in progress on, so only there can they be
  /// changed.
  final bool isNow;

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final lines = [
      for (final line in limitLines(texts, data, summary))
        if (line.limit != null) line,
    ];
    if (lines.isEmpty && !isNow) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Divider(),
        _SectionHeader(
          title: texts.sectionLimits,
          button: texts.tabPlan,
          onPressed: () => context.push('/plan'),
        ),
        if (lines.isEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 4, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  texts.limitsNone,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                TextButton(
                  onPressed: () => context.push('/budget'),
                  child: Text(texts.budgetSet),
                ),
              ],
            ),
          ),
        for (final line in lines)
          LimitTile(
            name: line.name,
            amount: line.amount,
            limit: line.limit,
            part: line.part,
            canBeOver: line.canBeOver,
            format: format,
            onTap: !isNow
                ? null
                : line.categoryId == null
                ? () => context.push('/budget')
                : () => context.push('/budget/category/${line.categoryId}'),
          ),
      ],
    );
  }
}

class _FixedSection extends ConsumerStatefulWidget {
  const _FixedSection({
    required this.data,
    required this.summary,
    required this.format,
  });

  final MonthData data;
  final MonthSummary summary;
  final MoneyFormat format;

  @override
  ConsumerState<_FixedSection> createState() => _FixedSectionState();
}

class _FixedSectionState extends ConsumerState<_FixedSection> {
  static const _shown = 3;

  /// After a tick the next bill slides into the same place, and the second half
  /// of a double tap would pay that one too.
  final _sinceTick = Stopwatch();

  Future<void> _pay(FixedItemRow item) async {
    if (_sinceTick.isRunning && _sinceTick.elapsedMilliseconds < 400) return;
    _sinceTick
      ..reset()
      ..start();
    HapticFeedback.selectionClick();
    final texts = Texts.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final store = ref.read(ledgerStoreProvider);
    final when = await whenPaid(
      context,
      widget.data,
      item,
      ref.read(todayProvider),
    );
    if (!when.go) return;
    await store.markPaid(item.id, paidAt: when.at);
    showUndo(
      messenger,
      texts,
      '${item.name}: ${texts.paid}',
      () => store.markOpen(item.id),
    );
  }

  @override
  Widget build(BuildContext context) {
    final MonthData data = widget.data;
    final MoneyFormat format = widget.format;
    final texts = Texts.of(context);
    final styles = Theme.of(context).textTheme;
    final open = [
      for (final item in data.fixed)
        if (item.status == FixedStatus.open) item,
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 16, right: 8),
            // Large text moves the button to its own line.
            child: SizedBox(
              width: double.infinity,
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Semantics(
                    header: true,
                    child: Text(texts.fixedExpenses, style: styles.titleMedium),
                  ),
                  TextButton(
                    onPressed: () => context.push(
                      // The list also offers to copy from another month.
                      data.fixed.isEmpty && data.copySources.isEmpty
                          ? '/bills/new'
                          : '/bills',
                    ),
                    child: Text(
                      data.fixed.isEmpty ? texts.addFixed : texts.seeAll,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (open.isEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: Text(
                data.fixed.isEmpty ? texts.fixedNone : texts.fixedAllPaid,
                style: styles.bodyMedium,
              ),
            ),
          for (final item in open.take(_shown))
            Builder(
              builder: (context) {
                final placed = placeAmount(
                  context,
                  subtitle: item.dueDate == null
                      ? null
                      : Text(
                          texts.dueOn(shortDate(context, item.dueDate!)),
                          style: styles.labelMedium,
                        ),
                  amount: MoneyText(
                    format(item.planned),
                    style: _amountStyle(styles),
                  ),
                );
                return CheckboxListTile(
                  value: false,
                  onChanged: (_) => _pay(item),
                  checkboxSemanticLabel: texts.markPaid(item.name),
                  controlAffinity: ListTileControlAffinity.leading,
                  title: Text(item.name, style: styles.bodyLarge),
                  subtitle: placed.subtitle,
                  secondary: placed.trailing,
                );
              },
            ),
          if (open.length > _shown)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: Text(
                texts.fixedMore(open.length - _shown),
                style: styles.labelMedium,
              ),
            ),
        ],
      ),
    );
  }
}

TextStyle _amountStyle(TextTheme styles) => styles.bodyLarge!.copyWith(
  fontFeatures: const [FontFeature.tabularFigures()],
);

/// Offered after a week without entries. It never says how many were missed.
class _CheckOffer extends ConsumerWidget {
  const _CheckOffer({required this.today});

  final Day today;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = Texts.of(context);
    final styles = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Divider(),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(texts.balanceOffer, style: styles.titleMedium),
              Text(texts.balanceOfferBody, style: styles.bodyMedium),
              Wrap(
                spacing: 8,
                children: [
                  TextButton(
                    onPressed: () => context.push('/balance'),
                    child: Text(texts.checkBalance),
                  ),
                  TextButton(
                    onPressed: () =>
                        ref.read(settingsStoreProvider).declineCheck(today),
                    child: Text(texts.dismiss),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
