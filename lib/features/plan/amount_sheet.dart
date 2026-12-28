import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/calendar.dart';
import '../../l10n/app_localizations.dart';
import '../../state/goals.dart';
import '../../state/providers.dart';
import '../../ui/amount_field.dart';
import '../../ui/buttons.dart';
import '../../ui/large_text.dart';
import '../../ui/money_text.dart';
import '../../ui/palette.dart';
import '../../ui/sheet.dart';
import '../../ui/surfaces.dart';
import '../../ui/text_styles.dart';
import '../../ui/balanced_text.dart';

/// How much goes to goals each month.
class GoalAmountSheet extends ConsumerStatefulWidget {
  const GoalAmountSheet({super.key});

  @override
  ConsumerState<GoalAmountSheet> createState() => _GoalAmountSheetState();
}

class _GoalAmountSheetState extends ConsumerState<GoalAmountSheet>
    with SavesOnce {
  final _form = GlobalKey<FormState>();
  final _amount = TextEditingController();
  late final Period _period = ref.read(currentPeriodProvider);
  var _isFilled = false;

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final format = ref.read(moneyFormatProvider);
    await ref.read(settingsStoreProvider).setCurrency(format.currency);
    await ref
        .read(goalStoreProvider)
        .setMonthlyAmount(format.parse(_amount.text)!, period: _period);
  }

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final styles = TextStyles.of(context);
    final format = ref.watch(moneyFormatProvider);
    final data = ref.watch(monthDataProvider(_period)).value;
    if (data == null) return const SizedBox(height: 200);
    if (!_isFilled) {
      _isFilled = true;
      if (data.goalAmount case final amount?) {
        _amount.text = format.plain(amount);
      }
    }
    final summary = data.summary(ref.watch(todayProvider));
    final needed =
        ref
            .watch(goalPlanProvider(_period))
            ?.shares
            .fold(0, (sum, share) => sum + share.needed) ??
        0;
    // A share of what is left after bills is fair at any income. A share of
    // the whole pay is not.
    final spare = max(summary.moneyIn - summary.fixed, 0);
    int part(int percent) {
      final whole = spare * percent ~/ 100;
      final step = pow(10, format.exponent).toInt() * 100;
      return whole >= step ? whole - whole % step : whole;
    }

    final chosen = _amount.text.trim().isEmpty
        ? null
        : format.parse(_amount.text);
    void choose(int amount) =>
        setState(() => _amount.text = format.plain(amount));
    final paces = [
      if (spare > 0)
        for (final (name, percent) in [
          (texts.paceGentle, 10),
          (texts.paceSteady, 20),
          (texts.paceStrong, 35),
        ])
          _Pace(
            name: name,
            amount: format(part(percent)),
            isChosen: part(percent) == chosen,
            onTap: () => choose(part(percent)),
          ),
    ];

    return Form(
      key: _form,
      child: SheetBody(
        title: texts.goalsAmountTitle,
        button: MainButton(
          texts.save,
          onPressed: isSaving
              ? null
              : () {
                  if (_form.currentState!.validate()) saveOnce(_save);
                },
        ),
        children: [
          Balanced(child: Text(texts.goalsAmountBody, style: styles.bodySoft)),
          AmountField(
            controller: _amount,
            format: format,
            label: texts.goalsAmountLabel,
            isMain: true,
            autofocus: true,
            onChanged: (_) => setState(() {}),
          ),
          if (needed > 0)
            _Pace(
              name: texts.paceNeeded,
              amount: format(needed),
              isChosen: needed == chosen,
              isWide: true,
              onTap: () => choose(needed),
            ),
          if (paces.isNotEmpty)
            hasLargeText(context)
                ? Column(spacing: 8, children: paces)
                : Row(
                    spacing: 8,
                    children: [for (final pace in paces) Expanded(child: pace)],
                  ),
          if (spare > 0)
            Balanced(child: Text(texts.paceNote, style: styles.rowDetail)),
          saveError,
        ],
      ),
    );
  }
}

/// An amount to choose with one tap. Three of them stand beside each other, and
/// a wide one has a line of its own.
class _Pace extends StatelessWidget {
  const _Pace({
    required this.name,
    required this.amount,
    required this.isChosen,
    required this.onTap,
    this.isWide = false,
  });

  final String name;
  final String amount;
  final bool isChosen;
  final bool isWide;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = Palette.of(context);
    final styles = TextStyles.of(context);
    final ink = isChosen ? palette.onChosen : palette.ink;
    final words = Text(
      name,
      style: styles.rowDetail.copyWith(
        color: isChosen ? palette.onChosen : palette.muted,
      ),
    );
    final money = MoneyText(
      amount,
      style: styles.fieldMoney.copyWith(color: ink),
    );
    final corners = BorderRadius.circular(Radii.key);
    return MergeSemantics(
      child: Semantics(
        button: true,
        selected: isChosen,
        child: Material(
          color: isChosen ? palette.chosen : palette.field,
          borderRadius: corners,
          child: InkWell(
            onTap: onTap,
            borderRadius: corners,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minHeight: 48,
                minWidth: double.infinity,
              ),
              child: Container(
                alignment: Alignment.center,
                padding: EdgeInsets.symmetric(
                  horizontal: isWide || hasLargeText(context) ? 16 : 8,
                  vertical: 10,
                ),
                child: isWide || hasLargeText(context)
                    ? SizedBox(
                        width: double.infinity,
                        child: Wrap(
                          alignment: WrapAlignment.spaceBetween,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 12,
                          children: [words, money],
                        ),
                      )
                    : Column(
                        children: [
                          words,
                          const SizedBox(height: 2),
                          FittedBox(fit: BoxFit.scaleDown, child: money),
                        ],
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
