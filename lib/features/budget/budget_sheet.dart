import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/stores/ledger_store.dart';
import '../../domain/calendar.dart';
import '../../domain/goal_plan.dart';
import '../../domain/live_spending.dart';
import '../../domain/models.dart';
import '../../l10n/app_localizations.dart';
import '../../state/goals.dart';
import '../../state/live_spending.dart';
import '../../state/providers.dart';
import '../../ui/amount_field.dart';
import '../../ui/buttons.dart';
import '../../ui/cards.dart';
import '../../ui/chip_label.dart';
import '../../ui/drawing.dart';
import '../../ui/icons.dart';
import '../../ui/large_text.dart';
import '../../ui/list_row.dart';
import '../../ui/money_text.dart';
import '../../ui/money_tint.dart';
import '../../ui/palette.dart';
import '../../ui/sheet.dart';
import '../../ui/text_styles.dart';
import '../../ui/balanced_text.dart';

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
    String text(int? amount) => amount == null ? '' : format.plain(amount);
    setState(() {
      _needs.text = text(needs);
      _wants.text = text(wants);
      _savings.text = text(savings);
    });
  }

  Future<void> _save(MonthData data) async {
    final store = ref.read(goalStoreProvider);
    await ref
        .read(settingsStoreProvider)
        .setCurrency(ref.read(moneyFormatProvider).currency);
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
    final styles = TextStyles.of(context);
    final format = ref.watch(moneyFormatProvider);
    final today = ref.watch(todayProvider);
    final data = ref.watch(monthDataProvider(_period)).value;
    if (data == null) return const SizedBox(height: 200);
    if (!_isFilled) {
      _isFilled = true;
      String text(int? amount) => amount == null ? '' : format.plain(amount);
      _needs.text = text(data.limits['need']);
      _wants.text = text(data.limits['want']);
      _savings.text = text(data.goalAmount);
    }
    // A share of the salary next to its amount would give the salary away.
    final salary = format.isHidden ? 0 : data.salary ?? 0;
    // Only a finished month says something about a whole month.
    final before = data.previous?.summary(today);
    final fixedNeeds = [
      for (final item in data.input().fixed)
        if (item.bucket == Bucket.need) item.charge,
    ].fold(0, (a, b) => a + b);
    final needs = _read(_needs);

    final amounts = [
      (MoneyTint.need, texts.needs, _needs),
      (MoneyTint.want, texts.wants, _wants),
      (MoneyTint.saving, texts.savings, _savings),
    ];

    return Form(
      key: _form,
      child: SheetBody(
        title: texts.budgetSet,
        problem: saveError,
        button: MainButton(
          texts.save,
          onPressed: isSaving
              ? null
              : () {
                  if (isComplete(_form)) {
                    saveOnce(() => _save(data));
                  }
                },
        ),
        children: [
          // Another kind of limit, before anything is typed. Not on an iPhone.
          if (ref.watch(liveSpendingProvider) != null)
            GroupedList(
              margin: EdgeInsets.zero,
              children: [
                ListRow(
                  leading: const IconTile(AppIcon.bag, tint: MoneyTint.want),
                  title: texts.liveShopping,
                  details: ref.watch(liveChoiceProvider).value is LiveShopping
                      ? texts.liveOnHint
                      : texts.liveShoppingHint,
                  trailing: const RowArrow(),
                  onTap: () => context.pushReplacement('/live/shopping'),
                ),
              ],
            ),
          Balanced(child: Text(texts.budgetBody, style: styles.bodySoft)),
          Wrap(
            spacing: 8,
            runSpacing: hasLargeText(context) ? 8 : 0,
            children: [
              if (before != null && data.previous!.salary != null)
                ActionChip(
                  label: ChipLabel(texts.budgetFromMine),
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
                label: ChipLabel(texts.budgetNoLimits),
                onPressed: () => _fill(savings: data.goalAmount),
              ),
            ],
          ),
          if (salary > 0)
            _Split(
              salary: salary,
              parts: [
                for (final (tint, _, field) in amounts)
                  (tint, _read(field) ?? 0),
              ],
            ),
          for (final (_, name, field) in amounts)
            AmountField(
              controller: field,
              format: format,
              label: name,
              isOptional: true,
              helper: salary > 0 && (_read(field) ?? 0) > 0
                  ? texts.percentOfPay((_read(field)! * 100 / salary).round())
                  : null,
              onChanged: (_) => setState(() {}),
            ),
          if (needs != null && needs < fixedNeeds)
            Balanced(
              child: MoneyText(
                texts.budgetNeedsLow(format(fixedNeeds)),
                strong: [format(fixedNeeds)],
                style: styles.body,
              ),
            ),
          Balanced(
            child: Text(texts.budgetSavingsNote, style: styles.rowDetail),
          ),
        ],
      ),
    );
  }
}

/// The three amounts as parts of the salary. The fields below say it in words.
class _Split extends StatelessWidget {
  const _Split({required this.salary, required this.parts});

  final int salary;
  final List<(MoneyTint, int)> parts;

  @override
  Widget build(BuildContext context) {
    final palette = Palette.of(context);
    var rest = salary;
    final shown = <(Color, int)>[];
    for (final (tint, amount) in parts) {
      final part = amount.clamp(0, rest);
      rest -= part;
      if (part > 0) shown.add((tint.shape(palette), part));
    }
    if (rest > 0) shown.add((palette.track, rest));
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: ClipRRect(
        borderRadius: const BorderRadius.all(Radius.circular(7)),
        child: SizedBox(
          height: 14,
          child: LayoutBuilder(
            builder: (context, box) {
              const gap = 3.0;
              final widths = sizesFor(
                box.maxWidth - gap * (shown.length - 1),
                [for (final (_, part) in shown) part],
                [for (final _ in shown) 6],
              );
              return Row(
                spacing: gap,
                children: [
                  for (final (index, (color, _)) in shown.indexed)
                    ColoredBox(
                      color: color,
                      child: SizedBox(width: widths[index], height: 14),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
