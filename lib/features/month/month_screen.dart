import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/db/app_database.dart';
import '../../data/stores/ledger_store.dart';
import '../../domain/calendar.dart';
import '../../domain/models.dart';
import '../../domain/month_rules.dart';
import '../../l10n/app_localizations.dart';
import '../../state/goals.dart';
import '../../state/pay_bill.dart';
import '../../state/providers.dart';
import '../../ui/beam.dart';
import '../../ui/category_look.dart';
import '../../ui/dates.dart';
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
            Text(monthName(context, period), maxLines: 1),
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

class _MonthBody extends ConsumerWidget {
  const _MonthBody({required this.data});

  final MonthData data;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = Texts.of(context);
    final styles = Theme.of(context).textTheme;
    final today = ref.watch(todayProvider);
    final format = ref.watch(moneyFormatProvider);
    final summary = data.summary(today);

    return CustomScrollView(
      slivers: [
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
        if (data.offersCheck(
          today,
          declinedOn: ref.watch(checkDeclinedProvider).value,
        ))
          SliverToBoxAdapter(child: _CheckOffer(today: today)),
        if (!data.needsSetup)
          if (data.undecidedCarry(today) case final left?)
            SliverToBoxAdapter(
              child: _CarryRow(data: data, left: left, format: format),
            ),
        if (!data.needsSetup && data.period.contains(today))
          SliverToBoxAdapter(
            child: _GoalRow(data: data, summary: summary, format: format),
          ),
        const SliverToBoxAdapter(child: Divider()),
        SliverToBoxAdapter(
          child: _FixedSection(data: data, summary: summary, format: format),
        ),
        const SliverToBoxAdapter(child: Divider()),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
            child: Semantics(
              header: true,
              child: Text(texts.spending, style: styles.titleMedium),
            ),
          ),
        ),
        if (data.entries.isEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
              child: Text(texts.spendingNone, style: styles.bodyMedium),
            ),
          ),
        SliverList.builder(
          itemCount: data.entries.length,
          itemBuilder: (context, index) {
            final entry = data.entries[index];
            final startsDay =
                index == 0 || data.entries[index - 1].day != entry.day;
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
                _EntryTile(
                  entry: entry,
                  category: data.categories[entry.categoryId],
                  cameBack: data.cameBack[entry.id] ?? 0,
                  format: format,
                ),
              ],
            );
          },
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 24)),
      ],
    );
  }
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
            child: Text(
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

/// What there is to do for goals: set this month's part aside, or take some
/// back when more was spent than planned.
class _GoalRow extends ConsumerWidget {
  const _GoalRow({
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
    final goals = ref.watch(goalsProvider(data.period)).value;
    if (goals == null || !summary.hasSalary) return const SizedBox.shrink();
    final suggested = ref.watch(goalPlanProvider(data.period))?.suggested ?? 0;
    final (path, text) = summary.isOver && goals.any((g) => g.balance > 0)
        ? ('/goals/take', texts.goalCover)
        // Setting more aside than is left would only make the month go over.
        : suggested > 0 && suggested <= summary.left
        ? ('/goals/set-aside', texts.goalsWaiting(format(suggested)))
        : (null, '');
    if (path == null) return const SizedBox.shrink();
    return ListTile(
      onTap: () => context.push(path),
      title: Text(text, style: styles.bodyLarge),
      trailing: const Icon(Icons.chevron_right),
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
            CheckboxListTile(
              value: false,
              onChanged: (_) => _pay(item),
              checkboxSemanticLabel: texts.markPaid(item.name),
              controlAffinity: ListTileControlAffinity.leading,
              title: Text(item.name, style: styles.bodyLarge),
              subtitle: item.dueDate == null
                  ? null
                  : Text(
                      texts.dueOn(shortDate(context, item.dueDate!)),
                      style: styles.labelMedium,
                    ),
              secondary: Text(
                format(item.planned),
                style: _amountStyle(styles),
              ),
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

class _EntryTile extends StatelessWidget {
  const _EntryTile({
    required this.entry,
    required this.category,
    required this.cameBack,
    required this.format,
  });

  final EntryRow entry;
  final CategoryRow? category;

  /// How much of this expense came back, in any month.
  final int cameBack;
  final MoneyFormat format;

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final styles = Theme.of(context).textTheme;
    if (entry.kind == EntryKind.income) {
      return ListTile(
        onTap: () => context.push('/income/${entry.id}'),
        leading: Icon(
          Icons.south_west_outlined,
          color: Palette.of(context).muted,
        ),
        title: Text(
          entry.note.isEmpty ? texts.extraIncome : entry.note,
          style: styles.bodyLarge,
        ),
        subtitle: entry.note.isEmpty
            ? null
            : Text(texts.extraIncome, style: styles.labelMedium),
        trailing: Text('+${format(entry.amount)}', style: _amountStyle(styles)),
      );
    }
    final name = categoryName(
      texts,
      name: category?.name,
      builtIn: category?.builtIn,
    );
    if (entry.kind == EntryKind.moneyBack) {
      return ListTile(
        onTap: () => context.push('/back/${entry.id}'),
        leading: Icon(Icons.undo_outlined, color: Palette.of(context).muted),
        title: Text(texts.moneyBack, style: styles.bodyLarge),
        subtitle: Text(
          [
            entry.note.isEmpty ? name : entry.note,
            if (entry.fromGoal > 0) texts.intoGoal(format(entry.fromGoal)),
          ].join(', '),
          style: styles.labelMedium,
        ),
        trailing: Text('+${format(entry.amount)}', style: _amountStyle(styles)),
      );
    }
    final details = [
      if (entry.note.isNotEmpty) name,
      if (entry.fromGoal > 0) texts.fromGoal(format(entry.fromGoal)),
      if (cameBack > 0) texts.cameBack(format(cameBack)),
    ].join(', ');
    return ListTile(
      onTap: () => context.push('/entry/${entry.id}'),
      leading: Icon(
        categoryIcon(icon: category?.icon, builtIn: category?.builtIn),
        color: Palette.of(context).muted,
      ),
      title: Text(
        entry.note.isEmpty ? name : entry.note,
        style: styles.bodyLarge,
      ),
      subtitle: details.isEmpty
          ? null
          : Text(details, style: styles.labelMedium),
      trailing: Text(format(entry.amount), style: _amountStyle(styles)),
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
