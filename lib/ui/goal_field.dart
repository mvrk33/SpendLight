import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import 'choice_field.dart';
import 'money_format.dart';

/// A goal to choose, with the money it can give.
typedef GoalChoice = ({String id, String name, int available});

/// Chooses a goal, or none.
class GoalField extends StatelessWidget {
  const GoalField({
    required this.label,
    required this.none,
    required this.choices,
    required this.format,
    required this.chosen,
    required this.onChanged,
    this.note,
    super.key,
  });

  final String label;

  /// What choosing no goal means.
  final String none;
  final List<GoalChoice> choices;

  /// Null leaves the amounts out.
  final MoneyFormat? format;
  final String? chosen;
  final ValueChanged<String?>? onChanged;
  final String? note;

  @override
  Widget build(BuildContext context) => ChoiceField<String?>(
    label: label,
    helper: note,
    chosen: choices.any((c) => c.id == chosen) ? chosen : null,
    choices: [
      (null, Text(none)),
      for (final goal in choices)
        (
          goal.id,
          Text(
            format == null
                ? goal.name
                : Texts.of(context)
                      .goalWithAmount(goal.name, format!(goal.available)),
            overflow: TextOverflow.ellipsis,
          ),
        ),
    ],
    onChanged: onChanged,
  );
}
