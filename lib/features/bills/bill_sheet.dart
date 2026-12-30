import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/db/app_database.dart';
import '../../data/stores/ledger_store.dart';
import '../../data/stores/loan_store.dart';
import '../../domain/bill_habits.dart';
import '../../domain/bill_rhythm.dart';
import '../../domain/calendar.dart';
import '../../domain/copy_plan.dart';
import '../../domain/models.dart';
import '../../l10n/app_localizations.dart';
import '../../state/category_look_of.dart';
import '../../state/goals.dart';
import '../../state/family.dart';
import '../../state/loans.dart';
import '../../state/month_hints.dart';
import '../../state/pay_bill.dart';
import '../../state/providers.dart';
import '../../ui/amount_field.dart';
import '../../ui/buttons.dart';
import '../../ui/category_name.dart';
import '../../ui/choice_field.dart';
import '../../ui/dates.dart';
import '../../ui/day_choice.dart';
import '../../ui/goal_field.dart';
import '../../ui/icons.dart';
import '../../ui/large_text.dart';
import '../../ui/money_text.dart';
import '../../ui/palette.dart';
import '../../ui/rhythm_name.dart';
import '../../ui/sheet.dart';
import '../../ui/surfaces.dart';
import '../../ui/text_styles.dart';
import 'loans_section.dart';
import '../../ui/member_face.dart';
import '../../ui/paid_or_planned.dart';
import '../../ui/field_label.dart';

/// How [BillRhythm.isOnce] stands among [BillRhythm.choices].
const _once = (BillRepeat.month, 0);

/// Adds a bill, or edits one in the month being shown.
class BillSheet extends ConsumerStatefulWidget {
  const BillSheet({
    this.itemId,
    this.seriesId,
    this.monthId,
    this.isForLater = false,
    this.isPlan = false,
    this.draft,
    super.key,
  });

  final String? itemId;

  /// A bill that is not due in the month being shown.
  final String? seriesId;

  /// The month of a new bill. Without it, the one being shown.
  final String? monthId;

  /// Hands a new bill to the page that sets up a month, which saves it.
  final bool isForLater;

  /// Something that has to be paid once, such as a service of the bike, unless
  /// the user chooses otherwise.
  final bool isPlan;
  final BillDraft? draft;

  @override
  ConsumerState<BillSheet> createState() => _BillSheetState();
}

enum _PaidChoice { keep, remove }

/// The bill would end before it is due even once.
final class _NeverDueException implements Exception {
  const _NeverDueException();
}

class _BillSheetState extends ConsumerState<BillSheet> with SavesOnce {
  // The month this was opened for, also if midnight passes meanwhile. A bill
  // that exists brings its own, wherever it was opened from.
  late Period _period = ref.read(periodOfPageProvider(widget.monthId));

  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _planned = TextEditingController();
  final _actual = TextEditingController();

  /// The amount paid as it was when the sheet opened.
  var _shownActual = '';
  FixedItemRow? _item;
  var _ready = false;
  var _status = FixedStatus.open;
  var _categoryId = 'builtin-home';
  int? _dueDay;

  /// How often it comes, as it was when the sheet opened and as chosen now.
  var _before = const BillRhythm.monthly(null);
  var _often = BillRhythm.choices.first;
  var _isOnce = false;

  /// The next payment, once somebody has chosen it.
  Day? _pickedNext;
  Day? _lastDay;

  /// The last day that something is due. One that comes once ends with it.
  Day? get _until => _isOnce ? _next : _lastDay;
  var _reminder = BillReminder.toPay;

  /// Whether this is about a bill that is not due in this month.
  bool get _isResting => widget.seriesId != null;

  bool get _isOften =>
      _isOnce == _before.isOnce && _often == (_before.repeat, _before.every);

  /// An ordinary monthly bill has a due day. Any other is counted from the day
  /// of its next payment.
  bool get _hasDueDay =>
      !_isResting &&
      !_isOnce &&
      _often == BillRhythm.choices.first &&
      (_before.isOrdinary || !_isOften);

