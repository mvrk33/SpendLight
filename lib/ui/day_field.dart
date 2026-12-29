import 'package:material_ui/material_ui.dart';

import '../domain/calendar.dart';
import 'dates.dart';
import 'day_choice.dart';
import 'icons.dart';
import 'surfaces.dart';
import 'text_styles.dart';
import 'field_label.dart';

/// A day that looks like the other fields and opens the calendar. Without a
/// [day] it is empty, and the calendar opens at [from].
class DayField extends StatelessWidget {
  const DayField({
    required this.label,
    required this.day,
    required this.first,
    required this.last,
    required this.onChanged,
    this.from,
    this.problem,
    this.helper,
    super.key,
  });

  final String label;
  final Day? day;
  final Day first;
  final Day last;
  final ValueChanged<Day> onChanged;
  final Day? from;

  /// What is wrong with it, below the field.
  final String? problem;

  /// Below the field, as long as nothing is wrong.
  final String? helper;

  Future<void> _choose(BuildContext context) async {
    final picked = await pickDay(
      context,
      from: day ?? from ?? first,
      first: first,
      last: last,
    );
    if (picked != null && context.mounted) onChanged(picked);
  }

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Semantics(
      button: true,
      child: InkWell(
        onTap: () => _choose(context),
        borderRadius: const BorderRadius.all(Radius.circular(Radii.field)),
        child: InputDecorator(
          isEmpty: day == null,
          decoration: InputDecoration(
            label: FieldLabel(label),
            errorText: problem,
            errorMaxLines: 3,
            helperText: helper,
            helperMaxLines: 8,
            suffixIcon: const LineIcon(AppIcon.calendar, size: 22),
          ),
          child: Text(switch (day) {
            final day? => fullDate(context, day),
            null => '',
          }, style: TextStyles.of(context).body),
        ),
      ),
    ),
  );
}
