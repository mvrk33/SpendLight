import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/stores/goal_store.dart';
import '../../data/stores/ledger_store.dart';
import '../../domain/goal_plan.dart';
import '../../domain/models.dart';
import '../../domain/month_rules.dart';
import '../../l10n/app_localizations.dart';
import '../../state/goals.dart';
import '../../state/limits.dart';
import '../../state/providers.dart';
import '../../ui/big_amount.dart';
import '../../ui/buttons.dart';
import '../../ui/cards.dart';
import '../../ui/charts/plan_blocks.dart';
import '../../ui/dates.dart';
import '../../ui/goal_art.dart';
import '../../ui/goal_look.dart';
import '../../ui/goal_picture.dart';
import '../../ui/hero_page.dart';
import '../../ui/icons.dart';
import '../../ui/large_text.dart';
import '../../ui/limit_bar.dart';
import '../../ui/list_row.dart';
import '../../ui/money_format.dart';
import '../../ui/money_text.dart';
import '../../ui/money_tint.dart';
import '../../ui/move_handle.dart';
import '../../ui/palette.dart';
import '../../ui/section_header.dart';
import '../../ui/sheet.dart';
import '../../ui/surfaces.dart';
import '../../ui/text_styles.dart';
import 'coming_costs.dart';
import 'goal_row.dart';
import 'left_line.dart';
import 'occasions_section.dart';
import '../../ui/balanced_text.dart';

/// What the money of coming months is for: goals in order of importance, and
/// limits for needs and wants.
class PlanScreen extends ConsumerWidget {
  const PlanScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = Texts.of(context);
    final period = ref.watch(currentPeriodProvider);
    final goals = ref.watch(goalsProvider(period)).value;
    final data = ref.watch(monthDataProvider(period)).value;
    final plan = ref.watch(goalPlanProvider(period));
    final format = ref.watch(moneyFormatProvider);
    if (goals == null || data == null || plan == null) {
      return HeroPage(
        title: texts.tabPlan,
        actions: const [SettingsButton()],
        slivers: const [],
      );
    }

    final open = [
      for (final g in goals)
        if (g.goal.state != GoalState.done) g,
    ];
    final finished = [
      for (final g in goals)
        if (g.goal.state == GoalState.done) g,
    ];
    final summary = data.summary(ref.watch(todayProvider));

    return HeroPage(
      title: texts.tabPlan,
      actions: const [SettingsButton()],
      space: 18,
      hero: _Amount(
        data: data,
        summary: summary,
        plan: plan,
        goals: open,
        format: format,
      ),
      slivers: [
        SliverToBoxAdapter(
          child: SectionHeader(
            title: texts.goalsTitle,
            // Without goals the card has a large button for it.
            link: open.isEmpty ? null : texts.goalAdd,
            linkIcon: AppIcon.plus,
            onLink: () => context.push('/goals/new'),
          ),
        ),
        if (open.isEmpty)
          const SliverToBoxAdapter(child: _NoGoals())
        else
          _Goals(
            open: open,
            finished: finished,
            plan: plan,
            hasAmount: (data.goalAmount ?? 0) > 0,
            format: format,
          ),
        if (finished.isNotEmpty)
          SliverToBoxAdapter(
            child: _Finished(goals: finished, format: format),
          ),
        const SliverToBoxAdapter(child: ComingCosts()),
        const SliverToBoxAdapter(child: OccasionsSection()),
        SliverToBoxAdapter(
          child: _Limits(data: data, summary: summary, format: format),
        ),
      ],
    );
  }
}

/// The monthly amount, how the goals share it, and the button that sets it
/// aside. What that leaves is said before it is pressed.
class _Amount extends StatelessWidget {
  const _Amount({
    required this.data,
    required this.summary,
    required this.plan,
    required this.goals,
    required this.format,
  });

  final MonthData data;
  final MonthSummary summary;
  final GoalPlan plan;
  final List<GoalView> goals;
  final MoneyFormat format;