  /// Where counting begins as long as no day was chosen.
  Day get _usualNext {
    final today = ref.read(todayProvider);
    if (_isOnce && _before.isOnce) return _before.firstDue!;
    final (repeat, every) = _often;
    if (_isResting) return _before.nextFrom(_period.end)!;
    final item = _item;
    final start = _period.contains(today) ? today : _period.start;
    if (item == null) {
      return BillRhythm.monthly(_dueDay).nextFrom(start) ?? start;
    }
    final due = item.dueDate ?? start;
    if (_status == FixedStatus.open) return due;
    // This one is settled, so it is about the one after it.
    final rhythm = _isOften && !_before.isOrdinary
        ? _before
        : BillRhythm(repeat, every, due, dueDay: _monthDay(repeat));
    return rhythm.nextFrom(due.addDays(1))!;
  }

  int? _monthDay(BillRepeat repeat) =>
      repeat == BillRepeat.month ? _dueDay : null;

  Day get _next => _pickedNext ?? _usualNext;

  BillRhythm get _rhythm {
    if (_hasDueDay) return BillRhythm.monthly(_dueDay);
    final picked = _pickedNext;
    if (_isOften &&
        !_before.isOrdinary &&
        (picked == null || picked == _usualNext)) {
      return _before;
    }
    if (_isOnce) return BillRhythm.once(_next);
    final (repeat, every) = _often;
    return BillRhythm(
      repeat,
      every,
      _next,
      dueDay: repeat == BillRepeat.week
          ? null
          : picked?.day ?? _dueDay ?? _next.day,
    );
  }

  void _setOften((BillRepeat, int) often) => setState(() {
    final next = _next;
    final picked = _pickedNext;
    _isOnce = often == _once;
    // A single payment keeps the end that was chosen for others out of it.
    if (_isOnce != _before.isOnce) _lastDay = null;
    _often = _isOnce ? (BillRepeat.month, 12) : often;
    // The day that was there goes on, now as a day of the month.
    if (_hasDueDay && (picked != null || !_before.isOrdinary)) {
      _dueDay = picked == null ? _dueDay ?? next.day : picked.day;
    }
  });

  /// What is due in this month. Of a bill that is there already only what is
  /// still to come is known here.
  List<Day?> get _payments => paymentsIn(
    _period,
    calendar:
        ref.read(calendarProvider).value ?? MonthCalendar(const StartDay(1)),
    rhythm: _rhythm,
    lastDay: _until,
  );

  /// Whether the last payment comes before the next one.
  bool get _isOver => switch (_until) {
    final last? when !_hasDueDay => _next > last,
    _ => false,
  };

  /// Whether nothing would be left of the bill. That is right for one that was
  /// paid for the last time, and a slip for any other.
  bool get _wouldVanish => _isOver && _status == FixedStatus.open;

  /// Nothing has to be paid in this month, so no goal can pay it.
  bool get _isLater =>
      _isResting || (_item == null && !_hasDueDay && _payments.isEmpty);

  /// The goal that pays this month's payment, as far as it can.
  String? _goalId;

  /// Whether a goal was picked just now, rather than saved earlier.
  var _isGoalNew = false;

  /// What the goal has set apart for this bill already.
  int get _goalUsed {
    final item = _item;
    if (item == null || item.status == FixedStatus.skipped) return 0;
    return min(item.fromGoal, item.actual ?? item.planned);
  }

  List<GoalChoice> get _choices => payingGoals(
    ref.read(goalsProvider(ref.read(currentPeriodProvider))).value ?? const [],
    current: _item?.goalId,
    chosen: _goalId,
    used: _goalUsed,
  );

  /// How much of [amount] the goal pays. A bill that is changed keeps its share,
  /// also when the goal has more by now, unless it paid everything.
  int _fromGoal(int amount) {
    final item = _item;
    if (_goalId == null || _isLater) return 0;
    final goal = _choices.where((g) => g.id == _goalId).firstOrNull;
    final most = min(amount, max(goal?.available ?? 0, 0));
    return item != null &&
            !_isGoalNew &&
            item.goalId == _goalId &&
            item.fromGoal < (item.actual ?? item.planned)
        ? min(most, item.fromGoal)
        : most;
  }

  /// What this month's payment comes to, as typed so far.
  int get _charge =>
      ref
          .read(moneyFormatProvider)
          .parse(_status == FixedStatus.paid ? _actual.text : _planned.text) ??
      0;

