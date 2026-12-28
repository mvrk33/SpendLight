import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/models.dart';
import '../../l10n/app_localizations.dart';
import '../../state/providers.dart';
import '../../ui/beam.dart';
import '../../ui/big_amount.dart';
import '../../ui/icons.dart';
import '../../ui/large_text.dart';
import '../../ui/money_text.dart';
import '../../ui/palette.dart';
import '../../ui/sheet.dart';
import '../../ui/surfaces.dart';
import '../../ui/text_styles.dart';
import 'salary_question.dart';
import 'sheet_parts.dart';

/// The whole sum in words, so the main number can be checked: what came in,
/// what it goes to, and what that leaves.
class BreakdownSheet extends ConsumerWidget {
  const BreakdownSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = Texts.of(context);
    final styles = TextStyles.of(context);
    final data = ref.watch(shownMonthProvider).value;
    if (data == null) return const SizedBox(height: 200);
    final format = ref.watch(moneyFormatProvider);
    final s = data.summary(ref.watch(todayProvider));
    String minus(int amount) => format(-amount);
    // On top of this sheet, which is there again afterwards with the new sum. A
    // second tap must not open it twice.
    void open(String path) {
      if (ModalRoute.of(context)?.isCurrent ?? false) context.push(path);
    }

    return SheetBody(
      title: texts.breakdownTitle,
      spacing: 0,
      children: [
        _Line(
          data.salaryState == SalaryState.received
              ? texts.lineSalary
              : texts.lineSalaryExpected,
          format(s.salaryCounted),
          onChange: () => open('/salary'),
        ),
        if (s.extraIncome != 0) _Line(texts.lineExtra, format(s.extraIncome)),
        if (s.carryIn != 0)
          _Line(
            s.carryIn > 0 ? texts.lineCarryLeft : texts.lineCarryOver,
            format(s.carryIn),
          ),
        if (s.balanceAdjustment != 0)
          _Line(
            texts.lineAdjustment,
            format(s.balanceAdjustment),
            onChange: () => open('/balance'),
          ),
        const _Hairline(),
        _Line(
          texts.lineFixedPaid,
          minus(s.fixedPaid),
          part: BeamPart.fixed,
          onChange: () => open('/bills'),
        ),
        _Line(texts.lineFixedOpen, minus(s.fixedOpen), part: BeamPart.fixed),
        if (s.goals != 0)
          _Line(texts.lineGoals, minus(s.goals), part: BeamPart.goals),
        if (s.paidFromGoals > 0)
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 22, bottom: 8),
            child: MoneyText(
              texts.paidFromGoals(format(s.paidFromGoals)),
              style: styles.rowDetail,
            ),
          ),
        if (s.lent != 0)
          _Line(
            texts.lineLent,
            minus(s.lent),
            part: BeamPart.lent,
            onChange: () => open('/people'),
          ),
        _Line(texts.lineSpent, minus(s.everyday), part: BeamPart.spent),
        if (s.untracked != 0)
          _Line(
            texts.lineUntracked,
            minus(s.untracked),
            part: BeamPart.spent,
            onChange: () => open('/balance'),
          ),
        const SizedBox(height: 10),
        _Total(
          label: s.isOver ? texts.overPlan : texts.leftToSpend,
          hasLeft: s.left > 0,
          amount: BigAmount(
            s.left.abs(),
            format: format,
            style: styles.rateMoney,
          ),
        ),
        const SizedBox(height: 12),
        SheetGroup(
          children: [
            if (s.hasSalary) SalaryQuestion(data: data),
            AnswerRow(
              icon: AppIcon.incoming,
              text: texts.addIncome,
              onTap: () => open('/income/new'),
            ),
            AnswerRow(
              icon: AppIcon.people,
              text: texts.lineLent,
              onTap: () => open('/people'),
            ),
            if (s.daysLeft != null)
              AnswerRow(
                icon: AppIcon.repeat,
                text: texts.checkBalance,
                onTap: () => open('/balance'),
              ),
          ],
        ),
      ],
    );
  }
}

class _Hairline extends StatelessWidget {
  const _Hairline();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: ColoredBox(
      color: Palette.of(context).line,
      child: const SizedBox(height: 1),
    ),
  );
}

class _Line extends StatelessWidget {
  const _Line(this.label, this.amount, {this.part, this.onChange});

  final String label;
  final String amount;

  /// The square it has in the ledger.
  final BeamPart? part;
  final VoidCallback? onChange;

  @override
  Widget build(BuildContext context) {
    final styles = TextStyles.of(context);
    final isLarge = hasLargeText(context);
    final name = Text(label, style: styles.body);
    final figure = MoneyText(amount, style: styles.rowMoney);
    return ConstrainedBox(
      // All as high as those with a button.
      constraints: const BoxConstraints(minHeight: 48),
      child: Row(
        children: [
          if (part case final part?) ...[
            PartKey(part),
            const SizedBox(width: 10),
          ],
          Expanded(
            child: Row(
              children: [
                Flexible(
                  child: isLarge
                      ? Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [name, figure],
                          ),
                        )
                      : name,
                ),
                // Right behind the words, so that the amounts stay in line.
                if (onChange != null)
                  IconButton(
                    onPressed: onChange,
                    icon: LineIcon(
                      AppIcon.pencil,
                      size: 18,
                      color: styles.link,
                    ),
                    tooltip: '${Texts.of(context).change}: $label',
                  ),
              ],
            ),
          ),
          if (!isLarge) ...[
            const SizedBox(width: 8),
            ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: MediaQuery.widthOf(context) * 0.4,
              ),
              child: FittedBox(fit: BoxFit.scaleDown, child: figure),
            ),
          ],
        ],
      ),
    );
  }
}

/// The result, as the lamp says it.
class _Total extends StatelessWidget {
  const _Total({
    required this.label,
    required this.hasLeft,
    required this.amount,
  });

  final String label;

  /// Then it has the gold of the lamp.
  final bool hasLeft;
  final Widget amount;

  @override
  Widget build(BuildContext context) {
    final name = Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 10,
      children: [
        if (hasLeft) const PartKey(BeamPart.left),
        Flexible(child: Text(label, style: TextStyles.of(context).section)),
      ],
    );
    return MergeSemantics(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Palette.of(context).tonal,
          borderRadius: BorderRadius.circular(Radii.key),
        ),
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(14, 13, 16, 13),
          child: hasLargeText(context)
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [name, amount],
                )
              : Row(
                  spacing: 12,
                  children: [
                    Expanded(child: name),
                    ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: MediaQuery.widthOf(context) * 0.5,
                      ),
                      child: amount,
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
