import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import 'pill_choice.dart';

/// The two things that can be added: what was paid, and what has to be paid.
class PaidOrPlanned extends StatelessWidget {
  const PaidOrPlanned({
    required this.isPlanned,
    required this.onChanged,
    super.key,
  });

  final bool isPlanned;

  /// Only for the other one.
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    return PillChoice<bool>(
      choices: [(false, texts.addPaid), (true, texts.addPlanned)],
      chosen: isPlanned,
      onChanged: (value) {
        if (value != isPlanned) onChanged(value);
      },
    );
  }
}
