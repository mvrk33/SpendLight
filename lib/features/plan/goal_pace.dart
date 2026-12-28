import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/stores/goal_store.dart';
import '../../domain/calendar.dart';
import '../../domain/goal_plan.dart';
import '../../domain/goal_steps.dart';
import '../../domain/models.dart';
import '../../l10n/app_localizations.dart';
import '../../state/goals.dart';
import '../../state/providers.dart';
import '../../ui/amount_stepper.dart';
import '../../ui/buttons.dart';
import '../../ui/cards.dart';
import '../../ui/dates.dart';
import '../../ui/goal_chart.dart';
import '../../ui/icons.dart';
import '../../ui/large_text.dart';
import '../../ui/money_format.dart';
import '../../ui/money_text.dart';
import '../../ui/money_tint.dart';
import '../../ui/palette.dart';
import '../../ui/text_styles.dart';
import 'goal_row.dart';
import '../../ui/balanced_text.dart';

/// An amount a month that minus and plus have led to, and what to keep of it.
/// Null when the date alone asks for that much.
typedef TriedPace = ({int amount, int? monthly});

/// What a goal gets each month and where that leads. Minus and plus show at once
/// what another amount would do. Nothing changes before it is saved, with the
/// buttons at the bottom of the page.
class GoalPace extends ConsumerWidget {
  const GoalPace({
    required this.view,
    required this.share,
    required this.period,
    required this.tried,
    required this.onTry,
    super.key,
  });

  final GoalView view;

  /// As planned now. Null when it is not in the plan.
  final GoalShare? share;
  final Period period;

  /// The amount that is being tried out.
  final int? tried;
  final ValueChanged<TriedPace?> onTry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = Texts.of(context);
    final goal = view.goal;
    if (goal.state != GoalState.active || view.missing == 0) {
      return _Standing(
        icon: goal.state == GoalState.paused ? AppIcon.pause : AppIcon.check,
        tint: goal.state == GoalState.paused
            ? MoneyTint.neutral
            : MoneyTint.saving,
        title: goalSentence(
          context,
          view,
          null,
          ref.watch(moneyFormatProvider),
          today: ref.watch(todayProvider),
        ),
        details: switch (goal.state) {
          GoalState.paused => texts.goalPausedBody,
          GoalState.active when view.balance > 0 => texts.goalReachedHow,
          GoalState.active || GoalState.done => null,
        },
        action: goal.state != GoalState.paused
            ? null
            : PillButton(
                texts.goalResume,
                onPressed: () => ref
                    .read(goalStoreProvider)
                    .setState(goal.id, GoalState.active),
              ),
      );
    }

    final format = ref.watch(moneyFormatProvider);
    final goals = ref.watch(goalsProvider(period)).value;
    final data = ref.watch(monthDataProvider(period)).value;
    final calendar = ref.watch(calendarProvider).value;
    final planned = share;
    if (planned == null || goals == null || data == null || calendar == null) {
      return const SizedBox(height: 0);
    }
    GoalShare shareWith(int? monthly) => shareIfPlanned(
      PlannedGoal(
        id: goal.id,
        missing: view.planned.missing,
        date: goal.date,
        monthly: monthly,
        setAsideNow: view.planned.setAsideNow,
      ),
      goals,
      data,
      calendar,
      data.summary(ref.watch(todayProvider)),
      exponent: format.exponent,
    );

    // With a date, less than this would be too late.
    final least = goal.date == null ? 0 : shareWith(null).needed;
    final tried = this.tried;
    final shown = tried == null ? planned : shareWith(tried);
    final amount = shown.needed;
    int? next({required bool up}) => nextPace(
      amount,
      up: up,
      missing: view.planned.missing,
      unit: format.wholeUnit,
    );
    final more = next(up: true);
    var less = next(up: false);
    if ((less ?? 0) < least) less = amount > least ? least : null;
    void tryOut(int amount) => onTry(
      amount == planned.needed
          ? null
          : (
              amount: amount,
              monthly: goal.date != null && amount <= least ? null : amount,
            ),
    );

