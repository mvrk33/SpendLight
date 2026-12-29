import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/db/app_database.dart';
import '../../data/stores/goal_store.dart';
import '../../data/stores/ledger_store.dart';
import '../../domain/calendar.dart';
import '../../domain/models.dart';
import '../../l10n/app_localizations.dart';
import '../../state/goals.dart';
import '../../state/pay_bill.dart';
import '../../state/providers.dart';
import '../../ui/amount_field.dart';
import '../../ui/buttons.dart';
import '../../ui/dates.dart';
import '../../ui/icons.dart';
import '../../ui/large_text.dart';
import '../../ui/money_format.dart';
import '../../ui/money_text.dart';
import '../../ui/sheet.dart';
import '../../ui/text_styles.dart';
import 'carry_sheet.dart';
import 'sheet_parts.dart';
import '../../ui/balanced_text.dart';

/// Corrects forgotten entries with one question: how much do you have?
class BalanceSheet extends ConsumerStatefulWidget {
  const BalanceSheet({super.key});

  @override
  ConsumerState<BalanceSheet> createState() => _BalanceSheetState();
}

class _BalanceSheetState extends ConsumerState<BalanceSheet> with SavesOnce {
  final _form = GlobalKey<FormState>();
  final _inHand = TextEditingController();
  late final _period = ref.read(shownPeriodProvider);
  late final Day _today = ref.read(todayProvider);
  final _paid = <String>{};
  var _salaryArrived = false;

  /// Many people keep money for goals in the same account.
  var _withGoals = false;

  @override
  void dispose() {
    _inHand.dispose();
    super.dispose();
  }

  var _isAsking = false;

  /// A salary or a bill that is ticked here may have been part of what the check
  /// of the month before found.
  Future<void> _askAndSave(MonthData data, int inHand) async {
    if (_isAsking || isSaving || !isComplete(_form)) return;
    _isAsking = true;
    try {
      int? arrivedAt;
      if (_salaryArrived) {
        final when = await whenArrivedWithCheck(context, data, _today);
        if (!when.go || !mounted) return;
        arrivedAt = when.at;
      }
      final paidAt = <String, int>{};
      for (final item in data.fixed) {
        if (!_paid.contains(item.id)) continue;
        final when = await whenPaidWithCheck(context, data, item, _today);
        if (!when.go || !mounted) return;
        if (when.at case final at?) paidAt[item.id] = at;
      }
      await saveOnce(() => _save(inHand, paidAt, arrivedAt));
    } finally {
      _isAsking = false;
    }
  }

  Future<void> _save(
    int inHand,
    Map<String, int> paidAt,
    int? arrivedAt,
  ) async {
    final texts = Texts.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final store = ref.read(ledgerStoreProvider);
    final undo = await store.checkBalance(
      period: _period,
      day: _today,
      inHand: inHand,
      alsoPaid: _paid,
      paidAt: paidAt,
      salaryArrived: _salaryArrived,
      arrivedAt: arrivedAt,
    );
    showUndo(
      messenger,
      texts,
      texts.balanceSaved,
      () => store.undoBalance(undo),
    );
  }

  Future<void> _remove() async {
    final texts = Texts.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final store = ref.read(ledgerStoreProvider);
    final ids = await store.removeChecks(_period);
    showUndo(
      messenger,
      texts,
      texts.balanceRemoved,
      () => store.restoreChecks(ids),
    );
  }

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final styles = TextStyles.of(context);
    final format = ref.watch(moneyFormatProvider);
    final data = ref.watch(monthDataProvider(_period)).value;
    if (data == null) return const SizedBox(height: 200);

    if (!_period.contains(_today)) return _finished(texts, styles, data);
    final leftover = data.undecidedCarry(_today);
    if (leftover != null) return _decideFirst(texts, styles, data, leftover);

    // Bills that may have been paid without being ticked, also early.
    List<FixedItemRow> openIn(MonthData? month) => [
      for (final bill in month?.bills ?? const <MonthBill>[])
        for (final item in bill.payments)
          // Of a weekly bill the next one is early enough.
          if (item.status == FixedStatus.open &&
              (item == bill.next ||
                  (item.dueDate != null && item.dueDate! <= _today)))
            item,
    ];
    final open = openIn(data);
    final openBefore = openIn(data.previous);
    // Open bills, of any month, still have their part of a goal in the account.
    var forGoals = 0;
    for (final goal
        in ref.watch(goalsProvider(_period)).value ?? const <GoalView>[]) {
      forGoals += max(goal.balance, 0) + goal.reserved;
    }
    for (final item in [...open, ...openBefore]) {
      if (_paid.contains(item.id)) forGoals -= min(item.fromGoal, item.planned);
    }
    final typed = format.parse(_inHand.text);
    final inHand = typed == null || !_withGoals ? typed : typed - forGoals;
    final gap = inHand == null
        ? null
        : data
                  .input(alsoPaid: _paid, salaryArrived: _salaryArrived)
                  .expectedAt(
                    BalanceCheck(
                      inHand: inHand,
                      day: _today,
                      at: DateTime.now().millisecondsSinceEpoch,
                    ),
                  ) -
              inHand;

