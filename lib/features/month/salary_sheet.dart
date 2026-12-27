import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../state/providers.dart';
import '../../ui/amount_field.dart';
import '../../ui/dates.dart';
import '../../ui/money_format.dart';
import '../../ui/sheet.dart';

class SalarySheet extends ConsumerStatefulWidget {
  const SalarySheet({super.key});

  @override
  ConsumerState<SalarySheet> createState() => _SalarySheetState();
}

class _SalarySheetState extends ConsumerState<SalarySheet> with SavesOnce {
  final _form = GlobalKey<FormState>();
  final _amount = TextEditingController();
  // The month this was opened for, also if midnight passes meanwhile.
  late final _data = ref.read(shownMonthProvider).value;
  late final _period = ref.read(shownPeriodProvider);
  late final int? _before = _data?.salary;
  late var _onlyThisMonth = _data?.salaryIsForThisMonthOnly ?? false;

  @override
  void initState() {
    super.initState();
    if (_before case final amount?) {
      _amount.text = ref.read(moneyFormatProvider).editable(amount);
    }
  }

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final format = ref.read(moneyFormatProvider);
    // Kept from now on, so a phone set to another region later does not
    // relabel the amounts.
    await ref.read(settingsStoreProvider).setCurrency(format.currency);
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
    final styles = Theme.of(context).textTheme;
    final format = ref.watch(moneyFormatProvider);
    final locked = ref.watch(hasAmountsProvider).value ?? true;
    final month = monthName(context, _period);

    return Form(
      key: _form,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SheetTitle(texts.salaryTitle),
            const SizedBox(height: 8),
            AmountField(
              controller: _amount,
              format: format,
              label: '${texts.salaryLabel} (${format.currency})',
              autofocus: true,
            ),
            const SizedBox(height: 16),
            if (!locked)
              DropdownButtonFormField<String>(
                initialValue: format.currency,
                isExpanded: true,
                style: Theme.of(context).textTheme.bodyLarge,
                decoration: InputDecoration(
                  labelText: texts.currency,
                  helperText: texts.currencyLocked,
                  helperMaxLines: 3,
                ),
                items: [
                  for (final code in {...currencies, format.currency})
                    DropdownMenuItem(value: code, child: Text(code)),
                ],
                onChanged: (code) =>
                    ref.read(settingsStoreProvider).setCurrency(code!),
              )
            else
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  '${texts.currency}: ${format.currency}',
                  style: styles.bodyLarge,
                ),
                subtitle: Text(texts.currencyLocked, style: styles.labelMedium),
              ),
            if (_before != null)
              RadioGroup<bool>(
                groupValue: _onlyThisMonth,
                onChanged: (value) => setState(() => _onlyThisMonth = value!),
                child: Column(
                  children: [
                    RadioListTile(
                      value: false,
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        texts.fromThisMonth(month),
                        style: styles.bodyLarge,
                      ),
                    ),
                    RadioListTile(
                      value: true,
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        texts.onlyThisMonth(month),
                        style: styles.bodyLarge,
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 16),
            saveError,
            FilledButton(
              onPressed: isSaving
                  ? null
                  : () {
                      if (_form.currentState!.validate()) saveOnce(_save);
                    },
              child: Text(texts.save),
            ),
          ],
        ),
      ),
    );
  }
}
