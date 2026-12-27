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
import '../../ui/sheet.dart';
import '../../ui/text_styles.dart';
import 'goal_row.dart';

/// What a goal gets each month and where that leads. Minus and plus show at once
/// what another amount would do. Nothing changes before Save.
class GoalPace extends ConsumerStatefulWidget {
  const GoalPace({
    required this.view,
    required this.share,
    required this.period,
    super.key,
  });

  final GoalView view;

  /// As planned now. Null when it is not in the plan.
  final GoalShare? share;
  final Period period;

  @override
  ConsumerState<GoalPace> createState() => _GoalPaceState();
}

class _GoalPaceState extends ConsumerState<GoalPace> {
  /// The amount that is being tried out.
  int? _tried;

  @override
  void didUpdateWidget(GoalPace old) {
    super.didUpdateWidget(old);
    // Saved, or changed somewhere else.
    if (old.view.goal != widget.view.goal) _tried = null;
  }

  Future<void> _save(int? monthly, String amount) async {
    final texts = Texts.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final store = ref.read(goalStoreProvider);
    final goal = widget.view.goal;
    Future<void> write(int? monthly) => store.update(
      goal.id,
      name: goal.name,
      type: goal.type,
      target: goal.target,
      opening: goal.opening,
      date: goal.date,
      monthly: monthly,
      repeatMonths: goal.repeatMonths,
    );
    try {
      await write(monthly);
    } on Object {
      messenger.showSnackBar(SnackBar(content: Text(texts.saveFailed)));
      return;
    }
    showUndo(
      messenger,
      texts,
      texts.goalPaceSaved(amount),
      () => write(goal.monthly),
    );
  }

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final view = widget.view;
    final goal = view.goal;
    if (goal.state != GoalState.active || view.missing == 0) {
      return _Standing(
        icon: goal.state == GoalState.paused ? AppIcon.history : AppIcon.check,
        tint: goal.state == GoalState.paused
            ? MoneyTint.neutral
            : MoneyTint.saving,
        title: goalSentence(
          context,
          view,
          null,
          ref.watch(moneyFormatProvider),
        ),
        details: goal.state == GoalState.paused ? texts.goalPausedBody : null,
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
    final goals = ref.watch(goalsProvider(widget.period)).value;
    final data = ref.watch(monthDataProvider(widget.period)).value;
    final calendar = ref.watch(calendarProvider).value;
    final planned = widget.share;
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
    final tried = _tried;
    final share = tried == null ? planned : shareWith(tried);
    final amount = share.needed;
    int? next({required bool up}) => nextPace(
      amount,
      up: up,
      missing: view.planned.missing,
      unit: format.wholeUnit,
    );
    final more = next(up: true);
    var less = next(up: false);
    if ((less ?? 0) < least) less = amount > least ? least : null;
    void tryOut(int amount) =>
        setState(() => _tried = amount == planned.needed ? null : amount);

    final outlook = _Outlook(view: view, share: share, format: format);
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
          AnimatedSize(
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : const Duration(milliseconds: 200),
            curve: Curves.easeOutCubic,
            alignment: Alignment.topCenter,
            child: tried != null
                ? Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 8,
                      children: [
                        LinkButton(
                          texts.cancel,
                          onPressed: () => setState(() => _tried = null),
                        ),
                        PillButton(
                          texts.save,
                          onPressed: () => _save(
                            // Then the date alone says how much it is.
                            goal.date != null && tried <= least ? null : tried,
                            format(tried),
                          ),
                        ),
                      ],
                    ),
                  )
                : share.share == 0 && share.needed > 0
                ? Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Center(
                      child: PillButton(
                        texts.goalsAmountChoose,
                        onPressed: () => context.push('/goals/amount'),
                      ),
                    ),
                  )
                : const SizedBox(width: double.infinity),
          ),
          if (share.missing.isNotEmpty) ...[
            const SizedBox(height: 14),
            GoalChart(
              saved: view.saved,
              format: format,
              steps: goalSteps(
                saved: view.saved,
                target: goal.target,
                missing: share.missing,
                first: widget.period,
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
  });

  final GoalView view;
  final GoalShare share;
  final MoneyFormat format;

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final styles = TextStyles.of(context);
    final sentence = goalSentence(context, view, share, format);
    final date = view.goal.date;
    final reached = share.reachedIn;
    final isLate = date != null && reached != null && reached.start > date;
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
                  Text(details, style: styles.rowDetail),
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
