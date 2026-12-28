import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/stores/loan_store.dart';
import '../../domain/calendar.dart';
import '../../domain/loan_plan.dart';
import '../../l10n/app_localizations.dart';
import '../../state/loans.dart';
import '../../state/providers.dart';
import '../../ui/cards.dart';
import '../../ui/category_look.dart';
import '../../ui/dates.dart';
import '../../ui/icons.dart';
import '../../ui/list_row.dart';
import '../../ui/money_tint.dart';
import '../../ui/section_header.dart';

/// Every loan with what is still owed, whichever month is on the page.
class LoansSection extends ConsumerWidget {
  const LoansSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = Texts.of(context);
    final format = ref.watch(moneyFormatProvider);
    final today = ref.watch(todayProvider);
    final loans = ref.watch(loansProvider).value;
    if (loans == null) return const SliverToBoxAdapter();
    void add() => context.push('/loans/new');
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.only(top: 16),
        child: Section(
          header: SectionHeader(
            title: texts.loansTitle,
            link: loans.isEmpty ? null : texts.loanAdd,
            linkIcon: AppIcon.plus,
            onLink: add,
          ),
          child: GroupedList(
            children: [
              if (loans.isEmpty)
                ListRow(
                  leading: const IconTile(AppIcon.bank, tint: MoneyTint.need),
                  title: texts.loanAdd,
                  details: texts.loansHint,
                  trailing: const RowArrow(),
                  onTap: add,
                ),
              for (final view in loans)
                ListRow(
                  key: ValueKey(view.loan.id),
                  leading: IconTile(
                    billIcon(view.loan.name, builtIn: 'loans'),
                    tint: view.isClosed ? MoneyTint.neutral : MoneyTint.need,
                  ),
                  title: view.loan.name,
                  details: _details(context, view, today),
                  amount: view.isClosed ? null : format.roughly(view.balance),
                  isQuiet: view.isClosed,
                  onTap: () => context.push('/loans/item/${view.loan.id}'),
                ),
            ],
          ),
        ),
      ),
    );
  }

  static String _details(BuildContext context, LoanView view, Day today) {
    final texts = Texts.of(context);
    if (view.loan.closedAt case final at?) {
      final day = Day.of(DateTime.fromMillisecondsSinceEpoch(at));
      return texts.loanPaidOffOn(monthOfYear(context, day.year, day.month));
    }
    if (view.isLittleLeft) return texts.loanFinishTitle(view.loan.name);
    final plan = view.schedule(today);
    return switch ((plan.end, plan.last)) {
      (LoanEnd.never, _) => texts.loanNeverEnds,
      (LoanEnd.tooFar, _) => texts.loanTooFar,
      (_, null) => texts.loanNothingLeft,
      (_, final last?) => texts.loanEndsAbout(
        monthOfYear(context, last.year, last.month),
      ),
    };
  }
}

/// On the page of a bill: the loan it pays, or how to follow one when it is in
/// the category for loans.
class LoanOfBill extends ConsumerWidget {
  const LoanOfBill({
    required this.seriesId,
    required this.categoryId,
    required this.isMonthly,
    super.key,
  });

  final String seriesId;
  final String categoryId;

  /// Only then can it be an EMI.
  final bool isMonthly;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = Texts.of(context);
    final loans = ref.watch(loansProvider).value;
    if (loans == null) return const SizedBox.shrink();
    final view = loans
        .where((v) => v.loan.seriesId == seriesId && !v.isClosed)
        .firstOrNull;
    if (view == null && (categoryId != LoanStore.loanCategory || !isMonthly)) {
      return const SizedBox.shrink();
    }
    return GroupedList(
      margin: EdgeInsets.zero,
      children: [
        ListRow(
          leading: const IconTile(AppIcon.bank, tint: MoneyTint.need),
          title: view == null
              ? texts.loanForBill
              : texts.loanOfBill(view.loan.name),
          details: view == null
              ? null
              : LoansSection._details(context, view, ref.watch(todayProvider)),
          amount: view == null
              ? null
              : ref.watch(moneyFormatProvider).roughly(view.balance),
          trailing: const RowArrow(),
          onTap: () => context.push(
            view == null
                ? '/loans/new?bill=$seriesId'
                : '/loans/item/${view.loan.id}',
          ),
        ),
      ],
    );
  }
}