  /// Whether the paid amount was entered separately. Until then it follows the
  /// planned amount.
  var _hasOwnActual = false;

  @override
  void initState() {
    super.initState();
    _planned.addListener(() {
      if (!_hasOwnActual) _actual.text = _planned.text;
    });
    if (widget.isPlan) {
      _isOnce = true;
      _often = (BillRepeat.month, 12);
    }
    if (widget.draft case final draft?) {
      _name.text = draft.name;
      if (draft.amount > 0) {
        _planned.text = ref.read(moneyFormatProvider).plain(draft.amount);
      }
      _categoryId = draft.categoryId ?? _categoryId;
    }
    _load();
    _loadMember().ignore();
  }

  /// Whom it is for, once somebody chose. Null for everyone.
  String? _memberId;
  var _isMemberChosen = false;

  /// A new one is for whoever is in its name, unless somebody else was chosen.
  String? get _member => _isMemberChosen
      ? _memberId
      : memberFor(_name.text, ref.read(facesProvider), null);

  Future<void> _loadMember() async {
    final store = ref.read(ledgerStoreProvider);
    final item = widget.itemId == null
        ? null
        : await store.fixedItem(widget.itemId!);
    final series = item?.seriesId ?? widget.seriesId;
    if (series == null) return;
    final id = await store.billMember(series);
    if (!mounted || _isMemberChosen) return;
    setState(() {
      _memberId = id;
      _isMemberChosen = true;
    });
  }

  Future<void> _load() async {
    final id = widget.itemId;
    if (widget.seriesId case final seriesId?) {
      final bill = await ref.read(ledgerStoreProvider).billWithRhythm(seriesId);
      if (!mounted) return;
      // Ended meanwhile, or due in this month by now.
      if (bill == null || bill.nextFrom(_period.end) == null) {
        closeSheet(context);
        return;
      }
      final format = ref.read(moneyFormatProvider);
      _name.text = bill.name;
      _planned.text = format.plain(bill.planned);
      _categoryId = bill.categoryId;
      _setRhythm(bill.rhythm);
      _lastDay = bill.lastDay;
      _reminder = bill.reminder;
    }
    if (id != null) {
      final store = ref.read(ledgerStoreProvider);
      final item = await store.fixedItem(id);
      final series = item == null ? null : await store.seriesOf(item);
      final period = item == null ? null : await store.periodOf(item.monthId);
      if (!mounted) return;
      if (item == null) {
        closeSheet(context);
        return;
      }
      final format = ref.read(moneyFormatProvider);
      _item = item;
      _period = period!;
      _name.text = item.name;
      _planned.text = format.plain(item.planned);
      _actual.text = _shownActual = format.plain(item.actual ?? item.planned);
      _status = item.status;
      _categoryId = item.categoryId;
      _setRhythm(series!.rhythm);
      _lastDay = series.lastDay;
      _reminder = series.reminder;
      _hasOwnActual = item.actual != null;
      _goalId = item.goalId;
    }
    setState(() => _ready = true);
  }

  void _setRhythm(BillRhythm rhythm) {
    _before = rhythm;
    _often = (rhythm.repeat, rhythm.every);
    _dueDay = rhythm.dueDay;
    _isOnce = rhythm.isOnce;
  }

  @override
  void dispose() {
    _name.dispose();
    _planned.dispose();
    _actual.dispose();
    super.dispose();
  }

  var _isAsking = false;

  Future<void> _saveTapped() async {
    // A second tap would ask when it was paid once more.
    if (_isAsking || !isComplete(_form)) return;
    _isAsking = true;
    try {
      await _askAndSave();
    } finally {
      _isAsking = false;
    }
  }

  Future<void> _askAndSave() async {
    int? paidAt;
    final item = _item;
    if (item != null &&
        _status == FixedStatus.paid &&
        item.status != FixedStatus.paid) {
      // Not from a provider: nobody may be watching the month of this bill.
      final calendar = await ref.read(settingsStoreProvider).calendar();
      final data = await ref.read(ledgerStoreProvider).month(_period, calendar);
      if (!mounted) return;
      final when = await whenPaid(context, data, item, ref.read(todayProvider));
      if (!when.go || !mounted) return;
      paidAt = when.at;
    }
    await saveOnce(() => _save(paidAt));
  }

