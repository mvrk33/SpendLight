import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/stores/loan_store.dart';
import '../../domain/calendar.dart';
import '../../domain/loan_plan.dart';
import '../../l10n/app_localizations.dart';
import '../../state/goals.dart';
import '../../state/loans.dart';
import '../../state/pay_bill.dart';
import '../../state/providers.dart';
import '../../ui/amount_field.dart';
import '../../ui/balanced_text.dart';
import '../../ui/buttons.dart';
import '../../ui/cards.dart';
import '../../ui/choice_field.dart';
import '../../ui/dates.dart';
import '../../ui/day_field.dart';
import '../../ui/fact_row.dart';
import '../../ui/icons.dart';
import '../../ui/money_format.dart';
import '../../ui/money_text.dart';
import '../../ui/sheet.dart';
import '../../ui/text_styles.dart';
import 'rate_field.dart';
import '../../ui/field_label.dart';

/// Which bill pays the loan.
sealed class _BillChoice {
  const _BillChoice();
}

final class _NoBill extends _BillChoice {
  const _NoBill();
}

final class _NewBill extends _BillChoice {
  const _NewBill();
}

final class _ThisBill extends _BillChoice {
  const _ThisBill(this.seriesId);

  final String seriesId;

  @override
  bool operator ==(Object other) =>
      other is _ThisBill && other.seriesId == seriesId;

  @override
  int get hashCode => seriesId.hashCode;
}

/// Adds a loan, changes one, or only takes over the balance of the bank.
class LoanSheet extends ConsumerStatefulWidget {
  const LoanSheet({
    this.loanId,
    this.billId,
    this.isOnlyBalance = false,
    super.key,
  });

  final String? loanId;

  /// The bill, by its series, that a new loan is added for.
  final String? billId;
  final bool isOnlyBalance;

  @override
  ConsumerState<LoanSheet> createState() => _LoanSheetState();
}

class _LoanSheetState extends ConsumerState<LoanSheet> with SavesOnce {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _balance = TextEditingController();
  final _rate = TextEditingController();
  final _payment = TextEditingController();
  final _original = TextEditingController();
  late final Day _today = ref.read(todayProvider);
  late final Period _period = ref.read(currentPeriodProvider);
  late Day _asOf = _today;
  late int _dueDay = _today.day;
  LoanView? _view;
  var _bills = const <LoanBill>[];

  /// Null until somebody has chosen, when it could be one of several.
  _BillChoice? _bill = const _NewBill();

