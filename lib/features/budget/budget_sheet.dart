import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/stores/ledger_store.dart';
import '../../domain/calendar.dart';
import '../../domain/goal_plan.dart';
import '../../domain/models.dart';
import '../../l10n/app_localizations.dart';
import '../../state/goals.dart';
import '../../state/providers.dart';
import '../../ui/amount_field.dart';
import '../../ui/sheet.dart';

/// Limits for needs and wants, and the amount to save. They never change what
/// is left to spend.
class BudgetSheet extends ConsumerStatefulWidget {
  const BudgetSheet({super.key});

  @override
  ConsumerState<BudgetSheet> createState() => _BudgetSheetState();
}

class _BudgetSheetState extends ConsumerState<BudgetSheet> with SavesOnce {
  final _form = GlobalKey<FormState>();
  final _needs = TextEditingController();
  final _wants = TextEditingController();
  final _savings = TextEditingController();
  late final Period _period = ref.read(currentPeriodProvider);
  var _isFilled = false;

  @override
  void dispose() {
    _needs.dispose();
    _wants.dispose();
    _savings.dispose();
    super.dispose();
  }

  int? _read(TextEditingController field) => field.text.trim().isEmpty
      ? null
      : ref.read(moneyFormatProvider).parse(field.text);

  void _fill({int? needs, int? wants, int? savings}) {
    final format = ref.read(moneyFormatProvider);
    String text(int? amount) => amount == null ? '' : format.editable(amount);
    setState(() {
      _needs.text = text(needs);
      _wants.text = text(wants);
      _savings.text = text(savings);
    });
  }

  Future<void> _save(MonthData data) async {
    final store = ref.read(goalStoreProvider);
    await store.setLimits({
      for (final (subject, field) in [('need', _needs), ('want', _wants)])
        if (_read(field) != data.limits[subject]) subject: _read(field),
    }, period: _period);
    final savings = _read(_savings);
    if (savings != data.goalAmount) {
      await store.setMonthlyAmount(savings ?? 0, period: _period);
    }
  }

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final styles = Theme.of(context).textTheme;
    final format = ref.watch(moneyFormatProvider);
    final today = ref.watch(todayProvider);
    final data = ref.watch(monthDataProvider(_period)).value;
    if (data == null) return const SizedBox(height: 200);
    if (!_isFilled) {
      _isFilled = true;
      String text(int? amount) => amount == null ? '' : format.editable(amount);
      _needs.text = text(data.limits['need']);
      _wants.text = text(data.limits['want']);
      _savings.text = text(data.goalAmount);
    }
    final salary = data.salary ?? 0;
    // Only a finished month says something about a whole month.
    final before = data.previous?.summary(today);
    final fixedNeeds = [
      for (final item in data.input().fixed)
        if (item.bucket == Bucket.need) item.charge,
    ].fold(0, (a, b) => a + b);
    final needs = _read(_needs);

    return Form(
      key: _form,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            SheetTitle(texts.budgetSet),
            Text(texts.budgetBody, style: styles.bodyMedium),
            Wrap(
              spacing: 8,
              children: [
                if (before != null && data.previous!.salary != null)
                  ActionChip(
                    label: Text(texts.budgetFromMine),
                    onPressed: () => _fill(
                      needs: before.needs < 0 ? 0 : before.needs,
                      wants: before.wants < 0 ? 0 : before.wants,
                      savings:
                          data.goalAmount ??
                          (before.savings < 0 ? 0 : before.savings),
                    ),
                  ),
                if (salary > 0)
                  ActionChip(
                    label: const Text('50/30/20'),
                    onPressed: () {
                      final split = splitIncome(
                        salary,
                        needs: 50,
                        wants: 30,
                        savings: 20,
                      );
                      _fill(
                        needs: split.needs,
                        wants: split.wants,
                        savings: split.savings,
                      );
                    },
                  ),
                ActionChip(
                  label: Text(texts.budgetNoLimits),
                  onPressed: () => _fill(savings: data.goalAmount),
                ),
              ],
            ),
            for (final (field, name) in [
              (_needs, texts.needs),
              (_wants, texts.wants),
              (_savings, texts.savings),
            ])
              AmountField(
                controller: field,
                format: format,
                label: '$name (${format.currency})',
                isOptional: true,
                helper: salary > 0 && (_read(field) ?? 0) > 0
                    ? texts.percentOfPay((_read(field)! * 100 / salary).round())
                    : null,
                onChanged: (_) => setState(() {}),
              ),
            if (needs != null && needs < fixedNeeds)
              Text(
                texts.budgetNeedsLow(format(fixedNeeds)),
                style: styles.bodyLarge,
              ),
            Text(texts.budgetSavingsNote, style: styles.bodyMedium),
            saveError,
            FilledButton(
              onPressed: isSaving
                  ? null
                  : () {
                      if (_form.currentState!.validate()) {
                        saveOnce(() => _save(data));
                      }
                    },
              child: Text(texts.save),
            ),
          ],
        ),
      ),
    );
  }
}