  /// The loan that counts on this bill.
  LoanView? get _loan {
    final id = _item?.seriesId ?? widget.seriesId;
    return ref
        .read(loansProvider)
        .value
        ?.where((v) => id != null && v.loan.seriesId == id && !v.isClosed)
        .firstOrNull;
  }

  @override
  String? describeError(Object error) => switch (error) {
    _NeverDueException() => Texts.of(context).billOver,
    BillPaysLoanException() => Texts.of(context).billPaysLoan,
    _ => null,
  };

  /// Only then it is saved: the bill can have been paid on another page, after a
  /// tap on a reminder, while this one was waiting.
  bool _isStatusTouched(FixedItemRow item) =>
      _status != item.status ||
      _status == FixedStatus.paid &&
          (_hasOwnActual != (item.actual != null) ||
              _hasOwnActual && _actual.text != _shownActual);

  Future<void> _save(int? paidAt) async {
    if (_wouldVanish) throw const _NeverDueException();
    final format = ref.read(moneyFormatProvider);
    final store = ref.read(ledgerStoreProvider);
    final calendar = await ref.read(settingsStoreProvider).calendar();
    final name = _name.text.trim();
    final planned = format.parse(_planned.text)!;
    final item = _item;

    if (widget.isForLater) {
      ref
          .read(typedBillsProvider(_period).notifier)
          .add(
            NewBill(
              _period,
              calendar: calendar,
              name: name,
              categoryId: _categoryId,
              planned: planned,
              dueDay: _dueDay,
              rhythm: _rhythm,
              lastDay: _until,
              reminder: _reminder,
              isTyped: true,
            ),
          );
      return;
    }
    if (widget.seriesId case final seriesId?) {
      await store.updateBillWithRhythm(
        seriesId,
        period: _period,
        calendar: calendar,
        today: ref.read(todayProvider),
        name: name,
        planned: planned,
        categoryId: _categoryId,
        rhythm: _rhythm,
        lastDay: _until,
        reminder: _reminder,
      );
      if (_isMemberChosen) await store.setBillMember(seriesId, _memberId);
      return;
    }
    if (item == null) {
      await ref.read(settingsStoreProvider).setCurrency(format.currency);
      final id = await store.addFixed(
        period: _period,
        calendar: calendar,
        name: name,
        planned: planned,
        categoryId: _categoryId,
        rhythm: _rhythm,
        lastDay: _until,
        reminder: _reminder,
        goalId: _goalId,
        fromGoal: _fromGoal(planned),
      );
      if (_member case final member?) {
        final added = await store.fixedItem(id);
        if (added != null) await store.setBillMember(added.seriesId, member);
      }
      return;
    }
    await store.updateFixed(
      item,
      calendar: calendar,
      today: ref.read(todayProvider),
      name: name,
      planned: planned,
      categoryId: _categoryId,
      dueDay: _dueDay,
      rhythm: _rhythm,
      lastDay: _until,
      reminder: _reminder,
      goalId: _goalId,
      fromGoal: _fromGoal(_charge),
      status: _isStatusTouched(item) ? _status : null,
      actual: _hasOwnActual ? format.parse(_actual.text) : null,
      paidAt: item.paidAt ?? paidAt,
    );
    if (_isMemberChosen) await store.setBillMember(item.seriesId, _memberId);
  }

  Future<void> _delete(FixedItemRow item) async {
    if (_isAsking) return;
    _isAsking = true;
    try {
      await _askAndDelete(item);
    } finally {
      _isAsking = false;
    }
  }

