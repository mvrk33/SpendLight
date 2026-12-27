import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/models.dart';
import '../../l10n/app_localizations.dart';
import '../../state/providers.dart';
import '../../ui/money_text.dart';
import '../../ui/large_text.dart';
import '../../ui/sheet.dart';

/// The whole sum in words, so the main number can be checked.
class BreakdownSheet extends ConsumerWidget {
  const BreakdownSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = Texts.of(context);
    final data = ref.watch(shownMonthProvider).value;
    if (data == null) return const SizedBox.shrink();
    final format = ref.watch(moneyFormatProvider);
    final s = data.summary(ref.watch(todayProvider));
    String minus(int amount) => format(-amount);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 8, 8, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SheetTitle(texts.breakdownTitle),
          _Line(
            data.salaryState == SalaryState.received
                ? texts.lineSalary
                : texts.lineSalaryExpected,
            format(s.salaryCounted),
            onChange: () => context.pushReplacement('/salary'),
          ),
          if (s.hasSalary)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton(
                onPressed: () => context.pushReplacement('/salary/status'),
                child: Text(texts.salaryStatusChange),
              ),
            ),
          if (s.extraIncome != 0) _Line(texts.lineExtra, format(s.extraIncome)),
          if (s.carryIn != 0)
            _Line(
              s.carryIn > 0 ? texts.lineCarryLeft : texts.lineCarryOver,
              format(s.carryIn),
            ),
          _Line(
            texts.lineFixedPaid,
            minus(s.fixedPaid),
            onChange: () => context.pushReplacement('/bills'),
          ),
          _Line(texts.lineFixedOpen, minus(s.fixedOpen)),
          if (s.goals != 0) _Line(texts.lineGoals, minus(s.goals)),
          if (s.paidFromGoals > 0)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                texts.paidFromGoals(format(s.paidFromGoals)),
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
          if (s.balanceAdjustment != 0)
            _Line(
              texts.lineAdjustment,
              format(s.balanceAdjustment),
              onChange: () => context.pushReplacement('/balance'),
            ),
          _Line(texts.lineSpent, minus(s.everyday)),
          if (s.untracked != 0)
            _Line(
              texts.lineUntracked,
              minus(s.untracked),
              onChange: () => context.pushReplacement('/balance'),
            ),
          const Divider(height: 16),
          _Line(
            s.isOver ? texts.overPlan : texts.leftToSpend,
            format(s.isOver ? -s.left : s.left),
            strong: true,
          ),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton(
              onPressed: () => context.pushReplacement('/income/new'),
              child: Text(texts.addIncome),
            ),
          ),
          if (s.daysLeft != null)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton(
                onPressed: () => context.pushReplacement('/balance'),
                child: Text(texts.checkBalance),
              ),
            ),
        ],
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line(this.label, this.amount, {this.onChange, this.strong = false});

  final String label;
  final String amount;
  final VoidCallback? onChange;
  final bool strong;

  @override
  Widget build(BuildContext context) {
    final styles = Theme.of(context).textTheme;
    final style = strong ? styles.titleMedium : styles.bodyLarge;
    final figure = MoneyText(
      amount,
      style: style!.copyWith(
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    );
    final isLarge = hasLargeText(context);
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 48),
      child: Row(
        children: [
          Expanded(
            child: isLarge
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(label, style: style),
                      figure,
                    ],
                  )
                : Text(label, style: style),
          ),
          if (onChange != null)
            IconButton(
              onPressed: onChange,
              icon: const Icon(Icons.edit_outlined, size: 20),
              tooltip: '${Texts.of(context).change}: $label',
            ),
          if (!isLarge)
            Padding(padding: const EdgeInsets.only(right: 8), child: figure),
        ],
      ),
    );
  }
}
