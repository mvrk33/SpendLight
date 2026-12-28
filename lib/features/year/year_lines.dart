/// What the page about a year and its PDF both say, so that they never differ.
library;

import 'package:material_ui/material_ui.dart';

import '../../domain/year_review.dart';
import '../../l10n/app_localizations.dart';
import '../../state/year.dart';
import '../../ui/beam.dart';
import '../../ui/category_look.dart';
import '../../ui/charts/year_categories.dart';
import '../../ui/dates.dart';
import '../../ui/goal_art.dart';
import '../../ui/goal_picture.dart';
import '../../ui/icons.dart';
import '../../ui/large_text.dart';
import '../../ui/money_format.dart';
import '../../ui/money_text.dart';
import '../../ui/money_tint.dart';
import '../../ui/palette.dart';
import '../../ui/text_styles.dart';

/// One line of a list.
typedef YearLine = ({
  Widget picture,
  String title,
  String? details,
  String amount,

  /// The page it opens.
  String? path,
});

/// The name of a category, its icon, and what its money is for.
YearCategory Function(String? id) categoryLooks(
  Texts texts,
  ShownYear shown,
) => (id) {
  final category = shown.data.categories[id];
  return (
    name: id == null
        ? texts.noCategory
        : categoryName(texts, name: category?.name, builtIn: category?.builtIn),
    icon: categoryIcon(icon: category?.icon, builtIn: category?.builtIn),
    tint: categoryTint(bucket: category?.bucket, builtIn: category?.builtIn),
  );
};

/// What has to be known about the sum above it.
List<String> sumNotes(
  BuildContext context,
  YearReview review,
  MoneyFormat format,
) {
  final texts = Texts.of(context);
  final totals = review.totals;
  final partial = review.partial;
  final leftOut = review.leftOut;
  return [
    if (leftOut.isNotEmpty)
      texts.yearLeftOut(leftOut.length, monthList(context, leftOut)),
    if (partial.isNotEmpty)
      texts.yearPartial(partial.length, monthList(context, partial)),
    if (totals.untracked > 0) texts.yearUntracked(format(totals.untracked)),
    if (totals.paidFromGoals > 0)
      texts.insightsGoals(format(totals.paidFromGoals)),
    if (totals.broughtIn > 0)
      texts.yearBroughtIn(format(totals.broughtIn))
    else if (totals.broughtIn < 0)
      texts.yearOverspentBefore(format(-totals.broughtIn)),
    if (review.hasInnerCarry) texts.yearCarry,
  ];
}

/// Null when no month stands out.
String? mostExpensive(
  BuildContext context,
  YearReview review,
  MoneyFormat format,
) => switch (review.mostExpensive) {
  final month? => Texts.of(context).yearMostExpensive(
    monthName(context, month.period),
    format(month.summary.billsAndSpending),
  ),
  null => null,
};

List<YearLine> expenseLines(
  BuildContext context,
  ShownYear shown,
  MoneyFormat format,
) {
  final texts = Texts.of(context);
  final lookOf = categoryLooks(texts, shown);
  return [
    for (final expense in shown.data.expenses)
      () {
        final look = lookOf(expense.categoryId);
        return (
          picture: IconTile(look.icon, tint: look.tint),
          title: expense.note.isEmpty ? look.name : expense.note,
          details: [
            shortDate(context, expense.day),
            if (expense.note.isNotEmpty) look.name,
            if (expense.fromGoal > 0) texts.fromGoal(format(expense.fromGoal)),
          ].join(', '),
          amount: format(expense.amount),
          path: '/entry/${expense.id}',
        );
      }(),
  ];
}

