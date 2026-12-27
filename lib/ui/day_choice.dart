import 'package:material_ui/material_ui.dart';

import '../domain/calendar.dart';
import '../l10n/app_localizations.dart';
import 'dates.dart';
import 'icons.dart';
import 'palette.dart';
import 'text_styles.dart';

/// Today, yesterday, or another day from the calendar.
class DayChoice extends StatelessWidget {
  const DayChoice({
    required this.day,
    required this.today,
    required this.onChanged,
    required this.onOther,
    super.key,
  });

  final Day day;
  final Day today;
  final ValueChanged<Day> onChanged;

  /// Opens the calendar.
  final VoidCallback onOther;

  /// How wide it is on one row, for a page that puts something beside it.
  double widthIn(BuildContext context) {
    final texts = Texts.of(context);
    final isOther = day != today && day != today.addDays(-1);
    final painter = TextPainter(
      text: TextSpan(
        text: [
          texts.today,
          texts.yesterday,
          if (isOther) shortDate(context, day),
        ].join(),
        style: TextStyles.of(context).smallButton,
      ),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    )..layout();
    final words = painter.width;
    painter.dispose();
    // The room around the words, the icon, and the edge.
    return words + 3 * 26 + (isOther ? 0 : 20) + 8;
  }

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final yesterday = today.addDays(-1);
    final isOther = day != today && day != yesterday;
    final parts = [
      _Part(
        text: texts.today,
        isChosen: day == today,
        onTap: () => onChanged(today),
      ),
      _Part(
        text: texts.yesterday,
        isChosen: day == yesterday,
        onTap: () => onChanged(yesterday),
      ),
      _Part(
        text: isOther ? shortDate(context, day) : null,
        // The date says enough, and the note beside it needs the room.
        icon: isOther ? null : AppIcon.calendar,
        label: texts.pickDate,
        isChosen: isOther,
        onTap: onOther,
      ),
    ];
    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Palette.of(context).field,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Material(
          type: MaterialType.transparency,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            // One row wherever they fit.
            child: Wrap(children: parts),
          ),
        ),
      ),
    );
  }
}

class _Part extends StatelessWidget {
  const _Part({
    required this.isChosen,
    required this.onTap,
    this.text,
    this.icon,
    this.label,
  });

  final String? text;
  final AppIcon? icon;
  final String? label;
  final bool isChosen;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = Palette.of(context);
    final styles = TextStyles.of(context);
    final colour = isChosen ? palette.onChosen : palette.muted;
    final text = this.text;
    return Semantics(
      container: true,
      button: true,
      selected: isChosen,
      inMutuallyExclusiveGroup: true,
      label: label,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        // The chosen one is 38 high, and 48 to the touch.
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
          child: Center(
            widthFactor: 1,
            heightFactor: 1,
            child: AnimatedContainer(
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : const Duration(milliseconds: 150),
              constraints: const BoxConstraints(minHeight: 38),
              padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 5),
              decoration: ShapeDecoration(
                color: isChosen
                    ? palette.chosen
                    : palette.chosen.withValues(alpha: 0),
                shape: const StadiumBorder(),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (icon case final icon?)
                    LineIcon(icon, size: 20, color: colour),
                  if (text != null)
                    Flexible(
                      child: Text(
                        text,
                        style: styles.smallButton.copyWith(
                          color: colour,
                          fontWeight: isChosen
                              ? FontWeight.w600
                              : FontWeight.w500,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
