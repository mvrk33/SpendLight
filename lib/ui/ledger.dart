import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../domain/month_rules.dart';
import '../l10n/app_localizations.dart';
import 'beam.dart';
import 'cards.dart';
import 'icons.dart';
import 'large_text.dart';
import 'money_format.dart';
import 'money_text.dart';
import 'palette.dart';
import 'surfaces.dart';
import 'text_styles.dart';

/// How the month will probably end. [amounts] is the part of [text] that stands
/// out.
typedef Outlook = ({
  String lead,
  String text,
  String amounts,
  VoidCallback onTap,
});

/// What the salary goes to, right below the lamp: fixed, goals and spent, what
/// was lent, and how the month will probably end. For the inside of a hero.
class Ledger extends StatelessWidget {
  const Ledger({
    required this.summary,
    required this.format,
    this.onFixed,
    this.onGoals,
    this.onSpent,
    this.onSetAside,
    this.outlook,
    super.key,
  });

  final MonthSummary summary;
  final MoneyFormat format;
  final VoidCallback? onFixed;
  final VoidCallback? onGoals;
  final VoidCallback? onSpent;

  /// Offered in place of the amount while nothing is set aside for goals.
  final VoidCallback? onSetAside;

  /// Waits while there is a suggestion, so that a page says one thing at a time.
  final Outlook? outlook;

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final isLarge = hasLargeText(context);
    final offersGoals = summary.goals == 0 && onSetAside != null;
    final fixed = _Part(
      part: BeamPart.fixed,
      name: texts.partFixed,
      amount: format(summary.fixed),
      onTap: onFixed,
    );
    final goals = _Part(
      part: BeamPart.goals,
      name: offersGoals ? texts.beamGoals(format(0)) : texts.goalsTitle,
      amount: offersGoals ? texts.setAsideNow : format(summary.goals),
      isLink: offersGoals,
      onTap: offersGoals ? onSetAside : onGoals,
    );
    final spent = _Part(
      part: BeamPart.spent,
      name: texts.partSpent,
      amount: format(summary.spent),
      longest: 10,
      onTap: onSpent,
    );
    // Hardly any month has it, but without it the others would not add up.
    final lent = summary.lent == 0
        ? null
        : _LentRow(amount: format(summary.lent));
    return SurfaceCard(
      isLit: true,
      radius: Radii.tile,
      padding: const EdgeInsets.symmetric(horizontal: 1),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (isLarge)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Column(children: [fixed, spent, goals]),
            )
          else
            SizedBox(
              // The thin line of the card belongs to it.
              height:
                  (outlook == null && lent == null ? 24 : 23) +
                  math.max(MediaQuery.textScalerOf(context).scale(38), 38),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(flex: 100, child: fixed),
                  const _Line(),
                  Expanded(flex: 102, child: goals),
                  const _Line(),
                  Expanded(flex: 116, child: spent),
                ],
              ),
            ),
          if (lent case final lent?) ...[const _Rule(), lent],
          if (outlook case final outlook?) ...[
            const _Rule(),
            _OutlookRow(outlook),
          ],
        ],
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line();

  @override
  Widget build(BuildContext context) => Center(
    child: ColoredBox(
      color: Palette.of(context).line,
      child: const SizedBox(width: 1, height: 40),
    ),
  );
}

/// Between two rows.
class _Rule extends StatelessWidget {
  const _Rule();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 15),
    child: ColoredBox(
      color: Palette.of(context).line,
      child: const SizedBox(height: 1),
    ),
  );
}

/// What was lent, less what was borrowed. Below zero when more came in.
class _LentRow extends StatelessWidget {
  const _LentRow({required this.amount});

  final String amount;

  @override
  Widget build(BuildContext context) {
    final styles = TextStyles.of(context);
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(15, 9, 15, 10),
        // A long amount goes below its name.
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 12,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              spacing: hasLargeText(context) ? 10 : 7,
              children: [
                const PartKey(BeamPart.lent),
                Flexible(
                  child: MoneyText(
                    Texts.of(context).lineLent,
                    style: styles.sectionNote.copyWith(
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ),
              ],
            ),
            MoneyText(amount, style: styles.rowMoneySmall),
          ],
        ),
      ),
    );
  }
}

class _Part extends StatelessWidget {
  const _Part({
    required this.part,
    required this.name,
    required this.amount,
    required this.onTap,
    this.isLink = false,
    this.longest = 8,
  });

  final BeamPart part;
  final String name;
  final String amount;

  /// [amount] is what a tap does.
  final bool isLink;

  /// More characters than this get a smaller size.
  final int longest;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final styles = TextStyles.of(context);
    final isLarge = hasLargeText(context);
    final label = Row(
      mainAxisSize: MainAxisSize.min,
      spacing: isLarge ? 10 : 7,
      children: [
        PartKey(part),
        Flexible(
          child: MoneyText(
            name,
            style: styles.sectionNote.copyWith(fontWeight: FontWeight.w400),
          ),
        ),
      ],
    );
    final value = FittedBox(
      fit: BoxFit.scaleDown,
      alignment: AlignmentDirectional.centerStart,
      child: !isLink
          ? MoneyText(
              amount,
              style: amount.length > longest
                  ? styles.rowMoneySmall
                  : styles.rowMoney,
            )
          : Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 1,
              children: [
                Text(
                  amount,
                  // Words in the place of an amount.
                  style: styles
                      .sized(styles.rowMoney, 17, line: 21)
                      .stretched(102)
                      .copyWith(color: Palette.of(context).savingInk),
                ),
                if (!isLarge)
                  LineIcon(
                    AppIcon.next,
                    size: 17,
                    stroke: 2.2,
                    color: Palette.of(context).savingInk,
                  ),
              ],
            ),
    );
    return MergeSemantics(
      child: Semantics(
        button: onTap != null,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(Radii.tile),
          child: isLarge
              ? ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 48),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    // A long amount goes below its name.
                    child: SizedBox(
                      width: double.infinity,
                      child: Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        runAlignment: WrapAlignment.center,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 12,
                        children: [label, value],
                      ),
                    ),
                  ),
                )
              : Padding(
                  padding: EdgeInsetsDirectional.only(
                    // Small phones need the room for the amounts.
                    start: MediaQuery.widthOf(context) < 350 ? 9 : 15,
                    end: MediaQuery.widthOf(context) < 350 ? 4 : 8,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 1,
                    children: [
                      FittedBox(fit: BoxFit.scaleDown, child: label),
                      value,
                    ],
                  ),
                ),
        ),
      ),
    );
  }
}

class _OutlookRow extends StatelessWidget {
  const _OutlookRow(this.outlook);

  final Outlook outlook;

  @override
  Widget build(BuildContext context) {
    final style = TextStyles.of(context).sectionNote
        .copyWith(fontWeight: FontWeight.w400);
    return MergeSemantics(
      child: Semantics(
        button: true,
        child: InkWell(
          onTap: outlook.onTap,
          borderRadius: const BorderRadius.vertical(
            bottom: Radius.circular(Radii.tile),
          ),
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(15, 9, 15, 11),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(outlook.lead, style: style),
                      MoneyText(
                        outlook.text,
                        strong: [outlook.amounts],
                        style: style,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                LineIcon(AppIcon.next, size: 18, color: style.color),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