  Future<void> _askAndDelete(FixedItemRow item) async {
    final texts = Texts.of(context);
    if (item.status != FixedStatus.paid) {
      return saveOnce(() => _remove(item));
    }
    // Paid before its month began. As an expense of that month, a check of the
    // one in progress would not know where the money went.
    final isEarly = ref.read(todayProvider) < _period.start;
    final canKeep =
        !isEarly && await ref.read(ledgerStoreProvider).canBeSpending(item);
    if (!mounted) return;
    final amount = ref.read(moneyFormatProvider)(item.actual ?? item.planned);
    final loan = _loan;
    final isInLoan =
        loan != null && loan.steps.any((step) => step.payment.id == item.id);
    final body = [
      if (canKeep)
        texts.deletePaidBody(amount)
      else if (!isEarly)
        texts.deletePaidChecked(amount),
      // As an expense it is no EMI any more.
      if (isInLoan) texts.deletePaidLoan,
    ];
    final choice = await showDialog<_PaidChoice>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        title: Text(texts.deletePaidTitle(item.name)),
        content: body.isEmpty ? null : Text(body.join('\n\n')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(texts.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, _PaidChoice.remove),
            child: Text(texts.removePayment),
          ),
          if (canKeep)
            TextButton(
              onPressed: () => Navigator.pop(context, _PaidChoice.keep),
              child: Text(texts.keepAsSpending),
            ),
        ],
      ),
    );
    if (choice == null || !mounted) return;
    final today = ref.read(todayProvider);
    await saveOnce(
      () => switch (choice) {
        _PaidChoice.remove => _remove(item),
        _PaidChoice.keep => ref.read(ledgerStoreProvider).moveFixedToSpending(
          item,
          switch (item.paidAt) {
            final at? => _inPeriod(
              Day.of(DateTime.fromMillisecondsSinceEpoch(at)),
            ),
            null =>
              item.dueDate ?? (_period.contains(today) ? today : _period.start),
          },
        ),
      },
    );
  }

  /// A bill can be paid just before or after its month. The expense has to stay
  /// in the month it was planned in.
  Day _inPeriod(Day day) => day < _period.start
      ? _period.start
      : day >= _period.end
      ? _period.lastDay
      : day;

  Future<void> _remove(FixedItemRow item) async {
    final texts = Texts.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final store = ref.read(ledgerStoreProvider);
    final done = switch (item.dueDate) {
      // Others of it are still there, or come later.
      final due? when !_before.isOrdinary => texts.deletedPayment(
        item.name,
        shortDate(context, due),
      ),
      _ => texts.deletedFixed(item.name),
    };
    await store.deleteFixed(item.id);
    showUndo(messenger, texts, done, () => store.restoreFixed(item.id));
  }

  /// Ends a bill for good, from the payment that is open here on.
  Future<void> _end() async {
    final texts = Texts.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final store = ref.read(ledgerStoreProvider);
    final item = _item;
    final today = ref.read(todayProvider);
    final end = await store.endBill(
      item?.seriesId ?? widget.seriesId!,
      // Payments of an earlier month are still owed.
      from: item?.dueDate ?? (_period.start > today ? _period.start : today),
    );
    showUndo(
      messenger,
      texts,
      texts.billEnded(_name.text.trim()),
      () => store.undoEndBill(end),
    );
  }

  Future<void> _pickNext() async {
    FocusManager.instance.primaryFocus?.unfocus();
    final next = _next;
    final picked = await pickDay(
      context,
      from: next,
      first: _period.start,
      // A yearly bill of next month was perhaps just paid.
      last: Day.clamped(_period.start.year + 2, _period.start.month, 31),
    );
    if (picked != null && mounted) setState(() => _pickedNext = picked);
  }

  /// What the rhythm means: how much a weekly bill makes in this month, or when
  /// a bill comes after the next time.
  String? _meaning(BuildContext context) {
    final texts = Texts.of(context);
    if (_isOver) return texts.billOver;
    final month = shortMonthName(context, _period);
    final payments = _payments;
    final rhythm = _rhythm;
    // One that is there may have been paid, skipped or deleted in part. The page
    // with the bills says what it makes.
    if (_item == null && payments.length > 1) {
      final format = ref.read(moneyFormatProvider);
      final amount = format.parse(_planned.text) ?? 0;
      return texts.billTogether(
        payments.length,
        month,
        format(amount * payments.length),
      );
    }
    if (_isLater && payments.isEmpty) return texts.billNotIn(month);
    final after = rhythm.nextFrom(_next.addDays(1))!;
    return switch (_until) {
      final last? when after > last => null,
      _ => texts.billThen(fullDate(context, after)),
    };
  }

  /// The day of the payment that is [times] from now, with the next one as the
  /// first.
  Day? _dayOf(int times) {
    final rhythm = _rhythm;
    var day = rhythm.nextFrom(_next);
    for (var i = 1; i < times && day != null; i++) {
      day = rhythm.nextFrom(day.addDays(1));
    }
    return day;
  }

  /// How many payments are left, or null without an end, or with one so far away
  /// that nobody counts.
  int? get _times {
    final last = _lastDay;
    if (last == null) return null;
    final rhythm = _rhythm;
    var day = rhythm.nextFrom(_next);
    for (var times = 1; times <= 60 && day != null; times++) {
      final next = rhythm.nextFrom(day.addDays(1));
      if (day <= last && (next == null || next > last)) {
        return times < 2 ? null : times;
      }
      day = next;
    }
    return null;
  }

  /// The months that can hold the last payment: the one shown and the ten years
  /// after it, plus the one chosen earlier.
  List<(Day, String)> _endMonths(BuildContext context) {
    final calendar =
        ref.read(calendarProvider).value ?? MonthCalendar(const StartDay(1));
    final chosen = _lastDay;
    var period = _period;
    final months = <(Day, String)>[];
    for (var i = 0; i < 120; i++) {
      // A bill can end within a month.
      final last = chosen != null && period.contains(chosen)
          ? chosen
          : period.lastDay;
      months.add((last, monthName(context, period)));
      period = calendar.after(period);
    }
    if (chosen != null && !months.any((m) => m.$1 == chosen)) {
      months
        ..add((chosen, monthName(context, calendar.containing(chosen))))
        ..sort((a, b) => a.$1.compareTo(b.$1));
    }
    return months;
  }

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final format = ref.watch(moneyFormatProvider);
    final categories = ref.watch(categoriesProvider).value ?? const [];
    final goals = ref.watch(goalsProvider(ref.watch(currentPeriodProvider)));
    final loans = ref.watch(loansProvider);
    if (!_ready ||
        categories.isEmpty ||
        goals.value == null ||
        loans.isLoading) {
      return const SizedBox(height: 200);
    }
    final isEmi = _loan != null;
    final choices = _choices;
    final fromGoal = _fromGoal(_charge);
    final item = _item;
    final isRhythm = !_before.isOrdinary;
    final months =
        ref.watch(calendarProvider).value ?? MonthCalendar(const StartDay(1));
    final hasTimes =
        !_isOnce &&
        !isEmi &&
        _next >= _period.start &&
        // Without a due day they cannot be counted.
        _dayOf(2) != null &&
        (_lastDay == null || _times != null);
    // The usual suggestion may have been archived or deleted.
    if (item == null && !categories.any((c) => c.id == _categoryId)) {
      _categoryId = categories.first.id;
    }

    return Form(
      key: _form,
      child: SheetBody(
        title: widget.isPlan
            ? texts.planPayment
            : item == null && !_isResting
            ? texts.addBill
            : texts.editBill,
        problem: saveError,
        button: MainButton(
          texts.save,
          onPressed: isSaving ? null : _saveTapped,
        ),
        children: [
          if (widget.isPlan)
            PaidOrPlanned(
              now: Adding.planned,
              onChanged: (other) => context.pushReplacement(
                other == Adding.paid ? '/entry/new' : '/income/new?plan',
              ),
            ),
          // What an open bill is opened for most often comes first.
          if (item != null) ...[
            // Which one of a weekly bill, for example.
            if (item.dueDate case final due? when isRhythm)
              Text(
                texts.paymentOf(shortDate(context, due)),
                textAlign: TextAlign.center,
                style: TextStyles.of(context).bodySoft,
              ),
            _StatusChoice(
              status: _status,
              onChanged: (status) => setState(() => _status = status),
            ),
            if (_status == FixedStatus.paid)
              AmountField(
                controller: _actual,
                format: format,
                label: texts.actualAmount,
                onChanged: (_) => setState(() => _hasOwnActual = true),
              ),
          ],
          TextFormField(
            controller: _name,
            autofocus: item == null && !_isResting,
            // Keyboards learn from what is typed.
            enableIMEPersonalizedLearning: false,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(label: FieldLabel(texts.name)),
            maxLength: 60,
            buildCounter: (
              _, {
              required currentLength,
              required isFocused,
              required maxLength,
            }) => null,
            autovalidateMode: AutovalidateMode.onUserInteractionIfError,
            validator: (text) =>
                (text ?? '').trim().isEmpty ? texts.nameMissing : null,
          ),
          AmountField(
            controller: _planned,
            format: format,
            // Two amounts stand here once the bill is paid.
            label: _status == FixedStatus.paid
                ? texts.plannedAmount
                : _often == BillRhythm.choices.first
                ? texts.amount
                : texts.amountEach,
            onChanged: (_) => setState(() {}),
          ),
          ChoiceField<String?>(
            label: texts.category,
            chosen: categories.any((c) => c.id == _categoryId)
                ? _categoryId
                : null,
            choices: [for (final c in categories) (c.id, CategoryName(c.look))],
            onChanged: (id) => setState(() => _categoryId = id!),
          ),
          if (ref.watch(facesProvider) case final family
              when family.isNotEmpty && !widget.isForLater)
            Semantics(
              container: true,
              label: texts.forWhom,
              child: ListenableBuilder(
                listenable: _name,
                builder: (context, _) => FamilyFaces(
                  family: family,
                  chosen: _member,
                  onChanged: (id) => setState(() {
                    _memberId = id;
                    _isMemberChosen = true;
                  }),
                ),
              ),
            ),
          if (_categoryId == 'builtin-cardBill')
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                texts.cardBillHint,
                style: TextStyles.of(context).bodySoft,
              ),
            ),
          if (_categoryId == 'builtin-cardBill' &&
              item != null &&
              item.status == FixedStatus.open)
            Center(
              child: LinkButton(
                texts.cardDue,
                hasArrow: true,
                onPressed: () =>
                    context.pushReplacement('/bills/item/${item.id}/due'),
              ),
            ),
          ChoiceField<(BillRepeat, int)>(
            label: texts.billRepeat,
            // An EMI comes every month, so there is nothing else to choose.
            helper: isEmi ? texts.billPaysLoan : null,
            chosen: _isOnce ? _once : _often,
            choices: [
              if (!isEmi) (_once, Text(texts.billOnce)),
              for (final (repeat, every) in {...BillRhythm.choices, _often})
                ((repeat, every), Text(rhythmName(texts, repeat, every))),
            ],
            onChanged: isEmi && _often == BillRhythm.choices.first
                ? null
                : _setOften,
          ),
          if (_hasDueDay)
            ChoiceField<int?>(
              label: texts.dueDay,
              chosen: _dueDay,
              choices: [
                (null, Text(texts.noDueDay)),
                for (var day = 1; day <= 31; day++) (day, Text('$day')),
              ],
              onChanged: (day) => setState(() => _dueDay = day),
            )
          else
            _DayField(
              label: texts.nextPayment,
              day: _next,
              helper: _meaning(context),
              onTap: _pickNext,
            ),
          if (_dueDay != null || !_hasDueDay)
            ChoiceField<BillReminder>(
              label: texts.reminder,
              helper: _reminder == BillReminder.automatic
                  ? texts.reminderAutomaticHint
                  : null,
              chosen: _reminder,
              choices: [
                (BillReminder.toPay, Text(texts.reminderToPay)),
                (BillReminder.automatic, Text(texts.reminderPaidAutomatically)),
                (BillReminder.off, Text(texts.reminderOff)),
              ],
              onChanged: (reminder) => setState(() => _reminder = reminder),
            ),
          // One question for the end, in payments where those can be counted, and
          // otherwise in months.
          if (hasTimes)
            ChoiceField<int?>(
              label: texts.billTimes,
              chosen: _times,
              choices: [
                (null, Text(texts.billTimesOpen)),
                for (var times = 2; times <= 60; times++)
                  (
                    times,
                    Text(
                      [
                        texts.billTimesCount(times),
                        if (_dayOf(times) case final last?)
                          monthName(context, months.containing(last)),
                      ].join(', '),
                    ),
                  ),
              ],
              onChanged: (times) => setState(
                () => _lastDay = times == null ? null : _dayOf(times),
              ),
            ),
          if (!_isOnce && !hasTimes)
            ChoiceField<Day?>(
              label: texts.lastPayment,
              chosen: _lastDay,
              choices: [
                (null, Text(texts.noLastPayment)),
                for (final (day, name) in _endMonths(context))
                  (day, Text(name)),
              ],
              onChanged: (day) => setState(() => _lastDay = day),
            ),
          // What a goal has can change until the month is started.
          if (choices.isNotEmpty &&
              _status != FixedStatus.skipped &&
              !widget.isForLater &&
              !_isLater)
            GoalField(
              label: texts.payFrom,
              none: texts.payFromMonth,
              choices: choices,
              format: format,
              chosen: _goalId,
              onChanged: (id) => setState(() {
                _goalId = id;
                _isGoalNew = true;
              }),
              note: _goalId == null
                  ? null
                  : fromGoal < _charge
                  ? texts.goalPaysPart(
                      format(fromGoal),
                      format(_charge - fromGoal),
                    )
                  : texts.goalPaysOnce,
            ),
          if (item != null)
            LoanOfBill(
              seriesId: item.seriesId,
              categoryId: item.categoryId,
              isMonthly: _before.isMonthly,
            ),
          if (item != null || _isResting)
            Column(
              children: [
                if (item != null)
                  LinkButton(
                    isRhythm ? texts.deletePayment : texts.delete,
                    color: Palette.of(context).over,
                    onPressed: isSaving ? null : () => _delete(item),
                  ),
                // One that comes every month is not copied once it is deleted.
                if (isRhythm && !_before.isOnce)
                  LinkButton(
                    texts.endBill,
                    color: Palette.of(context).over,
                    onPressed: isSaving ? null : () => saveOnce(_end),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

/// A field that opens the calendar, with what follows from the day below it.
class _DayField extends StatelessWidget {
  const _DayField({
    required this.label,
    required this.day,
    required this.helper,
    required this.onTap,
  });

  final String label;
  final Day day;
  final String? helper;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Semantics(
      button: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(Radii.field),
        child: InputDecorator(
          decoration: InputDecoration(
            label: FieldLabel(label),
            helper: switch (helper) {
              final helper? => MoneyText(
                helper,
                style: TextStyles.of(context).rowDetail,
              ),
              null => null,
            },
          ),
          child: Row(
            spacing: 8,
            children: [
              Expanded(
                child: Text(
                  fullDate(context, day),
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ),
              LineIcon(
                AppIcon.calendar,
                size: 20,
                color: Palette.of(context).muted,
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

/// Whether a bill is still to pay, paid or skipped. With large or long words they
/// stand below each other.
class _StatusChoice extends StatelessWidget {
  const _StatusChoice({required this.status, required this.onChanged});

  final FixedStatus status;
  final ValueChanged<FixedStatus> onChanged;

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final palette = Palette.of(context);
    final styles = TextStyles.of(context);
    final choices = [
      (FixedStatus.open, texts.statusOpen),
      (FixedStatus.paid, texts.statusPaid),
      (FixedStatus.skipped, texts.statusSkipped),
    ];
    return LayoutBuilder(
      builder: (context, box) {
        final isBelow = !shareLine(
          context,
          [for (final (_, name) in choices) name],
          styles.smallButton,
          width: box.maxWidth,
          around: 25,
        );
        final radius = BorderRadius.circular(isBelow ? Radii.key : 24);
        final parts = [
          for (final (value, name) in choices)
            MergeSemantics(
              child: Semantics(
                button: true,
                selected: value == status,
                inMutuallyExclusiveGroup: true,
                child: InkWell(
                  onTap: () => onChanged(value),
                  borderRadius: radius,
                  child: Padding(
                    // The part itself is smaller than what reacts to a finger.
                    padding: const EdgeInsets.all(4),
                    child: AnimatedContainer(
                      duration: MediaQuery.disableAnimationsOf(context)
                          ? Duration.zero
                          : const Duration(milliseconds: 150),
                      constraints: const BoxConstraints(minHeight: 40),
                      alignment: Alignment.center,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: radius,
                        color: value == status
                            ? palette.chosen
                            : palette.chosen.withValues(alpha: 0),
                      ),
                      child: Text(
                        name,
                        textAlign: TextAlign.center,
                        style: styles.smallButton.copyWith(
                          color: value == status
                              ? palette.onChosen
                              : palette.muted,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ];
        return Material(
          color: palette.field,
          borderRadius: radius,
          child: isBelow
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: parts,
                )
              : Row(
                  children: [for (final part in parts) Expanded(child: part)],
                ),
        );
      },
    );
  }
}
