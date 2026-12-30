import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../domain/calendar.dart';
import '../domain/month_rules.dart';
import '../l10n/app_localizations.dart';
import 'balanced_text.dart';
import 'beam.dart';
import 'big_amount.dart';
import 'icons.dart';
import 'large_text.dart';
import 'money_format.dart';
import 'money_text.dart';
import 'palette.dart';
import 'surfaces.dart';
import 'text_styles.dart';

/// What is left to spend, as the first thing of a page: what it is, the amount,
/// and how much that makes for a day. For the inside of a hero.
class Lamp extends StatelessWidget {
  /// For a month.
  const Lamp({
    required this.summary,
    required this.format,
    required Period this.period,
    required Day this.today,
    this.onTap,
    this.onAddSalary,
    this.onHide,
    this.unlit,
    this.note,
    super.key,
  }) : label = null;

  /// For a month that is being set up, with a bar of what goes where. [label]
  /// says what the amount is, also when it is more than there is.
  const Lamp.plan({
    required this.summary,
    required this.format,
    required String this.label,
    this.onAddSalary,
    super.key,
  }) : period = null,
       today = null,
       onTap = null,
       onHide = null,
       unlit = null,
       note = null;

  final MonthSummary summary;
  final MoneyFormat format;
  final Period? period;
  final Day? today;
  final String? label;

  /// Opens how the amount is made up. From ten lakh that is also the only place
  /// that shows it with decimals.
  final VoidCallback? onTap;

  /// For the button that stands here as long as there is no salary.
  final VoidCallback? onAddSalary;

  /// Hides or shows all amounts of the app.
  final VoidCallback? onHide;

  /// Stands in place of the amounts, as long as nothing true can be said about
  /// what is left.
  final Widget? unlit;

  /// What the amount for a day has taken care of already.
  final String? note;

  /// Of the eye and the wallet, at the end of the first line.
  static const _eye = 48.0;
  static const _wallet = 44.0;
  static const _buttonsEnd = 14.0;
  static const _side = 22.0;

  @override
  Widget build(BuildContext context) =>
      LayoutBuilder(builder: (context, box) => _content(context, box.maxWidth));

  Widget _content(BuildContext context, double width) {
    final texts = Texts.of(context);
    final styles = TextStyles.of(context);
    final number = BigAmount(
      summary.left.abs(),
      format: format,
      style: styles.heroMoney,
      isShort: onTap != null,
    );
    final perDay = switch (perDayIn(texts)) {
      final perDay? => Balanced(
        child: MoneyText(
          perDay.text,
          strong: [perDay.amount],
          style: styles.body.copyWith(fontWeight: FontWeight.w500),
        ),
      ),
      null => null,
    };
    final isWide = MediaQuery.widthOf(context) >= 480 && !hasLargeText(context);
    final whole = perDay == null || isWide ? wholeIn(context) : null;
    final note = perDay == null || this.note == null
        ? null
        : Balanced(
            child: Text(
              this.note!,
              style: styles.sectionNote.copyWith(fontWeight: FontWeight.w400),
            ),
          );
    // The figures reach up to the wallet, which gives way to them. Large words
    // need its place on a small phone.
    final hasWallet =
        (!hasLargeText(context) || MediaQuery.widthOf(context) >= 350) &&
        _side + number.shownWidthIn(context) + 6 <=
            width - _buttonsEnd - _wallet;
    final buttons = _eye + (hasWallet ? _wallet : 0);
    // It wraps before it comes under them.
    final forLabel =
        width - _side - (onHide == null ? _side : _buttonsEnd + buttons);
    final name = labelIn(texts);
    final amount = [
      ConstrainedBox(
        constraints: BoxConstraints(maxWidth: math.max(forLabel, 0)),
        child: Text(
          name,
          style: labelStyle(context),
          textScaler: scalerForWholeWords(
            context,
            name,
            labelStyle(context),
            width: forLabel,
          ),
        ),
      ),
      number,
    ];
    final hasBar = inPlace(CrossAxisAlignment.start) == null;
    final page = Padding(
      padding: const EdgeInsets.symmetric(horizontal: _side),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (inPlace(CrossAxisAlignment.start) case final other?)
            other
          else
            _Pressable(
              onTap: onTap,
              child: SizedBox(
                width: double.infinity,
                child: isWide
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        spacing: 24,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: amount,
                            ),
                          ),
                          Flexible(
                            child: Padding(
                              // Not under the eye and the wallet either.
                              padding: EdgeInsetsDirectional.only(
                                end: onHide == null
                                    ? 0
                                    : _buttonsEnd + buttons - _side + 10,
                                bottom: 8,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [?perDay, ?note, ?whole],
                              ),
                            ),
                          ),
                        ],
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ...amount,
                          if (hasBar) ...[
                            const SizedBox(height: 8),
                            Beam(
                              summary: summary,
                              format: format,
                              hasLegend: false,
                            ),
                          ],
                          if (perDay != null || whole != null)
                            const SizedBox(height: 10),
                          ?perDay,
                          ?note,
                          ?whole,
                        ],
                      ),
              ),
            ),
          if (hasBar && isWide) ...[
            const SizedBox(height: 10),
            Beam(summary: summary, format: format, hasLegend: false),
          ],
        ],
      ),
    );
    if (onHide == null) return page;
    return Stack(
      children: [
        page,
        PositionedDirectional(
          top: 0,
          end: _buttonsEnd,
          child: Row(
            children: [
              IconButton(
                onPressed: onHide,
                icon: LineIcon(
                  format.isHidden ? AppIcon.eyeOff : AppIcon.eye,
                  size: 22,
                ),
                tooltip: format.isHidden
                    ? texts.showAmounts
                    : texts.hideAmounts,
              ),
              if (hasWallet) const IconPicture(AppIcon.wallet, size: _wallet),
            ],
          ),
        ),
      ],
    );
  }
}