  /// Why the goals get less than planned, or null.
  String? _problem(Texts texts) {
    final possible = plan.possible;
    if (possible == null || !plan.shares.any((s) => s.isShort)) return null;
    return possible > 0
        ? texts.goalsLittleLeft(format(possible))
        : data.salary == null || data.salaryState == SalaryState.late
        ? texts.goalsNoSalary
        : texts.goalsNothingLeft;
  }

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final styles = TextStyles.of(context);
    final amount = data.goalAmount;
    if (amount == null) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: Text(
                texts.goalsAmountNone,
                style: styles.label.copyWith(fontSize: 17),
              ),
            ),
            const SizedBox(height: 14),
            MainButton(
              texts.goalsAmountChoose,
              // Only one button stands out, and without goals that is the one
              // that adds the first.
              kind: goals.isEmpty
                  ? MainButtonKind.outline
                  : MainButtonKind.primary,
              onPressed: () => context.push('/goals/amount'),
            ),
          ],
        ),
      );
    }

    final shares = {for (final s in plan.shares) s.id: s};
    final parts = <PlanPart>[
      for (final view in goals)
        if (shares[view.goal.id] case final share?)
          (
            name: view.goal.name,
            icon: goalIconFor(view.goal.type, view.goal.name),
            amount: share.share,
            isShort: share.isShort,
            onTap: () => context.push('/goals/item/${view.goal.id}'),
          ),
    ];
    final unused = parts.isEmpty ? 0 : plan.unused;
    // As a list for large text it would only repeat the goals right below.
    final shown = hasLargeText(context) ? const <PlanPart>[] : parts;
    final problem = _problem(texts);
    final suggested = data.needsSetup ? 0 : plan.suggested;
    final left = summary.left - suggested;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 2),
            child: Text(texts.goalsAmountTitle, style: styles.label),
          ),
          Row(
            children: [
              const SizedBox(width: 2),
              Expanded(child: BigAmount(amount, format: format)),
              LinkButton(
                texts.change,
                label: '${texts.change}: ${texts.goalsAmountTitle}',
                icon: AppIcon.pencil,
                // The words end where the button below them does.
                end: 0,
                onPressed: () => context.push('/goals/amount'),
              ),
            ],
          ),
          if (unused > 0 || shown.any((p) => p.amount > 0)) ...[
            const SizedBox(height: 6),
            PlanBlocks(parts: shown, format: format, unused: unused),
          ],
          if (problem != null) ...[
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: Balanced(
                child: MoneyText(problem, style: styles.bodySoft),
              ),
            ),
          ],
          if (suggested > 0) ...[
            const SizedBox(height: 12),
            MainButton(
              texts.setAsideAmount(format(suggested)),
              kind: MainButtonKind.setAside,
              onPressed: () => context.push('/goals/set-aside'),
            ),
            if (data.salary != null) ...[
              const SizedBox(height: 9),
              LeftLine(
                left < 0
                    ? texts.leavesTooMuch(format(-left))
                    : texts.goalsLeaves(
                        format(left),
                        shortMonthName(context, data.period),
                      ),
                amount: format(left.abs()),
                isLit: left > 0,
              ),
            ],
          ] else if (summary.goals > 0) ...[
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                LineIcon(
                  AppIcon.check,
                  size: 20,
                  stroke: 2.4,
                  color: Palette.of(context).savingInk,
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: MoneyText(
                    texts.goalsAllSet(format(summary.goals)),
                    strong: [format(summary.goals)],
                    style: styles.bodySoft,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// The goals in their order on one card, joined by the line that brings the
/// money from one to the next. It turns dotted where the money runs short.
class _Goals extends ConsumerWidget {
  const _Goals({
    required this.open,
    required this.finished,
    required this.plan,
    required this.hasAmount,
    required this.format,
  });

  final List<GoalView> open;
  final List<GoalView> finished;
  final GoalPlan plan;
  final bool hasAmount;
  final MoneyFormat format;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = Texts.of(context);
    final palette = Palette.of(context);
    final shares = {for (final s in plan.shares) s.id: s};
    final firstShort = !hasAmount
        ? -1
        : open.indexWhere((g) => shares[g.goal.id]?.isShort ?? false);
    // The line that leads to the goal at [index]. Paused goals are not part of
    // it, and from where the money runs short it stays dotted.
    GoalLink linkTo(int index) {
      if (!hasAmount || index <= 0 || index >= open.length) {
        return GoalLink.none;
      }
      final share = shares[open[index].goal.id];
      if (share == null || shares[open[index - 1].goal.id] == null) {
        return GoalLink.none;
      }
      return firstShort >= 0 && index > firstShort
          ? GoalLink.dotted
          : GoalLink.to(share);
    }

    void move(int from, int to) {
      final before = [for (final g in open) g.goal.id];
      final ids = [...before];
      ids.insert(to, ids.removeAt(from));
      final rest = [for (final g in finished) g.goal.id];
      final store = ref.read(goalStoreProvider);
      final messenger = ScaffoldMessenger.of(context);
      store.reorder([...ids, ...rest]);
      showUndo(
        messenger,
        texts,
        texts.goalsReordered,
        () => store.reorder([...before, ...rest]),
      );
    }

    return SliverPadding(
      padding: cardMargin,
      sliver: DecoratedSliver(
        decoration: palette.cardBox(),
        sliver: SliverPadding(
          padding: const EdgeInsets.symmetric(vertical: 5),
          sliver: SliverMainAxisGroup(
            slivers: [
              SliverReorderableList(
                itemCount: open.length,
                onReorderItem: move,
                proxyDecorator: (child, _, _) => DecoratedBox(
                  decoration: palette.cardBox(radius: Radii.tile),
                  child: child,
                ),
                itemBuilder: (context, index) {
                  final view = open[index];
                  return GoalRow(
                    key: ValueKey(view.goal.id),
                    view: view,
                    share: shares[view.goal.id],
                    hasAmount: hasAmount,
                    format: format,
                    above: linkTo(index),
                    below: linkTo(index + 1),
                    place: index,
                    onTap: () => context.push('/goals/item/${view.goal.id}'),
                    handle: open.length < 2
                        ? null
                        : MoveHandle(
                            isOne: true,
                            isSaid: true,
                            name: view.goal.name,
                            index: index,
                            count: open.length,
                            onMove: move,
                          ),
                  );
                },
              ),
              // When it is this month that has too little, the top of the page
              // says so instead.
              if (firstShort >= 0 && plan.possible == null)
                SliverToBoxAdapter(child: _RunsOut(open[firstShort].goal.name)),
            ],
          ),
        ),
      ),
    );
  }
}

/// Explains the dotted line.
class _RunsOut extends StatelessWidget {
  const _RunsOut(this.name);

  final String name;

  @override
  Widget build(BuildContext context) {
    final color = Palette.of(context).saving;
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(13, 5, 17, 8),
      child: Row(
        children: [
          SizedBox(
            width: GoalRing.size,
            child: Column(
              spacing: 2.5,
              children: [
                for (var i = 0; i < 3; i++)
                  ColoredBox(
                    color: color,
                    child: const SizedBox.square(dimension: 2.5),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              Texts.of(context).goalsRunOut(name),
              style: TextStyles.of(context).rowDetail,
            ),
          ),
        ],
      ),
    );
  }
}

class _NoGoals extends StatelessWidget {
  const _NoGoals();

  static const _pictures = [
    GoalArt.rain,
    GoalArt.trip,
    GoalArt.gift,
    GoalArt.phone,
  ];

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final styles = TextStyles.of(context);
    return SurfaceCard(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 20),
      child: Column(
        children: [
          ExcludeSemantics(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: 10,
              children: [
                for (final art in _pictures)
                  Flexible(
                    child: FittedBox(child: GoalPicture(art: art, size: 52)),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(
            texts.goalsEmpty,
            style: styles.section,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6),
          Text(
            texts.goalsEmptyBody,
            style: styles.bodySoft,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 18),
          MainButton(
            texts.goalAdd,
            onPressed: () => context.push('/goals/new'),
          ),
        ],
      ),
    );
  }
}

/// Goals that are done, folded away until someone wants to see them.
class _Finished extends StatefulWidget {
  const _Finished({required this.goals, required this.format});

  final List<GoalView> goals;
  final MoneyFormat format;

  @override
  State<_Finished> createState() => _FinishedState();
}

class _FinishedState extends State<_Finished> {
  var _isOpen = false;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 10),
    child: GroupedList(
      children: [
        MergeSemantics(
          child: Semantics(
            expanded: _isOpen,
            child: ListRow(
              leading: const IconTile(AppIcon.check, tint: MoneyTint.saving),
              title: Texts.of(context).goalsFinished(widget.goals.length),
              trailing: RotatedBox(
                quarterTurns: _isOpen ? 2 : 0,
                child: LineIcon(
                  AppIcon.down,
                  size: 20,
                  color: Palette.of(context).quiet,
                ),
              ),
              onTap: () => setState(() => _isOpen = !_isOpen),
            ),
          ),
        ),
        if (_isOpen)
          for (final view in widget.goals)
            GoalRow(
              view: view,
              share: null,
              format: widget.format,
              onTap: () => context.push('/goals/item/${view.goal.id}'),
            ),
      ],
    ),
  );
}

class _Limits extends StatelessWidget {
  const _Limits({
    required this.data,
    required this.summary,
    required this.format,
  });

  final MonthData data;
  final MonthSummary summary;
  final MoneyFormat format;

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final hasLimits =
        data.limits.containsKey('need') || data.limits.containsKey('want');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Section(
          header: SectionHeader(
            title: texts.budgetTitle(shortMonthName(context, data.period)),
            link: hasLimits ? texts.change : texts.budgetSet,
            linkLabel: hasLimits ? texts.budgetChange : null,
            opensPage: false,
            onLink: () => context.push('/budget'),
          ),
          child: SurfaceCard(
            padding: const EdgeInsets.fromLTRB(17, 7, 17, 9),
            child: Column(
              children: [
                for (final line in limitLines(texts, data, summary))
                  LimitBar(
                    name: line.name,
                    amount: line.amount,
                    limit: line.limit,
                    tint: line.tint,
                    canBeOver: line.canBeOver,
                    format: format,
                    onTap: () => context.push(
                      line.categoryId == null
                          ? '/budget'
                          : '/budget/category/${line.categoryId}',
                    ),
                  ),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 4, 14, 0),
          child: LinkButton(
            texts.budgetCategory,
            icon: AppIcon.plus,
            onPressed: () => context.push('/budget/new-category'),
          ),
        ),
      ],
    );
  }
}
