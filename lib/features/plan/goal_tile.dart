import 'package:material_ui/material_ui.dart';

import '../../data/stores/goal_store.dart';
import '../../domain/goal_plan.dart';
import '../../domain/models.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/dates.dart';
import '../../ui/goal_look.dart';
import '../../ui/icons.dart';
import '../../ui/limit_bar.dart';
import '../../ui/money_format.dart';
import '../../ui/money_text.dart';
import '../../ui/money_tint.dart';

/// What the plan means for a goal, in one sentence.
String goalSentence(
  BuildContext context,
  GoalView view,
  GoalShare? share,
  MoneyFormat format,
) {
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
  return date != null && reached.start > date
      ? texts.goalTooLate(month, fullDate(context, date))
      : texts.goalReadyIn(month);
}

class GoalTile extends StatelessWidget {
  const GoalTile({
    required this.view,
    required this.share,
    required this.format,
    required this.onTap,
    this.trailing,
    super.key,
  });

  final GoalView view;
  final GoalShare? share;
  final MoneyFormat format;
  final VoidCallback onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final styles = Theme.of(context).textTheme;
    final share = this.share;
    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.only(left: 16, right: 4),
      leading: LineIcon(goalIcon(view.goal.type)),
      title: Text(view.goal.name, style: styles.bodyLarge),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 4),
          PatternBar(
            tint: MoneyTint.saving,
            share: format.isHidden ? 0 : view.saved / view.goal.target,
          ),
          const SizedBox(height: 4),
          MoneyText(
            texts.ofAmount(format(view.saved), format(view.goal.target)),
            style: styles.labelMedium,
          ),
          if (share != null && share.share > 0)
            MoneyText(
              share.isShort
                  ? texts.goalShareShort(
                      format(share.share),
                      format(share.needed),
                    )
                  : texts.goalShare(format(share.share)),
              style: styles.labelMedium,
            ),
          MoneyText(
            goalSentence(context, view, share, format),
            style: styles.labelMedium,
          ),
        ],
      ),
      trailing: trailing,
    );
  }
}