/// The sentences around the number.
extension on Lamp {
  /// What stands in place of the amounts, if anything does.
  Widget? inPlace(CrossAxisAlignment alignment) =>
      unlit ??
      (summary.hasSalary
          ? null
          : _NoSalary(onAdd: onAddSalary, alignment: alignment));

  String labelIn(Texts texts) {
    if (label case final label?) return label;
    if (summary.isOver) return texts.overPlan;
    if (summary.daysLeft != null) return texts.leftToSpend;
    return period!.end <= today! ? texts.leftAtEnd : texts.leftPlanned;
  }

  TextStyle labelStyle(BuildContext context) => TextStyles.of(context).label
      .copyWith(color: Palette.of(context).ink, fontWeight: FontWeight.w500);

  /// Null outside the current month, and when nothing is left to divide.
  ({String text, String amount})? perDayIn(Texts texts) {
    final days = summary.daysLeft;
    final perDay = summary.perDay;
    if (label != null || days == null || perDay == null || summary.isOver) {
      return null;
    }
    final amount = format.roughly(perDay);
    return (
      text: days == 1 ? texts.perDayLast : texts.perDay(amount, days),
      amount: amount,
    );
  }

  /// All the money of the month, where nothing is said for each day.
  Widget? wholeIn(BuildContext context) {
    final whole = summary.moneyToUse;
    if (label != null || whole <= 0) return null;
    final texts = Texts.of(context);
    return MoneyText(
      whole == summary.salaryCounted
          ? texts.ofSalary(format(whole))
          : texts.ofMoneyIn(format(whole)),
      style: TextStyles.of(context).sectionNote
          .copyWith(fontWeight: FontWeight.w400),
    );
  }
}

/// One thing to press and one to read out, if it can be pressed at all.
class _Pressable extends StatelessWidget {
  const _Pressable({required this.onTap, required this.child});

  final VoidCallback? onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: onTap == null
        ? child
        : Semantics(
            button: true,
            hint: Texts.of(context).seeBreakdown,
            child: Material(
              type: MaterialType.transparency,
              child: InkWell(
                onTap: onTap,
                borderRadius: BorderRadius.circular(Radii.tile),
                child: child,
              ),
            ),
          ),
  );
}

/// Nothing can be left to spend before there is a salary.
class _NoSalary extends StatelessWidget {
  const _NoSalary({required this.onAdd, required this.alignment});

  final VoidCallback? onAdd;
  final CrossAxisAlignment alignment;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: alignment,
    spacing: 14,
    children: [
      Balanced(
        child: Text(
          Texts.of(context).addSalaryHint,
          textAlign: alignment == CrossAxisAlignment.center
              ? TextAlign.center
              : null,
          style: TextStyles.of(context).body,
        ),
      ),
      if (onAdd != null)
        FilledButton(
          onPressed: onAdd,
          child: Text(Texts.of(context).addSalary),
        ),
    ],
  );
}

/// What is left once the rest of it has scrolled away. For `HeroPage.folded`.
class FoldedLamp extends StatelessWidget {
  const FoldedLamp({required this.summary, required this.format, super.key});

  final MonthSummary summary;
  final MoneyFormat format;

  @override
  Widget build(BuildContext context) {
    if (!summary.hasSalary) return const SizedBox.shrink();
    final texts = Texts.of(context);
    final styles = TextStyles.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 0, 22, 12),
      child: Row(
        spacing: 14,
        children: [
          Expanded(
            child: Text(
              summary.isOver ? texts.overPlan : texts.leftToSpend,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: styles.label,
            ),
          ),
          ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: MediaQuery.widthOf(context) * 0.5,
            ),
            child: BigAmount(
              summary.left,
              format: format,
              style: styles.rateMoney,
              isShort: true,
            ),
          ),
        ],
      ),
    );
  }
}
