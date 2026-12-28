import 'package:material_ui/material_ui.dart';

import '../../domain/month_rules.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/beam.dart';
import '../../ui/icons.dart';
import '../../ui/large_text.dart';
import '../../ui/money_format.dart';
import '../../ui/money_text.dart';
import '../../ui/surfaces.dart';
import '../../ui/text_styles.dart';

/// How the number in the lamp comes about: salary, less bills, and
/// whatever else counts. For the inside of a hero.
class PlanSum extends StatelessWidget {
  const PlanSum({
    required this.summary,
    required this.format,
    required this.previousMonth,
    required this.onSalary,
    super.key,
  });

  final MonthSummary summary;
  final MoneyFormat format;

  /// Its name, for what is brought over from it.
  final String previousMonth;
  final VoidCallback onSalary;

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final isLarge = hasLargeText(context);
    // All of it can be pressed. The salary alone would be too low for a finger.
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: MergeSemantics(
        child: Semantics(
          button: true,
          hint: '${texts.change}: ${texts.lineSalary}',
          child: InkWell(
            onTap: onSalary,
            borderRadius: BorderRadius.circular(Radii.button),
            child: Container(
              constraints: const BoxConstraints(minHeight: 48),
              alignment: isLarge
                  ? AlignmentDirectional.centerStart
                  : Alignment.center,
              padding: const EdgeInsets.symmetric(horizontal: 7.5, vertical: 8),
              child: Wrap(
                alignment: isLarge ? WrapAlignment.start : WrapAlignment.center,
                children: [
                  _Term(
                    name: texts.lineSalary,
                    amount: format(summary.salaryCounted),
                    canChange: true,
                  ),
                  for (final (name, amount, part) in [
                    (texts.copyFromMonth(previousMonth), summary.carryIn, null),
                    (texts.lineExtra, summary.extraIncome, null),
                    (texts.lineAdjustment, summary.balanceAdjustment, null),
                    (texts.partFixed, -summary.fixed, BeamPart.fixed),
                    (texts.goalsTitle, -summary.goals, BeamPart.goals),
                    (texts.lineLent, -summary.lent, BeamPart.lent),
                    (texts.partSpent, -summary.spent, BeamPart.spent),
                  ])
                    // Only bills are always there, even when there are none.
                    if (amount != 0 || part == BeamPart.fixed)
                      _Term(
                        sign: amount > 0 ? '+' : '\u2212',
                        name: name,
                        amount: format(amount.abs()),
                        part: part,
                      ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Term extends StatelessWidget {
  const _Term({
    required this.name,
    required this.amount,
    this.sign,
    this.part,
    this.canChange = false,
  });

  final String? sign;
  final String name;
  final String amount;
  final BeamPart? part;
  final bool canChange;

  @override
  Widget build(BuildContext context) {
    final styles = TextStyles.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4.5, vertical: 4),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 8,
        children: [
          if (sign case final sign?) Text(sign, style: styles.rowTitle),
          if (part case final part?) PartKey(part),
          Flexible(
            child: MoneyText(
              Texts.of(context).nameWithAmount(name, amount),
              strong: [amount],
              style: styles.bodySoft,
            ),
          ),
          if (canChange) LineIcon(AppIcon.pencil, size: 16, color: styles.link),
        ],
      ),
    );
  }
}
