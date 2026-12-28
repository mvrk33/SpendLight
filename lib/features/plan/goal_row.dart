import 'package:material_ui/material_ui.dart';

import '../../data/stores/goal_store.dart';
import '../../domain/calendar.dart';
import '../../domain/goal_plan.dart';
import '../../domain/models.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/balanced_text.dart';
import '../../ui/buttons.dart';
import '../../ui/dates.dart';
import '../../ui/goal_art.dart';
import '../../ui/goal_picture.dart';
import '../../ui/icons.dart';
import '../../ui/large_text.dart';
import '../../ui/money_card.dart';
import '../../ui/money_format.dart';
import '../../ui/money_text.dart';
import '../../ui/palette.dart';
import '../../ui/text_styles.dart';

/// Whether a goal is only ready after the [date] it is needed on. That day can
/// also have gone by in the month that is going on.
bool isTooLate(Day date, {required Period reached, required Day today}) =>
    reached.start > date || date < today;

/// What the plan means for a goal, in one sentence. The list has only room for a
/// short one.
String goalSentence(
  BuildContext context,
  GoalView view,
  GoalShare? share,
  MoneyFormat format, {
  required Day today,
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
  if (date == null || !isTooLate(date, reached: reached, today: today)) {
    return texts.goalReadyIn(month);
  }
  return isShort
      ? texts.goalTooLateShort(month)
      : texts.goalTooLate(month, fullDate(context, date));
}

/// A goal as a card of its own: what it is, how far it is, and what it gets this
/// month.
class GoalRow extends StatelessWidget {
  const GoalRow({
    required this.view,
    required this.share,
    required this.format,
    required this.today,
    required this.onTap,
    required this.colour,
    this.hasAmount = true,
    this.onGiveMore,
    this.handle,
    super.key,
  });

  final GoalView view;
  final GoalShare? share;

  /// Whether a monthly amount was chosen. Otherwise the page asks for it, and the
  /// card only says what the goal needs.
  final bool hasAmount;
  final MoneyFormat format;
  final Day today;
  final VoidCallback onTap;
  final Color colour;

  /// Offered when it gets less than it needs.
  final VoidCallback? onGiveMore;

  /// Moves it to another place.
  final Widget? handle;

  @override
  Widget build(BuildContext context) => MoneyCard(
    colour: colour,
    padding: EdgeInsets.zero,
    child: Builder(builder: _content),
  );

  Widget _content(BuildContext context) {
    final texts = Texts.of(context);
    final styles = TextStyles.of(context);
    final goal = view.goal;
    final part = goalPart(view.saved, goal.target, format);
    final isLarge = hasLargeText(context);
    final month = switch (share) {
      final share? when share.share > 0 => _ThisMonth(
        share: share,
        done: view.setAsideNow,
        format: format,
        isStacked: true,
      ),
      _ => null,
    };
    final sentence = switch (share) {
      GoalShare(reachedIn: null, needed: > 0 && final needed) when !hasAmount =>
        texts.goalNeedsMonthly(format(needed)),
      _ => goalSentence(
        context,
        view,
        share,
        format,
        today: today,
        isShort: true,
      ),
    };
    return InkWell(
      onTap: onTap,
      // The words say it, so that the handle beside them stays apart.
      excludeFromSemantics: true,
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(18, 14, 8, 14),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  MergeSemantics(
                    child: Semantics(
                      button: true,
                      onTap: onTap,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            spacing: 10,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      goal.name,
                                      style: styles.section,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    if (sentence.isNotEmpty)
                                      Balanced(
                                        child: MoneyText(
                                          sentence,
                                          style: styles.rowDetail,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                              IconPicture(
                                goalArt(goal.type, goal.name).icon,
                                size: isLarge ? 40 : 52,
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          _GoalBar(part: part),
                          const SizedBox(height: 8),
                          Wrap(
                            alignment: WrapAlignment.spaceBetween,
                            spacing: 12,
                            runSpacing: 2,
                            children: [
                              MoneyText(
                                texts.ofAmount(
                                  format(view.saved),
                                  format(goal.target),
                                ),
                                style: styles.rowDetail.copyWith(
                                  color: styles.ink,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              ?month,
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (hasAmount &&
                      (share?.isShort ?? false) &&
                      onGiveMore != null)
                    Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: LinkButton(
                        texts.goalGiveMore,
                        label: '${goal.name}: ${texts.goalGiveMore}',
                        hasArrow: true,
                        onPressed: onGiveMore,
                      ),
                    ),
                ],
              ),
            ),
            handle ?? const SizedBox(width: 10),
          ],
        ),
      ),
    );
  }
}

/// How far a goal is. The amounts below it say the same.
class _GoalBar extends StatelessWidget {
  const _GoalBar({required this.part});

  final double part;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: TweenAnimationBuilder(
      tween: Tween<double>(end: part),
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 500),
      curve: Curves.easeOutCubic,
      builder: (context, part, _) => ClipRRect(
        borderRadius: BorderRadius.circular(5),
        child: LinearProgressIndicator(
          value: part,
          minHeight: 9,
          color: Palette.of(context).ink,
          backgroundColor: Palette.of(context).track,
        ),
      ),
    ),
  );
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
