import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/stores/loan_store.dart';
import '../../domain/loan_plan.dart';
import '../../l10n/app_localizations.dart';
import '../../state/providers.dart';
import '../../ui/cards.dart';
import '../../ui/dates.dart';
import '../../ui/icons.dart';
import '../../ui/list_row.dart';
import '../../ui/money_format.dart';
import '../../ui/money_tint.dart';
import '../../ui/section_header.dart';

/// Every payment since the balance was known, newest first, and how much of it
/// came off the loan.
class LoanHistory extends ConsumerWidget {
  const LoanHistory({required this.view, super.key});

  final LoanView view;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = Texts.of(context);
    final format = ref.watch(moneyFormatProvider);
    final steps = view.steps;
    if (steps.isEmpty) return const SliverToBoxAdapter();
    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.only(top: 12),
            child: SectionHeader(
              title: texts.loanPaidSince(fullDate(context, view.loan.asOf)),
            ),
          ),
        ),
        SliverGroupedList(
          count: steps.length,
          itemBuilder: (context, index) {
            final step = steps[steps.length - 1 - index];
            final LoanPayment(:id, :isExtra, :amount) = step.payment;
            return ListRow(
              key: ValueKey(id),
              leading: IconTile(
                isExtra ? AppIcon.plus : AppIcon.receipt,
                tint: MoneyTint.need,
              ),
              title: isExtra ? texts.loanExtra : texts.loanEmi,
              details: _details(context, step, format),
              amount: format(amount),
              onTap: () =>
                  context.push(isExtra ? '/entry/$id' : '/bills/item/$id'),
            );
          },
        ),
      ],
    );
  }

  static String _details(
    BuildContext context,
    LoanStep step,
    MoneyFormat format,
  ) {
    final texts = Texts.of(context);
    // With the year, because a loan runs for many.
    final date = fullDate(context, step.payment.day);
    if (step.payment.isExtra) return texts.loanStepExtra(date);
    return step.paidOff < 0
        ? texts.loanStepGrew(date, format(step.interest))
        : texts.loanStepEmi(date, format(step.paidOff), format(step.interest));
  }
}
