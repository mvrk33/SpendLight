import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/stores/loan_store.dart';
import '../../domain/calendar.dart';
import '../../l10n/app_localizations.dart';
import '../../state/loans.dart';
import '../../state/pay_bill.dart';
import '../../state/providers.dart';
import '../../ui/amount_field.dart';
import '../../ui/balanced_text.dart';
import '../../ui/buttons.dart';
import '../../ui/day_choice.dart';
import '../../ui/money_text.dart';
import '../../ui/sheet.dart';
import '../../ui/text_styles.dart';

/// Notes something that was paid on top of the EMI.
class ExtraSheet extends ConsumerStatefulWidget {
  const ExtraSheet({required this.loanId, super.key});

  final String loanId;

  @override
  ConsumerState<ExtraSheet> createState() => _ExtraSheetState();
}

class _ExtraSheetState extends ConsumerState<ExtraSheet> with SavesOnce {
  final _form = GlobalKey<FormState>();
  final _amount = TextEditingController();
  late final Day _today = ref.read(todayProvider);
  late Day _day = _today;
  var _isAsking = false;

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  Future<void> _saveTapped() async {
    // A second tap would ask the same question once more.
    if (_isAsking || !isComplete(_form)) return;
    _isAsking = true;
    // Before anything is waited for, because a lock can close this meanwhile.
    final ledger = ref.read(ledgerStoreProvider);
    try {
      final calendar = await ref.read(settingsStoreProvider).calendar();
      final data = await ledger.month(calendar.containing(_day), calendar);
      if (!mounted) return;
      final when = await whenSpent(context, data, _day);
      if (!when.go || !mounted) return;
      await saveOnce(() => _save(calendar, when.at));
    } finally {
      _isAsking = false;
    }
  }

  Future<void> _save(MonthCalendar calendar, int? at) async {
    final texts = Texts.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final ledger = ref.read(ledgerStoreProvider);
    final id = await ref
        .read(loanStoreProvider)
        .payExtra(
          widget.loanId,
          amount: ref.read(moneyFormatProvider).parse(_amount.text)!,
          day: _day,
          calendar: calendar,
          recordedAt: at,
        );
    showUndo(
      messenger,
      texts,
      texts.loanExtraSaved,
      () => ledger.deleteEntry(id),
    );
  }

  Future<void> _chooseDay(LoanView view) async {
    final picked = await pickDay(
      context,
      from: _day,
      // What was paid before is in the balance already.
      first: view.loan.asOf,
      last: _today,
    );
    if (picked != null && mounted) setState(() => _day = picked);
  }

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final styles = TextStyles.of(context);
    final format = ref.watch(moneyFormatProvider);
    final view = ref
        .watch(loansProvider)
        .value
        ?.where((v) => v.loan.id == widget.loanId)
        .firstOrNull;
    if (view == null) return const SizedBox(height: 200);
    final amount = format.parse(_amount.text) ?? 0;
    final isMore = amount > view.balance;
    final owed = format.roughly(isMore ? view.balance : view.balance - amount);

    return Form(
      key: _form,
      child: SheetBody(
        title: texts.loanExtra,
        problem: saveError,
        button: MainButton(
          texts.save,
          onPressed: isSaving ? null : _saveTapped,
        ),
        children: [
          Text(view.loan.name, style: styles.rowTitle),
          AmountField(
            controller: _amount,
            format: format,
            label: texts.amount,
            isMain: true,
            allowZero: false,
            autofocus: true,
            onChanged: (_) => setState(() {}),
          ),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: OnOneRow(
              DayChoice(
                day: _day,
                today: _today,
                // Yesterday can be before the balance is from.
                onChanged: (day) => day < view.loan.asOf
                    ? _chooseDay(view)
                    : setState(() => _day = day),
                onOther: () => _chooseDay(view),
              ),
            ),
          ),
          if (amount > 0)
            Semantics(
              liveRegion: true,
              child: MoneyText(
                isMore ? texts.loanExtraMore(owed) : texts.loanOwedAfter(owed),
                strong: [owed],
                style: styles.body,
              ),
            ),
          Balanced(child: Text(texts.loanExtraBody, style: styles.rowDetail)),
        ],
      ),
    );
  }
}
