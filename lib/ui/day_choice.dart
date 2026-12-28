import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../domain/calendar.dart';
import '../l10n/app_localizations.dart';
import 'dates.dart';
import 'icons.dart';
import 'large_text.dart';
import 'palette.dart';
import 'surfaces.dart';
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

  bool get _isOther => day != today && day != today.addDays(-1);

  /// The room around the words, the icon, and the edge.
  double _around(BuildContext context) =>
      3 * 26 + (_isOther ? 0 : iconSizeBeside(context, 20)) + 8;

  /// How wide it is on one row, for a page that puts something beside it.
  double widthIn(BuildContext context) =>
      _wordsIn(context, MediaQuery.textScalerOf(context)) + _around(context);

  /// The most that text can be enlarged for one row in [width].
  double scaleFor(BuildContext context, double width) =>
      (width - _around(context)) / _wordsIn(context, TextScaler.noScaling);

  double _wordsIn(BuildContext context, TextScaler scaler) {
    final texts = Texts.of(context);
    final painter = TextPainter(
      text: TextSpan(
        text: [
          texts.today,
          texts.yesterday,
          if (_isOther) shortDate(context, day),
        ].join(),
        style: TextStyles.of(context).smallButton,
      ),
      textDirection: Directionality.of(context),
      textScaler: scaler,
    )..layout();
    final width = painter.width;
    painter.dispose();
    return width;
  }

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final yesterday = today.addDays(-1);
    final isOther = _isOther;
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
          borderRadius: BorderRadius.circular(Radii.field),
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

/// Makes the words of a [DayChoice] a little smaller where large text would
/// leave the calendar alone on a second row.
class OnOneRow extends StatelessWidget {
  const OnOneRow(this.choice, {super.key});

  final DayChoice choice;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) => MediaQuery.withClampedTextScaling(
      maxScaleFactor: math.max(choice.scaleFor(context, box.maxWidth), 1),
      child: choice,
    ),
  );
}

/// Asks for any day around [today], up to [last] if there is one.
Future<Day?> pickDayAround(
  BuildContext context,
  Day today, {
  required Day from,
  Day? last,
}) => pickDay(
  context,
  from: from,
  first: Day(today.year - 10, 1, 1),
  last: last ?? Day(today.year + 1, 12, 31),
);

/// Asks for a day in a calendar that opens at [from], which can always be
/// chosen again.
Future<Day?> pickDay(
  BuildContext context, {
  required Day from,
  required Day first,
  required Day last,
}) async {
  // The calendar of Flutter counts in the time of the phone.
  DateTime local(Day day) => DateTime(day.year, day.month, day.day);
  final picked = await showDatePicker(
    context: context,
    initialDate: local(from),
    firstDate: local(from < first ? from : first),
    lastDate: local(from > last ? from : last),
    builder: (context, calendar) => MediaQuery.withClampedTextScaling(
      // Seven days beside each other. Larger ones lose their second digit.
      maxScaleFactor: (MediaQuery.widthOf(context) / 200).clamp(1, 2),
      child: calendar!,
    ),
  );
  return picked == null ? null : Day.of(picked);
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
        borderRadius: BorderRadius.circular(Radii.field),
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
                shape: Radii.buttonShape,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (icon case final icon?)
                    LineIcon(
                      icon,
                      size: iconSizeBeside(context, 20),
                      color: colour,
                    ),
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
