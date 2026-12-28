import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/stores/loan_store.dart';
import '../../domain/goal_steps.dart';
import '../../domain/loan_plan.dart';
import '../../l10n/app_localizations.dart';
import '../../state/providers.dart';
import '../../ui/amount_field.dart';
import '../../ui/balanced_text.dart';
import '../../ui/cards.dart';
import '../../ui/charts/loan_curve.dart';
import '../../ui/dates.dart';
import '../../ui/money_format.dart';
import '../../ui/money_text.dart';
import '../../ui/pill_choice.dart';
import '../../ui/section_header.dart';
import '../../ui/text_styles.dart';

/// Tries out what an extra payment would change. It saves nothing.
class LoanWhatIf extends ConsumerStatefulWidget {
  const LoanWhatIf({required this.view, super.key});

  final LoanView view;

  @override
  ConsumerState<LoanWhatIf> createState() => _LoanWhatIfState();
}

class _LoanWhatIfState extends ConsumerState<LoanWhatIf> {
  final _amount = TextEditingController();
  var _rhythm = ExtraRhythm.once;
  var _use = ExtraUse.sooner;

  /// Until then an example stands there.
  var _isTyped = false;

  @override
  void initState() {
    super.initState();
    _fill();
  }

  /// Starts with an amount that shows what this is for: one more EMI, or a round
  /// part of it every month.
  void _fill() {
    if (_isTyped) return;
    final format = ref.read(moneyFormatProvider);
    // It would tell how much the EMI is.
    if (format.isHidden) return;
    final payment = widget.view.loan.payment;
    final start = switch (_rhythm) {
      ExtraRhythm.once => payment,
      ExtraRhythm.monthly => nextPace(
        null,
        up: true,
        // It takes a twelfth of this.
        missing: payment * 12 ~/ 5,
        unit: format.wholeUnit,
      ),
    };
    _amount.text = start == null ? '' : format.plain(start);
  }

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final styles = TextStyles.of(context);
    final format = ref.watch(moneyFormatProvider);
    final view = widget.view;
    final today = ref.watch(todayProvider);
    final now = view.schedule(today);
    final extra = format.parse(_amount.text) ?? 0;
    final effect = extra <= 0
        ? null
        : ExtraEffect.of(
            balance: view.balance,
            rate: view.loan.rate,
            payment: view.loan.payment,
            first: view.nextPayment(today),
            dueDay: view.dueDay,
            extra: extra,
            rhythm: _rhythm,
            // Without an end there is none to keep.
            use: now.hasEnd ? _use : ExtraUse.sooner,
          );

    return Section(
      header: SectionHeader(title: texts.loanWhatIf),
      child: SurfaceCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            PillChoice(
              choices: [
                (ExtraRhythm.once, texts.loanOnce),
                (ExtraRhythm.monthly, texts.loanMonthly),
              ],
              chosen: _rhythm,
              onChanged: (rhythm) => setState(() {
                _rhythm = rhythm;
                _fill();
              }),
            ),
            AmountField(
              controller: _amount,
              format: format,
              label: texts.loanExtraAmount,
              isOptional: true,
              // Clear of the button at the bottom of the page.
              scrollPadding: const EdgeInsets.fromLTRB(20, 20, 20, 120),
              onChanged: (_) => setState(() => _isTyped = true),
            ),
            if (now.hasEnd)
              PillChoice(
                choices: [
                  (ExtraUse.sooner, texts.loanSooner),
                  (ExtraUse.smaller, texts.loanSmaller),
                ],
                chosen: _use,
                onChanged: (use) => setState(() => _use = use),
              ),
            if (effect != null) ...[
              if (effect.before.hasEnd &&
                  effect.after.hasEnd &&
                  !format.isHidden)
                LoanCurve(
                  plan: effect.before,
                  tried: effect.after,
                  format: format,
                ),
              Semantics(
                container: true,
                liveRegion: true,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 3,
                  children: [
                    for (final (index, line) in _results(
                      context,
                      effect,
                      format,
                    ).indexed)
                      MoneyText(
                        line,
                        style: index == 0 ? styles.rowTitle : styles.bodySoft,
                      ),
                  ],
                ),
              ),
            ],
            Balanced(
              child: Text(
                '${texts.loanWhatIfHint} ${texts.loanWhatIfBank}',
                style: styles.rowDetail,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// The most important one first.
  List<String> _results(
    BuildContext context,
    ExtraEffect effect,
    MoneyFormat format,
  ) {
    final texts = Texts.of(context);
    final ExtraEffect(:after, :monthsSaved, :interestSaved, :payment) = effect;
    final last = after.last;
    if (!after.hasEnd) {
      return [
        after.end == LoanEnd.never ? texts.loanNeverEnds : texts.loanTooFar,
      ];
    }
    final month = last == null
        ? null
        : monthOfYear(context, last.year, last.month);
    final end = switch ((month, monthsSaved)) {
      (null, _) => texts.loanAllPaid,
      (final month?, null) => texts.loanEndsAbout(month),
      (final month?, final saved?) when saved > 0 => texts.loanSavedMonths(
        saved,
        month,
      ),
      (final month?, _) => texts.loanSavedNoMonths(month),
    };
    final isSmaller = _use == ExtraUse.smaller && payment > 0;
    return [
      if (isSmaller && payment < widget.view.loan.payment)
        _rhythm == ExtraRhythm.once
            ? texts.loanSmallerEmi(format(payment))
            : texts.loanSmallerEmis(format(payment)),
      end,
      if (interestSaved != null)
        interestSaved > 0
            ? texts.loanSavedInterest(format.roughly(interestSaved))
            : texts.loanSavedNoInterest,
    ];
  }
}
