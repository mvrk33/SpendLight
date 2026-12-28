import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import 'palette.dart';
import 'surfaces.dart';
import 'text_styles.dart';

/// Days of a month to choose from, like a calendar without weekdays, and below
/// them the one thing that can be chosen instead of a day.
class DayGrid extends StatelessWidget {
  const DayGrid({
    required this.days,
    required this.chosen,
    required this.other,
    required this.onChosen,
    super.key,
  });

  final int days;

  /// Null stands for [other].
  final int? chosen;
  final String other;
  final ValueChanged<int?> onChosen;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      // Never smaller than a finger.
      final columns = (box.maxWidth / 48).floor().clamp(4, 7);
      final width = (box.maxWidth / columns).clamp(48.0, 60.0);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          Center(
            child: SizedBox(
              // A little more, or rounding would move the last one to a new row.
              width: width * columns + 0.05,
              child: Wrap(
                children: [
                  for (var day = 1; day <= days; day++)
                    SizedBox(
                      width: width,
                      height: 50,
                      child: Center(child: _choice(context, day)),
                    ),
                ],
              ),
            ),
          ),
          _choice(context, null),
        ],
      );
    },
  );

  Widget _choice(BuildContext context, int? day) {
    final palette = Palette.of(context);
    final styles = TextStyles.of(context);
    final isChosen = day == chosen;
    final color = isChosen ? palette.onChosen : palette.ink;
    void choose() => onChosen(day);
    return Semantics(
      button: true,
      inMutuallyExclusiveGroup: true,
      checked: isChosen,
      label: day == null ? other : Texts.of(context).monthStartDay(day),
      excludeSemantics: true,
      onTap: choose,
      child: InkWell(
        onTap: choose,
        customBorder: Radii.buttonShape,
        child: day == null
            ? Container(
                constraints: const BoxConstraints(minHeight: 48),
                alignment: Alignment.center,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                decoration: ShapeDecoration(
                  color: isChosen ? palette.chosen : palette.field,
                  shape: Radii.buttonShape,
                ),
                child: Text(
                  other,
                  textAlign: TextAlign.center,
                  style: styles.smallButton.copyWith(color: color),
                ),
              )
            : Container(
                width: 48,
                height: 48,
                alignment: Alignment.center,
                child: Container(
                  width: 44,
                  height: 44,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isChosen ? palette.chosen : null,
                  ),
                  child: MediaQuery.withClampedTextScaling(
                    maxScaleFactor: 1.6,
                    child: Text(
                      '$day',
                      style: styles.fieldMoney.copyWith(color: color),
                    ),
                  ),
                ),
              ),
      ),
    );
  }
}
