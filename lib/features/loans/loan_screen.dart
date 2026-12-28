import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/stores/loan_store.dart';
import '../../domain/calendar.dart';
import '../../domain/loan_plan.dart';
import '../../l10n/app_localizations.dart';
import '../../state/goals.dart';
import '../../state/loans.dart';
import '../../state/providers.dart';
import '../../ui/balanced_text.dart';
import '../../ui/big_amount.dart';
import '../../ui/buttons.dart';
import '../../ui/cards.dart';
import '../../ui/charts/loan_curve.dart';
import '../../ui/dates.dart';
import '../../ui/empty_state.dart';
import '../../ui/fact_row.dart';
import '../../ui/hero_page.dart';
import '../../ui/icons.dart';
import '../../ui/limit_bar.dart';
import '../../ui/list_row.dart';
import '../../ui/money_format.dart';
import '../../ui/money_text.dart';
import '../../ui/money_tint.dart';
import '../../ui/section_header.dart';
import '../../ui/sheet.dart';
import '../../ui/surfaces.dart';
import '../../ui/text_styles.dart';
import 'loan_history.dart';
import 'loan_what_if.dart';
import 'rate_field.dart';

/// One loan: what is still owed, when it ends, and what paying extra would
/// change.
class LoanScreen extends ConsumerStatefulWidget {
  const LoanScreen({required this.loanId, super.key});

  final String loanId;

  @override
  ConsumerState<LoanScreen> createState() => _LoanScreenState();
}

class _LoanScreenState extends ConsumerState<LoanScreen> {
  String get loanId => widget.loanId;

  var _isBusy = false;

  /// One change at a time, so that a double tap does nothing twice.
  Future<void> _once(Future<void> Function() change) async {
    if (_isBusy) return;
    _isBusy = true;
    final messenger = ScaffoldMessenger.of(context);
    final texts = Texts.of(context);
    try {
      await change();
    } on Object {
      messenger.showSnackBar(SnackBar(content: Text(texts.saveFailed)));
    } finally {
      _isBusy = false;
    }
  }