    final outlook = _Outlook(
      view: view,
      share: shown,
      format: format,
      today: ref.watch(todayProvider),
    );
    // There is little room between minus and plus on a small phone.
    final isNarrow =
        MediaQuery.widthOf(context) < 350 && !hasLargeText(context);

    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AmountStepper(
            amount: format(amount),
            unit: texts.goalAMonth,
            note: isNarrow ? null : outlook,
            lessLabel: texts.goalLess,
            moreLabel: texts.goalMore,
            onLess: less == null ? null : () => tryOut(less!),
            onMore: more == null ? null : () => tryOut(more),
          ),
          if (isNarrow) ...[
            const SizedBox(height: 6),
            Semantics(liveRegion: true, child: outlook),
          ],
          // Nothing reaches it, however long it waits.
          if (tried == null &&
              shown.share == 0 &&
              shown.needed > 0 &&
              shown.reachedIn == null) ...[
            const SizedBox(height: 8),
            Center(
              child: PillButton(
                texts.goalsAmountChoose,
                onPressed: () => context.push('/goals/amount'),
              ),
            ),
          ],
          if (shown.missing.isNotEmpty) ...[
            const SizedBox(height: 14),
            GoalChart(
              saved: view.saved,
              format: format,
              steps: goalSteps(
                saved: view.saved,
                target: goal.target,
                missing: shown.missing,
                first: period,
                calendar: calendar,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// When the goal is ready, and what stands in the way of that.
class _Outlook extends StatelessWidget {
  const _Outlook({
    required this.view,
    required this.share,
    required this.format,
    required this.today,
  });

  final GoalView view;
  final GoalShare share;
  final MoneyFormat format;
  final Day today;

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final styles = TextStyles.of(context);
    final sentence = goalSentence(context, view, share, format, today: today);
    final date = view.goal.date;
    final reached = share.reachedIn;
    final isLate =
        date != null &&
        reached != null &&
        isTooLate(date, reached: reached, today: today);
    final month = reached == null || isLate
        ? null
        : monthName(context, reached);
    final at = month == null ? -1 : sentence.indexOf(month);
    final small = styles.rowDetail;
    return Column(
      children: [
        AnimatedSwitcher(
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 200),
          child: at < 0
              ? MoneyText(
                  sentence,
                  key: ValueKey(sentence),
                  style: styles.bodySoft,
                  textAlign: TextAlign.center,
                )
              : Text.rich(
                  style: styles.label,
                  key: ValueKey(sentence),
                  textAlign: TextAlign.center,
                  TextSpan(
                    text: sentence.substring(0, at),
                    children: [
                      TextSpan(
                        text: month,
                        style: TextStyle(
                          color: Palette.of(context).savingInk,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      TextSpan(text: sentence.substring(at + month!.length)),
                    ],
                  ),
                ),
        ),
        if (share.isShort && share.share > 0)
          MoneyText(
            texts.goalGets(format(share.share)),
            strong: [format(share.share)],
            style: small,
            textAlign: TextAlign.center,
          ),
        if (date != null && !isLate)
          Text(
            texts.goalNeededBy(fullDate(context, date)),
            style: small,
            textAlign: TextAlign.center,
          ),
      ],
    );
  }
}

/// In place of the amounts: a goal that is paused, complete or finished.
class _Standing extends StatelessWidget {
  const _Standing({
    required this.icon,
    required this.tint,
    required this.title,
    this.details,
    this.action,
  });

  final AppIcon icon;
  final MoneyTint tint;
  final String title;
  final String? details;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final styles = TextStyles.of(context);
    return SurfaceCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IconTile(icon, tint: tint),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ConstrainedBox(
                  // In the middle of the tile while it is one line.
                  constraints: BoxConstraints(
                    minHeight: details == null && action == null ? 38 : 0,
                  ),
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    heightFactor: 1,
                    child: Text(title, style: styles.rowTitle),
                  ),
                ),
                if (details case final details?)
                  Balanced(child: Text(details, style: styles.rowDetail)),
                if (action case final action?) ...[
                  const SizedBox(height: 6),
                  action,
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
