import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/db/app_database.dart';
import '../../data/stores/ledger_store.dart';
import '../../domain/goal_plan.dart';
import '../../domain/models.dart';
import '../../domain/month_rules.dart';
import '../../l10n/app_localizations.dart';
import '../../state/goals.dart';
import '../../state/providers.dart';
import '../../ui/beam.dart';
import '../../ui/category_look.dart';
import '../../ui/money_format.dart';
import '../../ui/palette.dart';
import '../../ui/sheet.dart';
import 'goal_tile.dart';

/// What the money of coming months is for: goals in order of importance, and
/// limits for needs and wants.
class PlanScreen extends ConsumerWidget {
  const PlanScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = Texts.of(context);
    final styles = Theme.of(context).textTheme;
    final period = ref.watch(currentPeriodProvider);
    final goals = ref.watch(goalsProvider(period)).value;
    final data = ref.watch(monthDataProvider(period)).value;
    final plan = ref.watch(goalPlanProvider(period));
    final format = ref.watch(moneyFormatProvider);
    final appBar = AppBar(
      title: Text(texts.tabPlan),
      actions: const [SettingsButton(), SizedBox(width: 4)],
    );
    if (goals == null || data == null || plan == null) {
      return Scaffold(appBar: appBar);
    }

    final open = [
      for (final g in goals)
        if (g.goal.state != GoalState.done) g,
    ];
    final finished = [
      for (final g in goals)
        if (g.goal.state == GoalState.done) g,
    ];
    final shares = {for (final s in plan.shares) s.id: s};
    // From here on, the monthly amount is not enough. When it is this month
    // that has too little, the top of the page says so instead.
    final firstShort = (data.goalAmount ?? 0) == 0 || plan.possible != null
        ? -1
        : open.indexWhere((g) => shares[g.goal.id]?.isShort ?? false);

    void move(int from, int to) {
      final before = [for (final g in goals) g.goal.id];
      final ids = [for (final g in open) g.goal.id];
      ids.insert(to, ids.removeAt(from));
      final store = ref.read(goalStoreProvider);
      final messenger = ScaffoldMessenger.of(context);
      store.reorder([...ids, for (final g in finished) g.goal.id]);
      showUndo(
        messenger,
        texts,
        texts.goalsReordered,
        () => store.reorder(before),
      );
    }

