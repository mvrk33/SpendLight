import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/stores/ledger_store.dart';
import '../../l10n/app_localizations.dart';
import '../../state/pay_bill.dart';
import '../../state/providers.dart';
import '../../ui/amount_field.dart';
import '../../ui/buttons.dart';
import '../../ui/choice_field.dart';
import '../../ui/dates.dart';
import '../../ui/money_format.dart';
import '../../ui/sheet.dart';
import '../../ui/text_styles.dart';
import 'sheet_parts.dart';

class SalarySheet extends ConsumerStatefulWidget {
  const SalarySheet({required this.data, super.key});

  final MonthData data;

  @override
  ConsumerState<SalarySheet> createState() => _SalarySheetState();
}

class _SalarySheetState extends ConsumerState<SalarySheet> with SavesOnce {
  final _form = GlobalKey<FormState>();
  final _amount = TextEditingController();
  late final _period = widget.data.period;
  late final int? _before = widget.data.salary;
  late var _onlyThisMonth = widget.data.salaryIsForThisMonthOnly;

  @override
  void initState() {
    super.initState();
    if (_before case final amount?) {
      _amount.text = ref.read(moneyFormatProvider).plain(amount);
    }
  }

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  /// More than before, after a balance check, can be a raise or only a mistake put
  /// right.
  void _askAndSave() {
    final data = widget.data;
    final amount = ref.read(moneyFormatProvider).parse(_amount.text)!;
    if (!isRaiseAsked(data, amount)) {
      saveOnce(() => _save(isRaise: false));
      return;
    }
    // Before the check it was seen already.
    askAndSave(
      () => whenRaised(context, data),
      (at) => _save(isRaise: at == null),
    );
  }

  Future<void> _save({required bool isRaise}) async {
    final format = ref.read(moneyFormatProvider);
    // Kept from now on, so a phone set to another region later does not
    // relabel the amounts.
    await ref.read(settingsStoreProvider).setCurrency(format.currency);
    if (isRaise) {
      final today = ref.read(todayProvider);
      await ref
          .read(ledgerStoreProvider)
          .raiseSalary(
            format.parse(_amount.text)!,
            before: _before!,
            period: _period,
            day: _period.contains(today) ? today : _period.lastDay,
            calendar: await ref.read(settingsStoreProvider).calendar(),
            onlyThisMonth: _onlyThisMonth,
          );
      return;
    }
    await ref
        .read(ledgerStoreProvider)
        .setSalary(
          format.parse(_amount.text)!,
          period: _period,
          onlyThisMonth: _onlyThisMonth,
        );
  }

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final styles = TextStyles.of(context);
    final format = ref.watch(moneyFormatProvider);
    // What was typed stays, with the marks that belong to the new currency.
    ref.listen(moneyFormatProvider, (before, now) {
      if (before == null) return;
      final typed = now.retyped(_amount.text, before);
      if (typed != _amount.text) _amount.text = typed;
    });
    final locked = ref.watch(hasAmountsProvider).value ?? true;
    final month = monthName(context, _period);

    return Form(
      key: _form,
      child: SheetBody(
        title: texts.salaryTitle,
        problem: saveError,
        button: MainButton(
          texts.save,
          onPressed: isSaving
              ? null
              : () {
                  if (isComplete(_form)) _askAndSave();
                },
        ),
        children: [
          AmountField(
            controller: _amount,
            format: format,
            label: texts.salaryLabel,
            isMain: true,
            autofocus: true,
          ),
          if (!locked)
            ChoiceField<String>(
              label: texts.currency,
              helper: texts.currencyLocked,
              chosen: format.currency,
              choices: [
                for (final code in {...currencies, format.currency})
                  (code, Text(code)),
              ],
              onChanged: ref.read(settingsStoreProvider).setCurrency,
            ),
          if (_before != null)
            RadioGroup<bool>(
              groupValue: _onlyThisMonth,
              onChanged: (value) => setState(() => _onlyThisMonth = value!),
              child: SheetGroup(
                children: [
                  for (final (value, text) in [
                    (false, texts.fromThisMonth(month)),
                    (true, texts.onlyThisMonth(month)),
                  ])
                    RadioListTile(
                      value: value,
                      contentPadding: const EdgeInsetsDirectional.only(
                        start: 4,
                        end: 16,
                      ),
                      horizontalTitleGap: 4,
                      title: Text(text, style: styles.settingTitle),
                    ),
                ],
              ),
            ),
          if (locked)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                texts.twoSentences(
                  '${texts.currency}: ${format.currency}',
                  texts.currencyLocked,
                ),
                style: styles.rowDetail,
              ),
            ),
        ],
      ),
    );
  }
}