/// Empty when there is nothing fair to compare with.
List<YearLine> comparisonLines(
  BuildContext context,
  ShownYear shown,
  MoneyFormat format,
) {
  final comparison = shown.review.comparison;
  if (comparison == null) return const [];
  final texts = Texts.of(context);
  final lookOf = categoryLooks(texts, shown);
  final (:now, :before) = (now: comparison.now, before: comparison.before);
  YearLine line(YearCategory look, int now, int before) => (
    picture: IconTile(look.icon, tint: look.tint),
    title: look.name,
    details: texts.yearWas(format(now), format(before)),
    amount: now == before
        ? texts.yearSame
        : '${now > before ? '+' : ''}${format(now - before)}',
    path: null,
  );
  return [
    line(
      (name: texts.yearCost, icon: AppIcon.receipt, tint: MoneyTint.neutral),
      now.billsAndSpending,
      before.billsAndSpending,
    ),
    if (now.setAside != 0 || before.setAside != 0)
      line(
        (name: texts.lineGoals, icon: AppIcon.flag, tint: MoneyTint.saving),
        now.setAside,
        before.setAside,
      ),
    for (final change in comparison.changes)
      line(lookOf(change.id), change.now, change.before),
    // Or a year that was logged better would seem to have cost more everywhere.
    if (now.untracked != before.untracked)
      line(
        (
          name: texts.lineUntracked,
          icon: AppIcon.search,
          tint: MoneyTint.neutral,
        ),
        now.untracked,
        before.untracked,
      ),
  ];
}

List<YearLine> dearerLines(
  BuildContext context,
  ShownYear shown,
  MoneyFormat format,
) => [
  for (final bill in shown.dearer)
    (
      picture: IconTile(billIcon(bill.name), tint: MoneyTint.need),
      title: bill.name,
      details: Texts.of(context).yearDearerLine(
        format(bill.now),
        shortMonthName(context, bill.since),
        format(bill.before),
      ),
      amount: '+${format(bill.more)}',
      path: null,
    ),
];

List<YearLine> goalLines(
  BuildContext context,
  ShownYear shown,
  MoneyFormat format,
) => [
  for (final goal in shown.goals)
    (
      picture: GoalPicture(art: goalArt(goal.type, goal.name), size: 38),
      title: goal.name,
      details: monthName(context, goal.period),
      amount: format(goal.target),
      path: null,
    ),
];

/// What came in, what it went to, and what that leaves.
class YearSum extends StatelessWidget {
  const YearSum({required this.review, required this.format, super.key});

  final YearReview review;
  final MoneyFormat format;

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final totals = review.totals;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        _SumLine(texts.yearMoneyIn, format(totals.moneyIn)),
        _SumLine(texts.tabBills, format(-totals.bills), part: BeamPart.fixed),
        _SumLine(
          texts.spending,
          format(-totals.spending),
          part: BeamPart.spent,
        ),
        if (totals.setAside != 0)
          _SumLine(
            totals.setAside > 0 ? texts.lineGoals : texts.yearTakenOut,
            format(-totals.setAside),
            part: BeamPart.goals,
          ),
        if (totals.lent != 0)
          _SumLine(texts.lineLent, format(-totals.lent), part: BeamPart.lent),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: ColoredBox(
            color: Palette.of(context).line,
            child: const SizedBox(height: 1),
          ),
        ),
        _SumLine(
          totals.left < 0
              ? texts.yearShort
              : review.isGoingOn
              ? texts.yearLeftSoFar
              : texts.yearLeft,
          format(totals.left.abs()),
          isResult: true,
        ),
      ],
    );
  }
}

class _SumLine extends StatelessWidget {
  const _SumLine(this.name, this.amount, {this.part, this.isResult = false});

  final String name;
  final String amount;

  /// The square it has on the Month screen.
  final BeamPart? part;
  final bool isResult;

  @override
  Widget build(BuildContext context) {
    final styles = TextStyles.of(context);
    final words = Text(name, style: isResult ? styles.rowTitle : styles.body);
    final figure = MoneyText(amount, style: styles.rowMoney);
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            // All names begin below each other.
            SizedBox(
              width: 22,
              child: part == null
                  ? null
                  : Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: PartKey(part!),
                    ),
            ),
            Expanded(
              child: hasLargeText(context)
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [words, figure],
                    )
                  : Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      spacing: 12,
                      children: [words, figure],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