  /// A bill that is added to a month before it is set up would stop the app from
  /// asking for all the others.
  var _canMakeBill = true;
  var _isReady = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final id = widget.loanId;
    final store = ref.read(loanStoreProvider);
    // Before anything is waited for, because a lock can close this meanwhile.
    final ledger = ref.read(ledgerStoreProvider);
    final (today, period) = (_today, _period);
    final calendar = await ref.read(settingsStoreProvider).calendar();
    final view = id == null ? null : await store.one(id);
    final month = await ledger.month(period, calendar);
    final bills = await store.freeBills(
      since: calendar.step(period, -2),
      today: today,
      loanId: id,
    );
    if (!mounted) return;
    if (id != null && view == null) return closeSheet(context);
    final format = ref.read(moneyFormatProvider);
    _bills = bills;
    _canMakeBill = !month.needsSetup;
    if (view != null) {
      final loan = view.loan;
      _view = view;
      _name.text = loan.name;
      _rate.text = rateText(loan.rate, format);
      _payment.text = format.plain(loan.payment);
      _original.text = switch (loan.original) {
        final original? => format.plain(original),
        null => '',
      };
      if (!widget.isOnlyBalance) {
        _balance.text = format.plain(loan.balance);
        _asOf = loan.asOf;
      }
      _dueDay = view.dueDay;
      final series = loan.seriesId;
      _bill = bills.any((bill) => bill.seriesId == series)
          ? _ThisBill(series!)
          : const _NoBill();
    } else {
      // Which one it is can only be known when there is just one.
      final loans = [
        for (final bill in bills)
          if (bill.categoryId == LoanStore.loanCategory) bill,
      ];
      final asked = bills.where((bill) => bill.seriesId == widget.billId);
      final chosen = asked.firstOrNull ?? loans.singleOrNull;
      // Making one more without a word would count its EMI twice.
      _bill = loans.length > 1
          ? null
          : _canMakeBill
          ? const _NewBill()
          : const _NoBill();
      if (chosen != null) _choose(_ThisBill(chosen.seriesId));
    }
    setState(() => _isReady = true);
  }

  @override
  void dispose() {
    for (final field in [_name, _balance, _rate, _payment, _original]) {
      field.dispose();
    }
    super.dispose();
  }

  LoanBill? get _chosenBill => switch (_bill) {
    _ThisBill(:final seriesId) =>
      _bills.where((bill) => bill.seriesId == seriesId).firstOrNull,
    _ => null,
  };

  /// A bill that is there already and looks like the new one that would be made.
  LoanBill? _twin(MoneyFormat format) {
    if (_bill is! _NewBill) return null;
    String plain(String name) => name.trim().toLowerCase();
    final name = plain(_name.text);
    final payment = format.parse(_payment.text) ?? 0;
    return _bills
            .where((bill) => name.isNotEmpty && plain(bill.name) == name)
            .firstOrNull ??
        _bills
            .where(
              (bill) =>
                  payment > 0 &&
                  bill.planned == payment &&
                  bill.categoryId == LoanStore.loanCategory,
            )
            .firstOrNull;
  }

  /// What the bill already tells need not be typed again.
  void _choose(_BillChoice choice) {
    final before = _chosenBill;
    _bill = choice;
    final bill = _chosenBill;
    if (bill == null) return;
    final format = ref.read(moneyFormatProvider);
    bool isUntouched(TextEditingController field, String? filled) =>
        field.text.trim().isEmpty || field.text == filled;
    if (isUntouched(_name, before?.name)) _name.text = bill.name;
    if (bill.planned > 0 &&
        // Nobody typed it here, so it stays as hidden as on the page behind.
        !format.isHidden &&
        isUntouched(
          _payment,
          before == null ? null : format.plain(before.planned),
        )) {
      _payment.text = format.plain(bill.planned);
    }
  }

  bool get _isRateChanged => switch (_view) {
    final view? =>
      parseRate(_rate.text, ref.read(moneyFormatProvider)) != view.loan.rate,
    null => false,
  };

  @override
  String? describeError(Object error) =>
      error is BillNotFreeException ? Texts.of(context).loanBillTaken : null;

  Future<void> _correct() async {
    final texts = Texts.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final store = ref.read(loanStoreProvider);
    final before = await store.correct(
      widget.loanId!,
      figure: ref.read(moneyFormatProvider).parse(_balance.text)!,
      asOf: _asOf,
    );
    showUndo(
      messenger,
      texts,
      texts.loanCorrected,
      () => store.undoCorrect(before),
    );
  }

  var _isAsking = false;

  Future<void> _submit() async {
    // A second tap would ask the same question once more.
    if (_isAsking || !isComplete(_form)) return;
    _isAsking = true;
    try {
      final when = await _whenPaid();
      if (!when.go || !mounted) return;
      await saveOnce(() => _save(when.at));
    } finally {
      _isAsking = false;
    }
  }

  /// When the EMI was paid that a new bill begins with, if that can be part of
  /// what a balance check found missing.
  Future<Moment> _whenPaid() async {
    const now = (go: true, at: null);
    if (widget.isOnlyBalance || _bill is! _NewBill) return now;
    // Before anything is waited for, because a lock can close this meanwhile.
    final ledger = ref.read(ledgerStoreProvider);
    final calendar = await ref.read(settingsStoreProvider).calendar();
    final data = await ledger.month(_period, calendar);
    if (!mounted) return (go: false, at: null);
    final day = data.check?.day;
    if (day == null ||
        day > _asOf ||
        !calendar.dueDatesIn(_period, _dueDay).contains(day)) {
      return now;
    }
    return whenEmiPaid(context, data, _name.text.trim(), day);
  }

  Future<void> _save(int? recordedAt) async {
    if (widget.isOnlyBalance) return _correct();
    final format = ref.read(moneyFormatProvider);
    final store = ref.read(loanStoreProvider);
    final settings = ref.read(settingsStoreProvider);
    final name = _name.text.trim();
    final figure = format.parse(_balance.text)!;
    final rate = parseRate(_rate.text, format)!;
    final payment = format.parse(_payment.text)!;
    final original = _original.text.trim().isEmpty
        ? null
        : format.parse(_original.text);
    final seriesId = _chosenBill?.seriesId;
    final newBill = _bill is _NewBill
        ? (
            period: _period,
            calendar: await settings.calendar(),
            dueDay: _dueDay,
          )
        : null;
    await settings.setCurrency(format.currency);
    if (_view case final view?) {
      await store.update(
        view.loan.id,
        name: name,
        figure: figure,
        asOf: _asOf,
        rate: rate,
        payment: payment,
        original: original,
        seriesId: seriesId,
        newBill: newBill,
        recordedAt: recordedAt,
      );
    } else {
      await store.add(
        name: name,
        figure: figure,
        asOf: _asOf,
        rate: rate,
        payment: payment,
        original: original,
        seriesId: seriesId,
        newBill: newBill,
        recordedAt: recordedAt,
      );
    }
  }

  /// Where the numbers lead, before anything is saved. Not while changing a
  /// loan, nor for an end counted from a balance that is older than an EMI:
  /// what was paid since then only its page knows.
  LoanSchedule? _plan(MoneyFormat format) {
    if (_view != null) return null;
    final balance = format.parse(_balance.text) ?? 0;
    final payment = format.parse(_payment.text) ?? 0;
    final rate = parseRate(_rate.text, format);
    if (balance <= 0 || payment <= 0 || rate == null) return null;
    final dueDay = switch (_bill) {
      _NewBill() => _dueDay,
      _ => _chosenBill?.dueDay ?? _asOf.day,
    };
    final first = nextLoanPayment(asOf: _asOf, today: _today, dueDay: dueDay);
    final plan = LoanSchedule.of(
      balance: balance,
      rate: rate,
      payment: payment,
      first: first,
      dueDay: dueDay,
    );
    final isOld =
        nextLoanPayment(asOf: _asOf, today: _asOf, dueDay: dueDay) < first;
    return isOld && plan.hasEnd ? null : plan;
  }

  @override
  Widget build(BuildContext context) {
    if (!_isReady) return const SizedBox(height: 200);
    final texts = Texts.of(context);
    final styles = TextStyles.of(context);
    final format = ref.watch(moneyFormatProvider);
    final plan = _plan(format);
    final balance = [
      AmountField(
        controller: _balance,
        format: format,
        label: texts.loanBalance,
        isMain: widget.isOnlyBalance,
        autofocus: widget.isOnlyBalance,
        // A new loan with nothing owed would be over before it began.
        allowZero: _view != null,
        onChanged: (_) => setState(() {}),
      ),
      DayField(
        label: texts.loanAsOf,
        day: _asOf,
        first: Day(_today.year - 40, 1, 1),
        last: _today,
        helper: _asOf < _today ? texts.loanAsOfOld : texts.loanAsOfHint,
        onChanged: (day) => setState(() => _asOf = day),
      ),
    ];

    return Form(
      key: _form,
      child: SheetBody(
        title: widget.isOnlyBalance
            ? texts.loanCorrect
            : _view == null
            ? texts.loanAdd
            : texts.loanEdit,
        problem: saveError,
        button: MainButton(texts.save, onPressed: isSaving ? null : _submit),
        children: widget.isOnlyBalance
            ? [
                Text(_view!.loan.name, style: styles.rowTitle),
                ...balance,
                Balanced(
                  child: Text(texts.loanCorrectBody, style: styles.rowDetail),
                ),
              ]
            : [
                ..._billFields(context, format),
                TextFormField(
                  controller: _name,
                  onChanged: (_) => setState(() {}),
                  // Keyboards learn from what is typed.
                  enableIMEPersonalizedLearning: false,
                  textCapitalization: TextCapitalization.sentences,
                  maxLength: 40,
                  decoration: InputDecoration(
                    label: FieldLabel(texts.name),
                    counterText: '',
                  ),
                  autovalidateMode: AutovalidateMode.onUserInteractionIfError,
                  validator: (text) =>
                      (text ?? '').trim().isEmpty ? texts.nameMissing : null,
                ),
                AmountField(
                  controller: _payment,
                  format: format,
                  label: texts.loanEmi,
                  allowZero: false,
                  onChanged: (_) => setState(() {}),
                ),
                RateField(
                  controller: _rate,
                  format: format,
                  onChanged: (_) => setState(() {}),
                ),
                if (_isRateChanged)
                  GroupedList(
                    margin: EdgeInsets.zero,
                    children: [FactRow(AppIcon.info, texts.loanRateChanged)],
                  ),
                ...balance,
                AmountField(
                  controller: _original,
                  format: format,
                  label: texts.loanOriginal,
                  helper: texts.notNeeded,
                  isOptional: true,
                  allowZero: false,
                ),
                if (plan != null)
                  Semantics(
                    liveRegion: true,
                    child: MoneyText(
                      _effect(context, plan, format),
                      style: styles.body,
                    ),
                  ),
                Balanced(
                  child: Text(texts.loanBankCounts, style: styles.rowDetail),
                ),
              ],
      ),
    );
  }

  List<Widget> _billFields(BuildContext context, MoneyFormat format) {
    final texts = Texts.of(context);
    return [
      FormField<_BillChoice>(
        validator: (_) => _bill == null ? texts.loanBillMissing : null,
        builder: (field) => ChoiceField<_BillChoice?>(
          label: texts.loanBill,
          helper: !_canMakeBill && _bill is _NoBill
              ? texts.loanBillLater(shortMonthName(context, _period))
              : _bill is _NoBill
              ? texts.loanNoBillBody
              : texts.loanBillHint,
          problem: _bill == null ? field.errorText : null,
          chosen: _bill,
          choices: [
            for (final bill in _bills)
              (
                _ThisBill(bill.seriesId),
                Text(texts.goalWithAmount(bill.name, format(bill.planned))),
              ),
            if (_canMakeBill) (const _NewBill(), Text(texts.loanBillNew)),
            (const _NoBill(), Text(texts.loanBillNone)),
          ],
          onChanged: (choice) => setState(() => _choose(choice!)),
        ),
      ),
      if (_twin(format) case final twin?)
        GroupedList(
          margin: EdgeInsets.zero,
          children: [FactRow(AppIcon.info, texts.loanBillTwin(twin.name))],
        ),
      if (_bill is _NewBill)
        ChoiceField<int>(
          label: texts.loanDueDay,
          chosen: _dueDay,
          choices: [for (var day = 1; day <= 31; day++) (day, Text('$day'))],
          onChanged: (day) => setState(() => _dueDay = day),
        ),
    ];
  }

  String _effect(BuildContext context, LoanSchedule plan, MoneyFormat format) {
    final texts = Texts.of(context);
    final last = plan.last;
    if (last == null) {
      return plan.end == LoanEnd.never
          ? texts.loanNeverEndsBody(
              format(
                loanInterest(plan.balance, parseRate(_rate.text, format)!),
              ),
            )
          : texts.loanTooFarBody;
    }
    return texts.loanEffect(
      texts.loanEmisLeft(plan.months.length),
      monthOfYear(context, last.year, last.month),
      format.roughly(plan.interest!),
    );
  }
}
