import 'package:material_ui/material_ui.dart';

import 'icons.dart';
import 'large_text.dart';
import 'money_text.dart';
import 'palette.dart';
import 'text_styles.dart';

/// An amount between a minus and a plus, such as what a goal gets each month.
class AmountStepper extends StatelessWidget {
  const AmountStepper({
    required this.amount,
    required this.lessLabel,
    required this.moreLabel,
    required this.onLess,
    required this.onMore,
    this.unit,
    this.note,
    super.key,
  });

  /// Written by a `MoneyFormat`.
  final String amount;

  /// Beside the amount, such as "a month".
  final String? unit;

  /// Below it: what the amount leads to.
  final Widget? note;

  /// What the two buttons do, for screen readers and on a long press.
  final String lessLabel;
  final String moreLabel;

  /// Null at the end of what can be chosen.
  final VoidCallback? onLess;
  final VoidCallback? onMore;

  @override
  Widget build(BuildContext context) {
    final styles = TextStyles.of(context);
    final less = _StepButton(
      icon: AppIcon.minus,
      label: lessLabel,
      onPressed: onLess,
    );
    final more = _StepButton(
      icon: AppIcon.plus,
      label: moreLabel,
      onPressed: onMore,
    );
    final middle = Semantics(
      container: true,
      liveRegion: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 5,
            children: [
              // Smaller rather than on two lines, where it reads as two amounts.
              FittedBox(
                fit: BoxFit.scaleDown,
                child: MoneyText(amount, style: styles.rateMoney),
              ),
              if (unit case final unit?)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(unit, style: styles.label),
                ),
            ],
          ),
          if (note case final note?)
            DefaultTextStyle.merge(
              style: styles.label,
              textAlign: TextAlign.center,
              child: note,
            ),
        ],
      ),
    );
    return hasLargeText(context)
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              middle,
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [less, more],
              ),
            ],
          )
        : Row(
            children: [
              less,
              const SizedBox(width: 6),
              Expanded(child: middle),
              const SizedBox(width: 6),
              more,
            ],
          );
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final AppIcon icon;
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final palette = Palette.of(context);
    return IconButton(
      onPressed: onPressed,
      icon: LineIcon(icon, size: 22, stroke: 2.2),
      tooltip: label,
      style: IconButton.styleFrom(
        fixedSize: const Size.square(50),
        backgroundColor: palette.field,
        foregroundColor: palette.ink,
        disabledBackgroundColor: palette.field,
        disabledForegroundColor: palette.quiet,
      ),
    );
  }
}
