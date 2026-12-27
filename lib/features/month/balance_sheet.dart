import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/stores/ledger_store.dart';
import '../../domain/calendar.dart';
import '../../domain/models.dart';
import '../../l10n/app_localizations.dart';
import '../../state/providers.dart';
import '../../ui/amount_field.dart';
import '../../ui/dates.dart';
import '../../ui/sheet.dart';
import 'carry_sheet.dart';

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

  @override
  void dispose() {
    _inHand.dispose();
    super.dispose();
  }

  Future<void> _save(int inHand) async {
    final texts = Texts.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final store = ref.read(ledgerStoreProvider);
    final undo = await store.checkBalance(
      period: _period,
      day: _today,
      inHand: inHand,
      alsoPaid: _paid,
      salaryArrived: _salaryArrived,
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
    final styles = Theme.of(context).textTheme;
    final format = ref.watch(moneyFormatProvider);
    final data = ref.watch(monthDataProvider(_period)).value;
    if (data == null) return const SizedBox(height: 200);

    final leftover = data.undecidedCarry(_today);
    if (leftover != null) return _decideFirst(texts, styles, data, leftover);

    // Bills that may have been paid without being ticked.
    final open = [
      for (final item in data.fixed)
        if (item.status == FixedStatus.open &&
            (item.dueDate == null || item.dueDate! <= _today))
          item,
    ];
    final inHand = format.parse(_inHand.text);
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
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            SheetTitle(texts.balanceTitle),
            Text(texts.balanceBody, style: styles.bodyMedium),
            if (data.salary != null && data.salaryState != SalaryState.received)
              CheckboxListTile(
                value: _salaryArrived,
                onChanged: (value) => setState(() => _salaryArrived = value!),
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                title: Text(texts.balanceSalary, style: styles.bodyLarge),
              ),
            if (open.isNotEmpty) ...[
              Text(texts.balanceBills, style: styles.titleMedium),
              for (final item in open)
                CheckboxListTile(
                  value: _paid.contains(item.id),
                  onChanged: (value) => setState(
                    () => value! ? _paid.add(item.id) : _paid.remove(item.id),
                  ),
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  title: Text(item.name, style: styles.bodyLarge),
                  subtitle: item.dueDate == null
                      ? null
                      : Text(
                          texts.dueOn(shortDate(context, item.dueDate!)),
                          style: styles.labelMedium,
                        ),
                  secondary: Text(
                    format(item.planned),
                    style: styles.bodyLarge,
                  ),
                ),
            ],
            AmountField(
              controller: _inHand,
              format: format,
              label: '${texts.balanceInHand} (${format.currency})',
              onChanged: (_) => setState(() {}),
            ),
            if (gap != null)
              Text(
                gap > 0
                    ? texts.balanceMissing(format(gap))
                    : gap < 0
                    ? texts.balanceExtra(format(-gap))
                    : texts.balanceExact,
                style: styles.bodyLarge,
              ),
            saveError,
            FilledButton(
              onPressed: isSaving
                  ? null
                  : () {
                      if (_form.currentState!.validate()) {
                        saveOnce(() => _save(format.parse(_inHand.text)!));
                      }
                    },
              child: Text(texts.save),
            ),
            if (data.check != null)
              TextButton(
                onPressed: isSaving ? null : () => saveOnce(_remove),
                child: Text(texts.balanceRemove),
              ),
          ],
        ),
      ),
    );
  }

  /// Money left from last month is also in hand, so it has to be settled before
  /// anything can be compared.
  Widget _decideFirst(
    Texts texts,
    TextTheme styles,
    MonthData data,
    int leftover,
  ) => SingleChildScrollView(
    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        SheetTitle(texts.balanceTitle),
        Text(
          carrySentence(
            context,
            data,
            leftover,
            ref.watch(moneyFormatProvider),
          ),
          style: styles.bodyLarge,
        ),
        Text(texts.balanceDecideFirst, style: styles.bodyMedium),
        FilledButton(
          onPressed: () => context.push('/carry'),
          child: Text(texts.decide),
        ),
      ],
    ),
  );
}