    return Scaffold(
      appBar: appBar,
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: _Amount(data: data, plan: plan, format: format),
          ),
          if (open.isEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: Text(texts.goalsNone, style: styles.bodyMedium),
              ),
            ),
          SliverReorderableList(
            itemCount: open.length,
            onReorderItem: move,
            itemBuilder: (context, index) {
              final view = open[index];
              return Material(
                key: ValueKey(view.goal.id),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (index == firstShort) const _RunsOut(),
                    GoalTile(
                      view: view,
                      share: shares[view.goal.id],
                      format: format,
                      onTap: () => context.push('/goals/item/${view.goal.id}'),
                      trailing: _MoveHandle(
                        index: index,
                        count: open.length,
                        onMove: move,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: FilledButton(
                    onPressed: () => context.push('/goals/new'),
                    child: Text(texts.goalAdd),
                  ),
                ),
                if (finished.isNotEmpty)
                  ExpansionTile(
                    shape: const Border(),
                    title: Text(
                      texts.goalsFinished(finished.length),
                      style: styles.bodyLarge,
                    ),
                    children: [
                      for (final view in finished)
                        GoalTile(
                          view: view,
                          share: null,
                          format: format,
                          onTap: () =>
                              context.push('/goals/item/${view.goal.id}'),
                        ),
                    ],
                  ),
                const Divider(),
                _Budget(
                  data: data,
                  summary: data.summary(ref.watch(todayProvider)),
                  format: format,
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MoveHandle extends StatelessWidget {
  const _MoveHandle({
    required this.index,
    required this.count,
    required this.onMove,
  });

  final int index;
  final int count;
  final void Function(int from, int to) onMove;

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    if (count < 2) return const SizedBox.shrink();
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Dragging is not possible for everyone.
        PopupMenuButton<int>(
          tooltip: texts.goalMove,
          onSelected: (to) => onMove(index, to),
          itemBuilder: (context) => [
            if (index > 0) ...[
              PopupMenuItem(value: 0, child: Text(texts.moveTop)),
              PopupMenuItem(value: index - 1, child: Text(texts.moveUp)),
            ],
            if (index < count - 1) ...[
              PopupMenuItem(value: index + 1, child: Text(texts.moveDown)),
              PopupMenuItem(value: count - 1, child: Text(texts.moveBottom)),
            ],
          ],
        ),
        ExcludeSemantics(
          child: ReorderableDragStartListener(
            index: index,
            child: const SizedBox.square(
              dimension: 48,
              child: Icon(Icons.drag_handle),
            ),
          ),
        ),
      ],
    );
  }
}

class _RunsOut extends StatelessWidget {
  const _RunsOut();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
    child: Column(
      spacing: 6,
      children: [
        const Divider(),
        Text(
          Texts.of(context).goalsRunOut,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.labelMedium,
        ),
      ],
    ),
  );
}

/// The monthly amount, and what of it still has to be set aside.
class _Amount extends StatelessWidget {
  const _Amount({required this.data, required this.plan, required this.format});

  final MonthData data;
  final GoalPlan plan;
  final MoneyFormat format;

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final styles = Theme.of(context).textTheme;
    final amount = data.goalAmount;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(texts.goalsTitle, style: styles.titleMedium),
          Text(
            amount == null
                ? texts.goalsAmountNone
                : texts.goalsAmount(format(amount)),
            style: styles.bodyLarge,
          ),
          if (plan.possible case final possible?
              when plan.shares.any((s) => s.isShort))
            Text(
              possible > 0
                  ? texts.goalsLittleLeft(format(possible))
                  : data.salary == null || data.salaryState == SalaryState.late
                  ? texts.goalsNoSalary
                  : texts.goalsNothingLeft,
              style: styles.bodyMedium,
            ),
          if (plan.unused > 0 && plan.shares.isNotEmpty)
            Text(
              texts.goalsUnused(format(plan.unused)),
              style: styles.bodyMedium,
            ),
          Wrap(
            spacing: 8,
            children: [
              if (plan.suggested > 0 && !data.needsSetup)
                FilledButton(
                  onPressed: () => context.push('/goals/set-aside'),
                  child: Text(texts.setAsideAmount(format(plan.suggested))),
                ),
              TextButton(
                onPressed: () => context.push('/goals/amount'),
                child: Text(
                  amount == null ? texts.goalsAmountChoose : texts.change,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Budget extends ConsumerWidget {
  const _Budget({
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
    final all = ref.watch(allCategoriesProvider).value ?? const <CategoryRow>[];
    final limited = [
      for (final c in all)
        if (data.limits.containsKey(c.id)) c,
    ];
    final hasLimits =
        data.limits.containsKey('need') || data.limits.containsKey('want');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          child: Semantics(
            header: true,
            child: Text(texts.budgetTitle, style: styles.titleMedium),
          ),
        ),
        for (final (name, amount, limit, part) in [
          (texts.needs, summary.needs, data.limits['need'], BeamPart.fixed),
          (texts.wants, summary.wants, data.limits['want'], BeamPart.spent),
          (texts.savings, summary.savings, data.goalAmount, BeamPart.goals),
        ])
          _LimitRow(
            name: name,
            amount: amount,
            limit: limit,
            part: part,
            format: format,
            // Saving more than planned is no problem.
            canBeOver: part != BeamPart.goals,
          ),
        if (summary.unsorted != 0)
          _LimitRow(
            name: texts.notSorted,
            amount: summary.unsorted,
            limit: null,
            part: BeamPart.spent,
            format: format,
          ),
        for (final category in limited)
          _LimitRow(
            name: categoryName(
              texts,
              name: category.name,
              builtIn: category.builtIn,
            ),
            amount: summary.byCategory[category.id] ?? 0,
            limit: data.limits[category.id],
            part: BeamPart.spent,
            format: format,
            onTap: () => context.push('/budget/category/${category.id}'),
          ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Wrap(
            children: [
              TextButton(
                onPressed: () => context.push('/budget'),
                child: Text(hasLimits ? texts.budgetChange : texts.budgetSet),
              ),
              TextButton(
                onPressed: () => context.push('/budget/new-category'),
                child: Text(texts.budgetCategory),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _LimitRow extends StatelessWidget {
  const _LimitRow({
    required this.name,
    required this.amount,
    required this.limit,
    required this.part,
    required this.format,
    this.canBeOver = true,
    this.onTap,
  });

  final String name;
  final int amount;
  final int? limit;
  final BeamPart part;
  final MoneyFormat format;
  final bool canBeOver;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final styles = Theme.of(context).textTheme;
    final limit = this.limit;
    final isOver = canBeOver && limit != null && amount > limit;
    final numbers = Text(
      limit == null
          ? format(amount)
          : isOver
          ? texts.limitOver(format(amount - limit), format(limit))
          : texts.ofAmount(format(amount), format(limit)),
      style: styles.bodyLarge!.copyWith(
        color: isOver ? Palette.of(context).over : null,
      ),
    );
    final row = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 6,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: 16,
            children: [
              Text(name, style: styles.bodyLarge),
              numbers,
            ],
          ),
          if (limit != null && !format.isHidden)
            PatternBar(
              part: part,
              share: limit == 0 ? 1 : amount / limit,
              isOver: isOver,
            ),
        ],
      ),
    );
    return onTap == null
        ? MergeSemantics(child: row)
        : InkWell(
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: row,
            ),
          );
  }
}
