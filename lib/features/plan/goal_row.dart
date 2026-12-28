import 'package:material_ui/material_ui.dart';

import '../../data/stores/goal_store.dart';
import '../../domain/goal_plan.dart';
import '../../domain/models.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/dates.dart';
import '../../ui/balanced_text.dart';
import '../../ui/goal_art.dart';
import '../../ui/goal_picture.dart';
import '../../ui/large_text.dart';
import '../../ui/money_format.dart';
import '../../ui/money_text.dart';
import '../../ui/palette.dart';
import '../../ui/surfaces.dart';
import '../../ui/text_styles.dart';

/// What the plan means for a goal, in one sentence. The list has only room for a
/// short one.
String goalSentence(
  BuildContext context,
  GoalView view,
  GoalShare? share,
  MoneyFormat format, {
  bool isShort = false,
}) {
  final texts = Texts.of(context);
  if (view.goal.state == GoalState.done) return texts.goalFinished;
  if (view.goal.state == GoalState.paused) return texts.goalPaused;
  if (view.missing == 0) return texts.goalReached;
  if (share == null) return '';
  final reached = share.reachedIn;
  if (reached == null) {
    return share.needed == 0
        ? texts.goalNoPlan
        : share.share > 0
        ? texts.goalVeryLong
        : texts.goalNoMoney(format(share.needed));
  }
  final month = monthName(context, reached);
  final date = view.goal.date;
  if (date == null || reached.start <= date) return texts.goalReadyIn(month);
  return isShort
      ? texts.goalTooLateShort(month)
      : texts.goalTooLate(month, fullDate(context, date));
}

/// A goal in the list: its picture joined to those before and after it, how far
/// it is, and what it gets this month.
class GoalRow extends StatelessWidget {
  const GoalRow({
    required this.view,
    required this.share,
    required this.format,
    required this.onTap,
    this.hasAmount = true,
    this.above = GoalLink.none,
    this.below = GoalLink.none,
    this.place = 0,
    this.handle,
    super.key,
  });

  final GoalView view;
  final GoalShare? share;

  /// Whether a monthly amount was chosen. Otherwise the page asks for it, and the
  /// row only says what the goal needs.
  final bool hasAmount;
  final MoneyFormat format;
  final VoidCallback onTap;
  final GoalLink above;
  final GoalLink below;
  final int place;

  /// Moves it to another place.
  final Widget? handle;

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final styles = TextStyles.of(context);
    final goal = view.goal;
    // Then what it gets this month goes below the rest.
    final isLarge = hasLargeText(context);
    final isStacked = isLarge || MediaQuery.widthOf(context) < 350;
    final month = switch (share) {
      final share? when share.share > 0 => _ThisMonth(
        share: share,
        done: view.setAsideNow,
        format: format,
        isStacked: isStacked,
      ),
      _ => null,
    };
    final words = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          goal.name,
          style: styles.rowTitle,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        Balanced(
          child: MoneyText(
            texts.ofAmount(format(view.saved), format(goal.target)),
            style: styles.rowDetail,
          ),
        ),
        Balanced(
          child: MoneyText(switch (share) {
            GoalShare(reachedIn: null, needed: > 0 && final needed)
                when !hasAmount =>
              texts.goalNeedsMonthly(format(needed)),
            _ => goalSentence(context, view, share, format, isShort: true),
          }, style: styles.rowDetail),
        ),
        if (isStacked) ?month,
      ],
    );
    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: onTap,
        // The words say it, so that the handle beside them stays apart.
        excludeFromSemantics: true,
        borderRadius: BorderRadius.circular(Radii.tile),
        child: Padding(
          padding: const EdgeInsetsDirectional.only(start: 13),
          child: GoalStop(
            art: goalArt(goal.type, goal.name),
            saved: view.saved,
            target: goal.target,
            format: format,
            above: above,
            below: below,
            place: place,
            child: Row(
              children: [
                Expanded(
                  child: MergeSemantics(
                    child: Semantics(
                      button: true,
                      onTap: onTap,
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          vertical: isLarge ? 10 : 6,
                        ),
                        child: Row(
                          children: [
                            Expanded(child: words),
                            if (!isStacked && month != null) ...[
                              const SizedBox(width: 8),
                              month,
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                handle ?? const SizedBox(width: 17),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// What the goal gets, and below it whether that is enough or done already.
class _ThisMonth extends StatelessWidget {
  const _ThisMonth({
    required this.share,
    required this.done,
    required this.format,
    required this.isStacked,
  });

  final GoalShare share;
  final int done;
  final MoneyFormat format;
  final bool isStacked;

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final styles = TextStyles.of(context);
    final amount = format(share.share);
    final isDone = !share.isShort && done >= share.share;
    final money = Text(
      isDone ? format(done) : amount,
      style: styles.fieldMoney,
    );
    final note = Text(
      share.isShort
          ? texts.goalNeedsNow(format(share.needed))
          : isDone
          ? texts.goalThisMonthDone
          : texts.goalThisMonth,
      style: isDone
          ? styles.rowDetail.copyWith(
              color: Palette.of(context).savingInk,
              fontWeight: FontWeight.w600,
            )
          : styles.rowDetail,
    );
    String spoken(int amount) =>
        format.isHidden ? texts.amountHidden : format(amount);
    return Semantics(
      label: share.isShort
          ? texts.goalShareShort(spoken(share.share), spoken(share.needed))
          : isDone
          ? texts.goalsAllSet(spoken(done))
          : texts.goalShare(spoken(share.share)),
      excludeSemantics: true,
      child: isStacked
          ? Wrap(
              spacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [money, note],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [money, note],
            ),
    );
  }
}