    return Form(
      key: _form,
      child: SheetBody(
        title: texts.balanceTitle,
        problem: saveError,
        button: MainButton(
          texts.save,
          onPressed: isSaving
              ? null
              : () {
                  if (isComplete(_form)) {
                    final typed = format.parse(_inHand.text)!;
                    _askAndSave(data, _withGoals ? typed - forGoals : typed);
                  }
                },
        ),
        children: [
          Balanced(child: Text(texts.balanceBody, style: styles.bodySoft)),
          if (data.salary != null && data.salaryState != SalaryState.received)
            SheetGroup(
              children: [
                TickRow(
                  text: texts.balanceSalary,
                  isOn: _salaryArrived,
                  onChanged: (isOn) => setState(() => _salaryArrived = isOn),
                ),
              ],
            ),
          if (open.isNotEmpty || openBefore.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                texts.balanceBills,
                style: styles.body.copyWith(fontWeight: FontWeight.w600),
              ),
            ),
          if (open.isNotEmpty) _bills(texts, styles, format, open),
          if (openBefore.isNotEmpty) ...[
            Text(
              texts.balanceBillsBefore(
                shortMonthName(context, data.previous!.period),
              ),
              style: styles.bodySoft,
            ),
            _bills(texts, styles, format, openBefore),
          ],
          AmountField(
            controller: _inHand,
            format: format,
            label: texts.balanceInHand,
            isMain: true,
            allowNegative: true,
            onChanged: (_) => setState(() {}),
          ),
          if (forGoals > 0)
            SheetGroup(
              children: [
                TickRow(
                  text: texts.balanceWithGoals(format(forGoals)),
                  isOn: _withGoals,
                  onChanged: (isOn) => setState(() => _withGoals = isOn),
                ),
              ],
            ),
          if (gap != null) _result(texts, styles, format, gap),
          if (data.check != null) _removeButton(texts),
        ],
      ),
    );
  }

  Widget _bills(
    Texts texts,
    TextStyles styles,
    MoneyFormat format,
    List<FixedItemRow> bills,
  ) => SheetGroup(
    children: [
      for (final item in bills)
        Builder(
          builder: (context) {
            final placed = placeAmount(
              context,
              subtitle: item.dueDate == null
                  ? null
                  : Text(
                      texts.dueOn(shortDate(context, item.dueDate!)),
                      style: styles.rowDetail,
                    ),
              amount: MoneyText(format(item.planned), style: styles.rowMoney),
            );
            return TickRow(
              text: item.name,
              details: placed.subtitle,
              end: placed.trailing,
              isOn: _paid.contains(item.id),
              onChanged: (isOn) => setState(
                () => isOn ? _paid.add(item.id) : _paid.remove(item.id),
              ),
            );
          },
        ),
    ],
  );

  /// What saving this would do, before it is saved.
  Widget _result(Texts texts, TextStyles styles, MoneyFormat format, int gap) {
    final amount = format(gap.abs());
    return Semantics(
      liveRegion: true,
      child: Row(
        spacing: 12,
        children: [
          LineIcon(
            gap == 0 ? AppIcon.check : AppIcon.history,
            color: styles.link,
          ),
          Expanded(
            child: MoneyText(
              gap > 0
                  ? texts.balanceMissing(amount)
                  : gap < 0
                  ? texts.balanceExtra(amount)
                  : texts.balanceExact,
              strong: [if (gap != 0) amount],
              style: styles.body,
            ),
          ),
        ],
      ),
    );
  }

  Widget _removeButton(Texts texts) => Center(
    child: LinkButton(
      texts.balanceRemove,
      onPressed: isSaving ? null : () => saveOnce(_remove),
    ),
  );

  /// A finished month can only lose its check. What is in hand today says
  /// nothing about it.
  Widget _finished(Texts texts, TextStyles styles, MonthData data) => SheetBody(
    title: texts.balanceTitle,
    children: [
      Text(
        texts.balanceFinished,
        textAlign: TextAlign.center,
        style: styles.body,
      ),
      if (data.check != null) _removeButton(texts),
      ?saveError,
    ],
  );

  /// Money left from last month is also in hand, so it has to be settled before
  /// anything can be compared.
  Widget _decideFirst(
    Texts texts,
    TextStyles styles,
    MonthData data,
    int leftover,
  ) => SheetBody(
    title: texts.balanceTitle,
    button: MainButton(
      texts.decide,
      onPressed: () => context.push('/carry?month=${_period.id}'),
    ),
    children: [
      MoneyText(
        carrySentence(context, data, leftover, ref.watch(moneyFormatProvider)),
        textAlign: TextAlign.center,
        style: styles.body.copyWith(fontWeight: FontWeight.w600),
      ),
      Text(
        texts.balanceDecideFirst,
        textAlign: TextAlign.center,
        style: styles.bodySoft,
      ),
    ],
  );
}