  /// Says first what will happen, because the bill ends with it.
  Future<void> _finish(LoanView view) async {
    final texts = Texts.of(context);
    final bill = view.bill;
    final isSure = await showDialog<bool>(
      context: context,
      builder: (context) {
        void close(bool answer) {
          if (ModalRoute.of(context)?.isCurrent ?? false) {
            Navigator.pop(context, answer);
          }
        }

        return AlertDialog(
          scrollable: true,
          title: Text(texts.loanFinishTitle(view.loan.name)),
          content: Text(
            [
              texts.loanFinishBody,
              if (bill != null) texts.loanFinishBill(bill.name),
            ].join(' '),
          ),
          actions: [
            TextButton(
              onPressed: () => close(false),
              child: Text(texts.cancel),
            ),
            TextButton(
              onPressed: () => close(true),
              child: Text(texts.loanFinishGo),
            ),
          ],
        );
      },
    );
    if (isSure != true || !mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    final store = ref.read(loanStoreProvider);
    final closed = await store.close(
      loanId,
      period: ref.read(currentPeriodProvider),
    );
    showUndo(
      messenger,
      texts,
      texts.loanFinished(view.loan.name),
      () => store.undoClose(closed),
    );
  }

  Future<void> _remove(LoanView view) async {
    final texts = Texts.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final store = ref.read(loanStoreProvider);
    await store.remove(loanId);
    showUndo(
      messenger,
      texts,
      texts.loanRemoved(view.loan.name),
      () => store.restore(loanId),
    );
    if (mounted) closeSheet(context);
  }

  Future<void> _setBillEnd(LoanBill bill, Day end) async {
    final texts = Texts.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final store = ref.read(loanStoreProvider);
    final month = _monthOf(end);
    final before = await store.setBillEnd(bill.seriesId, end);
    showUndo(
      messenger,
      texts,
      texts.loanBillEndSet(month),
      () => store.setBillEnd(bill.seriesId, before),
    );
  }

  /// The name of the month a bill ends in, as on the page of the bill.
  String _monthOf(Day end) => monthName(
    context,
    (ref.read(calendarProvider).value ?? MonthCalendar(const StartDay(1)))
        .containing(end),
  );

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final loans = ref.watch(loansProvider);
    final view = loans.value?.where((v) => v.loan.id == loanId).firstOrNull;
    if (view == null) {
      return HeroPage(
        title: texts.loansTitle,
        slivers: [
          SliverToBoxAdapter(
            child: loans.hasError
                ? ReadFailed(onRetry: () => ref.invalidate(loansProvider))
                : !loans.hasValue
                ? null
                : Padding(
                    padding: const EdgeInsets.fromLTRB(28, 28, 28, 0),
                    child: Text(
                      texts.loanGone,
                      textAlign: TextAlign.center,
                      style: TextStyles.of(context).bodySoft,
                    ),
                  ),
          ),
        ],
      );
    }
    final format = ref.watch(moneyFormatProvider);
    final calendar = ref.watch(calendarProvider).value;
    final today = ref.watch(todayProvider);
    final plan = view.schedule(today);
    final bill = view.bill;
    final isOpen = !view.isClosed;
    final isDone = view.balance == 0;
    final billEnd = calendar == null ? null : view.billEnd(plan, calendar);

    return HeroPage(
      title: view.loan.name,
      actions: [
        _Menu(
          isClosed: view.isClosed,
          onEdit: () => context.push('/loans/item/$loanId/edit'),
          onCorrect: () => context.push('/loans/item/$loanId/edit?balance'),
          onFinish: () => _once(() => _finish(view)),
          onReopen: () =>
              _once(() => ref.read(loanStoreProvider).reopen(loanId)),
          onRemove: () => _once(() => _remove(view)),
        ),
      ],
      hero: _Hero(view: view, format: format),
      space: 24,
      footer: !isOpen || isDone
          ? null
          : MainButton(
              texts.loanExtra,
              height: 56,
              onPressed: () => context.push('/loans/item/$loanId/extra'),
            ),
      slivers: [
        SliverList.list(
          children: [
            if (isOpen && isDone)
              _Suggestion(
                icon: AppIcon.check,
                title: texts.loanNothingLeft,
                body: texts.loanNothingLeftBody,
                button: texts.loanFinishGo,
                onPressed: () => _once(() => _finish(view)),
              ),
            if (isOpen && !isDone) ...[
              Padding(
                padding: const EdgeInsets.only(top: 14),
                child: _Outlook(
                  view: view,
                  plan: plan,
                  next: view.nextPayment(today),
                  format: format,
                ),
              ),
              if (bill == null)
                _Suggestion(
                  icon: AppIcon.receipt,
                  title: texts.loanNoBillTitle,
                  body: texts.loanNoBillBody,
                  button: texts.loanChooseBill,
                  onPressed: () => context.push('/loans/item/$loanId/edit'),
                )
              else if (billEnd != null)
                _Suggestion(
                  icon: AppIcon.calendar,
                  title: texts.loanBillEndTitle,
                  body: switch (bill.lastDay) {
                    null => texts.loanBillEndNone(bill.name, _monthOf(billEnd)),
                    final now => texts.loanBillEndOther(
                      bill.name,
                      _monthOf(now),
                      _monthOf(billEnd),
                    ),
                  },
                  button: texts.loanBillEndGo(_monthOf(billEnd)),
                  onPressed: () => _once(() => _setBillEnd(bill, billEnd)),
                ),
              if (plan.hasEnd && !format.isHidden)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Section(
                    header: SectionHeader(title: texts.loanChart),
                    child: SurfaceCard(
                      child: LoanCurve(plan: plan, format: format),
                    ),
                  ),
                ),
              Padding(
                // Found again when a card above it comes or goes, or what was
                // typed would be gone.
                key: const ValueKey('what if'),
                padding: const EdgeInsets.only(top: 12),
                child: LoanWhatIf(view: view),
              ),
            ],
          ],
        ),
        LoanHistory(view: view),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(28, 18, 28, 0),
            child: Column(
              children: [
                Balanced(
                  child: Text(
                    texts.loanBankCounts,
                    textAlign: TextAlign.center,
                    style: TextStyles.of(context).rowDetail,
                  ),
                ),
                if (isOpen)
                  LinkButton(
                    texts.loanCorrect,
                    onPressed: () =>
                        context.push('/loans/item/$loanId/edit?balance'),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _Menu extends StatelessWidget {
  const _Menu({
    required this.isClosed,
    required this.onEdit,
    required this.onCorrect,
    required this.onFinish,
    required this.onReopen,
    required this.onRemove,
  });

  final bool isClosed;
  final VoidCallback onEdit;
  final VoidCallback onCorrect;
  final VoidCallback onFinish;
  final VoidCallback onReopen;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    return PopupMenuButton<VoidCallback>(
      icon: const LineIcon(AppIcon.more),
      tooltip: texts.more,
      position: PopupMenuPosition.under,
      onSelected: (action) => action(),
      itemBuilder: (context) => [
        for (final (name, action) in [
          if (isClosed)
            (texts.loanReopen, onReopen)
          else ...[
            (texts.loanEdit, onEdit),
            (texts.loanCorrect, onCorrect),
            (texts.loanFinish, onFinish),
          ],
          (texts.loanRemove, onRemove),
        ])
          PopupMenuItem(value: action, child: Text(name)),
      ],
    );
  }
}

/// What is still owed, and how much of the loan is done if that is known.
class _Hero extends StatelessWidget {
  const _Hero({required this.view, required this.format});

  final LoanView view;
  final MoneyFormat format;

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final styles = TextStyles.of(context);
    final original = view.loan.original;
    final closedAt = view.loan.closedAt;
    // Whatever was still owed by this count, the bank has the last word.
    final balance = closedAt == null ? view.balance : 0;
    // To whole rupees once it is worked out. Nobody knows the paise of an
    // estimate.
    final shown = view.steps.isEmpty
        ? balance
        : balance - balance % format.wholeUnit;
    final Day(:year, :month) = Day.of(
      DateTime.fromMillisecondsSinceEpoch(closedAt ?? 0),
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 6, 22, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            container: true,
            liveRegion: true,
            child: MergeSemantics(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    closedAt == null
                        ? texts.loanOwed
                        : texts.loanPaidOffOn(
                            monthOfYear(context, year, month),
                          ),
                    style: styles.label,
                  ),
                  BigAmount(shown, format: format, style: styles.goalMoney),
                  if (original != null)
                    MoneyText(
                      texts.loanOfBorrowed(format(original)),
                      strong: [format(original)],
                      style: styles.bodySoft,
                    ),
                  if (closedAt != null && view.balance > 0)
                    MoneyText(
                      texts.loanOwedUnpaid(format.roughly(view.balance)),
                      style: styles.bodySoft,
                    ),
                ],
              ),
            ),
          ),
          // The bar would give away how much it is.
          if (original != null && balance <= original && !format.isHidden) ...[
            const SizedBox(height: 12),
            PatternBar(
              tint: MoneyTint.need,
              share: (original - balance) / original,
            ),
          ],
        ],
      ),
    );
  }
}

/// When it ends, what the interest still comes to, and the EMI.
class _Outlook extends StatelessWidget {
  const _Outlook({
    required this.view,
    required this.plan,
    required this.next,
    required this.format,
  });

  final LoanView view;
  final LoanSchedule plan;
  final Day next;
  final MoneyFormat format;

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final LoanView(:loan, :bill, :balance) = view;
    final rate = loan.rate == 0
        ? texts.loanNoInterest
        : texts.loanRateShown(rateText(loan.rate, format));
    return GroupedList(
      children: [
        if (plan.last case final last?)
          ListRow(
            leading: const IconTile(AppIcon.flag, tint: MoneyTint.saving),
            title: texts.loanEndsAbout(
              monthOfYear(context, last.year, last.month),
            ),
            details: texts.loanEmisLeft(plan.months.length),
          )
        else
          FactRow(
            AppIcon.info,
            plan.end == LoanEnd.never
                ? texts.loanNeverEndsBody(
                    format(loanInterest(balance, loan.rate)),
                  )
                : texts.loanTooFarBody,
            title: plan.end == LoanEnd.never
                ? texts.loanNeverEnds
                : texts.loanTooFar,
            tint: MoneyTint.want,
          ),
        if (plan.interest case final interest?)
          ListRow(
            leading: const IconTile(AppIcon.bank),
            title: texts.loanInterestLeft,
            details: rate,
            amount: format.roughly(interest),
          ),
        ListRow(
          leading: const IconTile(AppIcon.receipt, tint: MoneyTint.need),
          title: texts.loanEmi,
          // Only the user knows which of the two is out of date.
          details: bill == null || bill.planned == loan.payment
              ? texts.loanNextEmi(shortDate(context, next))
              : texts.loanNextEmiBill(
                  shortDate(context, next),
                  format(bill.planned),
                ),
          amount: format(loan.payment),
          onTap: bill == null
              ? null
              : () => context.push(switch (bill.itemId) {
                  final id? => '/bills/item/$id',
                  null => '/bills/series/${bill.seriesId}',
                }),
        ),
      ],
    );
  }
}

/// One thing the app cannot decide by itself, with a button that does it.
class _Suggestion extends StatelessWidget {
  const _Suggestion({
    required this.icon,
    required this.title,
    required this.body,
    required this.button,
    required this.onPressed,
  });

  final AppIcon icon;
  final String title;
  final String body;
  final String button;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final styles = TextStyles.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: SurfaceCard(
        isLit: true,
        radius: Radii.list,
        padding: const EdgeInsets.all(13),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 12,
          children: [
            IconTile(icon, tint: MoneyTint.need),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: styles.rowTitle),
                  const SizedBox(height: 2),
                  Balanced(child: Text(body, style: styles.bodySoft)),
                  const SizedBox(height: 8),
                  PillButton(button, onPressed: onPressed),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
